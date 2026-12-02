import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/features/collection_products/data/model/products_filter.dart';
import 'package:konoz/features/collection_products/presentation/controllers/collection_products/collection_products_cubit.dart';
import 'package:konoz/features/collection_products/presentation/ui/widgets/products_filter_labels.dart';

/// الفلاتر الشغالة تحت التابات، كل واحد بزرار إغلاق (✕) يشيله لوحده.
/// بتختفي لو مفيش فلتر مطبّق.
class ActiveFiltersBar extends StatelessWidget {
  const ActiveFiltersBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: BlocBuilder<CollectionProductsCubit, CollectionProductsState>(
        buildWhen: (p, c) => p.filter != c.filter,
        builder: (context, state) {
          final filter = state.filter;
          final cubit = context.read<CollectionProductsCubit>();

          return AnimatedSize(
            duration: const Duration(milliseconds: 200),
            alignment: Alignment.topCenter,
            child: !filter.isActive
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                    child: Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: [
                        if (filter.sort != ProductSort.none)
                          _ActiveFilterChip(
                            label: filter.sort.label,
                            onRemove: () =>
                                cubit.applyFilter(filter.withoutSort()),
                          ),
                        if (filter.minDiscount != null)
                          _ActiveFilterChip(
                            label: discountFromLabel(filter.minDiscount!),
                            onRemove: () =>
                                cubit.applyFilter(filter.withoutMinDiscount()),
                          ),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class _ActiveFilterChip extends StatelessWidget {
  const _ActiveFilterChip({required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onRemove,
      borderRadius: AppRadius.br48,
      child: Container(
        padding: EdgeInsetsDirectional.only(
          start: 12.w,
          end: 8.w,
          top: 6.h,
          bottom: 6.h,
        ),
        decoration: BoxDecoration(
          color: AppColors.primary.withAlpha(30),
          border: Border.all(color: AppColors.primary.withAlpha(120)),
          borderRadius: AppRadius.br48,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppTextStyles.text12Bold.copyWith(
                color: AppColors.primary,
              ),
            ),
            6.horizontalSpace,
            Icon(Icons.close, size: 14.sp, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}
