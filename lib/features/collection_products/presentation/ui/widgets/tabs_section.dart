import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/features/collection_products/presentation/controllers/collection_products/collection_products_cubit.dart';
import 'package:konoz/features/collection_products/presentation/ui/widgets/category_tab_item.dart';
import 'package:konoz/features/collection_products/presentation/ui/widgets/products_filter_sheet.dart';
import 'package:konoz/features/collections/presentation/controllers/collections/collections_cubit.dart';
import 'package:konoz/generated/locale_keys.g.dart';

class TabsSection extends StatefulWidget {
  const TabsSection({super.key});

  @override
  State<TabsSection> createState() => _TabsSectionState();
}

class _TabsSectionState extends State<TabsSection> {
  /// '' = All، غير كده id المجموعة النصي زي "oud".
  final Map<String, GlobalKey> _keys = {};
  String? _lastScrolled;

  GlobalKey _keyFor(String id) => _keys.putIfAbsent(id, GlobalKey.new);

  void _scrollTo(String id) {
    if (_lastScrolled == id) return;
    _lastScrolled = id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _keys[id]?.currentContext;
      if (ctx == null) {
        _lastScrolled = null; // نجرب تاني في الـ build الجاي
        return;
      }
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.5,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SliverAppBar(
      automaticallyImplyLeading: false,
      backgroundColor: colorScheme.onSurface.withValues(alpha: 0.01),
      floating: true,
      snap: true,
      toolbarHeight: 35.h,
      flexibleSpace: FlexibleSpaceBar(
        background: BlocBuilder<CollectionsCubit, CollectionsState>(
          buildWhen: (p, c) => p.collections != c.collections,
          builder: (context, collectionsState) {
            // التاب الأول: All (id = '')، وبعدها الكولكشنز
            final tabs = <({String id, String name})>[
              (id: '', name: LocaleKeys.collections_collections_all.tr()),
              for (final c in collectionsState.collections)
                (id: c.id, name: c.name),
            ];

            return BlocBuilder<CollectionProductsCubit, CollectionProductsState>(
              buildWhen: (p, c) =>
                  p.selectedCollectionId != c.selectedCollectionId,
              builder: (context, state) {
                final selectedId = state.selectedCollectionId;
                _scrollTo(selectedId);

                return Padding(
                  padding: paddingHorizontal(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // زرار الفلتر ثابت، والتابات بتتسحب جنبه
                      const _FilterButton(),
                      8.horizontalSpace,
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < tabs.length; i++) ...[
                                if (i > 0) 8.horizontalSpace,
                                KeyedSubtree(
                                  key: _keyFor(tabs[i].id),
                                  child: CategoryChip(
                                    label: tabs[i].name,
                                    isSelected: tabs[i].id == selectedId,
                                    onTap: () => context
                                        .read<CollectionProductsCubit>()
                                        .selectCollection(tabs[i].id),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// زرار الفلتر: بيبقى primary وجنبه عدد الفلاتر الشغالة لما فيه فلتر مطبّق.
class _FilterButton extends StatelessWidget {
  const _FilterButton();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<CollectionProductsCubit, CollectionProductsState, int>(
      selector: (state) => state.filter.activeCount,
      builder: (context, count) {
        final active = count > 0;

        return InkWell(
          onTap: () => showProductsFilterSheet(context),
          borderRadius: AppRadius.br48,
          child: Container(
            padding: paddingHorizontal(12),
            decoration: BoxDecoration(
              color: active
                  ? AppColors.primary
                  : AppColors.neutral500.withAlpha(50),
              borderRadius: AppRadius.br48,
            ),
            // widthFactor: 1 عشان الزرار ياخد عرض محتواه بس
            child: Center(
              widthFactor: 1,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.tune,
                    size: 16.sp,
                    color: active ? AppColors.white : null,
                  ),
                  if (active) ...[
                    4.horizontalSpace,
                    Text(
                      '$count',
                      style: AppTextStyles.text12Bold.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}