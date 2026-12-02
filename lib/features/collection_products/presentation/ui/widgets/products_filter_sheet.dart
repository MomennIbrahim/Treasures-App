import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_button.dart';
import 'package:konoz/features/collection_products/data/model/products_filter.dart';
import 'package:konoz/features/collection_products/presentation/controllers/collection_products/collection_products_cubit.dart';
import 'package:konoz/features/collection_products/presentation/ui/widgets/products_filter_labels.dart';
import 'package:konoz/generated/locale_keys.g.dart';

/// بيفتح شاشة الفلتر والترتيب.
/// الـ cubit بيتقري من الـ context اللي بينادي (الـ sheet نفسه برا الـ providers).
/// إلغاء الفلاتر بيتم من الشيبس اللي تحت التابات، أو باختيار "الافتراضي" و"الكل".
Future<void> showProductsFilterSheet(BuildContext context) {
  final cubit = context.read<CollectionProductsCubit>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ProductsFilterSheet(
      initial: cubit.state.filter,
      onApply: cubit.applyFilter,
    ),
  );
}

class _ProductsFilterSheet extends StatefulWidget {
  const _ProductsFilterSheet({required this.initial, required this.onApply});

  final ProductsFilter initial;
  final ValueChanged<ProductsFilter> onApply;

  @override
  State<_ProductsFilterSheet> createState() => _ProductsFilterSheetState();
}

class _ProductsFilterSheetState extends State<_ProductsFilterSheet> {
  static const _discountSteps = [10, 20, 30, 50];

  late ProductSort _sort = widget.initial.sort;
  late int? _minDiscount = widget.initial.minDiscount;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              LocaleKeys.filters_title.tr(),
              style: AppTextStyles.text16Bold,
            ),
            20.verticalSpace,

            // ───────── الترتيب ─────────
            Text(
              LocaleKeys.filters_sort_by.tr(),
              style: AppTextStyles.text12Bold,
            ),
            10.verticalSpace,
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                for (final s in ProductSort.values)
                  _OptionChip(
                    label: s.label,
                    selected: _sort == s,
                    onTap: () => setState(() => _sort = s),
                  ),
              ],
            ),
            20.verticalSpace,

            // ───────── الخصم ─────────
            Text(
              LocaleKeys.filters_discount.tr(),
              style: AppTextStyles.text12Bold,
            ),
            10.verticalSpace,
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                _OptionChip(
                  label: LocaleKeys.filters_any.tr(),
                  selected: _minDiscount == null,
                  onTap: () => setState(() => _minDiscount = null),
                ),
                for (final p in _discountSteps)
                  _OptionChip(
                    label: discountFromLabel(p),
                    selected: _minDiscount == p,
                    onTap: () => setState(() => _minDiscount = p),
                  ),
              ],
            ),
            28.verticalSpace,

            AppButton(
              label: LocaleKeys.filters_apply.tr(),
              onPressed: () {
                widget.onApply(
                  ProductsFilter(sort: _sort, minDiscount: _minDiscount),
                );
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionChip extends StatelessWidget {
  const _OptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.br48,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary
              : AppColors.neutral500.withAlpha(50),
          borderRadius: AppRadius.br48,
        ),
        child: Text(
          label,
          style: AppTextStyles.text12Bold.copyWith(
            color: selected ? AppColors.white : null,
          ),
        ),
      ),
    );
  }
}
