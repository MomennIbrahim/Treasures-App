import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/shared_model.dart/product_item_model.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/cart_product_quantity_control.dart';
import 'package:konoz/core/widgets/custom_rating_widget.dart';
import 'package:konoz/core/widgets/quick_add_to_cart_button.dart';
import 'package:konoz/features/cart/presentation/controller/cart/cart_cubit.dart';
import 'package:konoz/generated/locale_keys.g.dart';

class CollectionProductDetails extends StatelessWidget {
  final ProductItemModel product;
  final ProductSizeModel? selectedSize;
  final bool isLoading;
  final ValueChanged<ProductSizeModel> onSizeSelected;

  const CollectionProductDetails({
    super.key,
    required this.product,
    required this.selectedSize,
    required this.isLoading,
    required this.onSizeSelected,
  });

  @override
  Widget build(BuildContext context) {
    final size = selectedSize;
    final hasDiscount = size?.hasDiscount ?? false;
    final price = hasDiscount
        ? size!.priceAfter
        : (size?.price ?? product.fromPrice);
    final isInStock = product.sizes.any((size) => size.isSellable);
    final discountPercent = size == null || size.price <= 0
        ? 0
        : (((size.price - size.priceAfter) / size.price) * 100).round();
    final isComingSoon = size?.status == "soon";
    final bool isLastFew =
        size?.status == "available" ||
        size?.status == "out_of_stock" ||
        isComingSoon;
    final colorScheme = Theme.of(context).colorScheme;
    final isSelectedSizeInCart = context.select<CartCubit, bool>(
      (cubit) =>
          findCartItemForProductSize(product, size, cubit.state.items) != null,
    );
    final sizeSelector = _SizeSelector(
      sizes: product.sizes,
      selectedSize: size,
      enabled: !isLoading,
      onSelected: onSizeSelected,
    );
    final quickAddToCartButton = QuickAddToCartButton(
      product: product,
      isLoading: isLoading,
      size: 36.r,
      selectedSize: size,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.text14Bold,
        ),
        4.verticalSpace,
        Row(
          children: [
            CustomRatingWidget(initialRating: product.rating, width: 12),
            2.horizontalSpace,
            Expanded(
              child: Text(
                '${product.rating.toStringAsFixed(1)} (${product.reviews})',
                style: AppTextStyles.text10Regular,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        4.verticalSpace,
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              flex: 3,
              child: Text(
                '$price ${LocaleKeys.general_egp.tr()}',
                style: AppTextStyles.text16Bold,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (hasDiscount) ...[
              6.horizontalSpace,
              Flexible(
                flex: 2,
                child: Text(
                  '${size!.price} ${LocaleKeys.general_egp.tr()}',
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: AppTextStyles.text10Regular.copyWith(
                    decoration: TextDecoration.lineThrough,
                    decorationColor: AppColors.primary,
                    decorationThickness: 1.8,
                    color: AppColors.neutral600,
                  ),
                ),
              ),
              6.horizontalSpace,
              Container(
                padding: paddingSymmetric(6, 1),
                decoration: BoxDecoration(
                  color: AppColors.error700.withAlpha(30),
                  borderRadius: AppRadius.br4,
                ),
                child: Text(
                  '-$discountPercent%',
                  style: AppTextStyles.text10Bold.copyWith(
                    color: AppColors.error700,
                  ),
                ),
              ),
            ],
          ],
        ),
        6.verticalSpace,
        Text(
          "${LocaleKeys.product_details_sillage.tr()}: ${product.sillage} | ${LocaleKeys.product_details_longevity.tr()}: ${product.longevity}",
          style: AppTextStyles.text10Regular.copyWith(
            color: colorScheme.onSurface,
          ),
        ),
        2.verticalSpace,
        if (isComingSoon)
          Text(
            LocaleKeys.general_coming_soon.tr(),
            style: AppTextStyles.text12Bold.copyWith(color: AppColors.primary),
          )
        else if (!isLastFew)
          Text(
            LocaleKeys.general_only_few_left.tr(),
            style: AppTextStyles.text12Bold.copyWith(
              color: AppColors.warning900,
            ),
          ),
        2.verticalSpace,
        if (!isComingSoon && (!isInStock || (size != null && !size.isSellable)))
          Text(
            LocaleKeys.general_out_of_stock.tr(),
            style: AppTextStyles.text12Bold.copyWith(color: AppColors.error700),
          ),
        8.verticalSpace,
        if (product.sizes.isNotEmpty) ...[
          if (isSelectedSizeInCart) ...[
            sizeSelector,
            10.verticalSpace,
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: quickAddToCartButton,
            ),
          ] else
            Row(
              children: [
                Expanded(child: sizeSelector),
                6.horizontalSpace,
                quickAddToCartButton,
              ],
            ),
        ],
      ],
    );
  }
}

class _SizeSelector extends StatelessWidget {
  final List<ProductSizeModel> sizes;
  final ProductSizeModel? selectedSize;
  final bool enabled;
  final ValueChanged<ProductSizeModel> onSelected;

  const _SizeSelector({
    required this.sizes,
    required this.selectedSize,
    required this.enabled,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4.w,
      runSpacing: 4.h,
      children: sizes.map((size) {
        final isSelected = size.label == selectedSize?.label;
        return GestureDetector(
          onTap: enabled ? () => onSelected(size) : null,
          child: Container(
            padding: paddingSymmetric(6, 3),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : Colors.transparent,
              borderRadius: AppRadius.br4,
              border: Border.all(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.neutral500.withValues(alpha: .5),
              ),
            ),
            child: Text(
              size.label.toUpperCase(),
              maxLines: 1,
              style: AppTextStyles.text10Bold.copyWith(
                color: isSelected ? AppColors.white : AppColors.neutral600,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
