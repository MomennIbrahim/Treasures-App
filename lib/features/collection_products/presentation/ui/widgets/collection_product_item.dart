import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/router/routes.dart';
import 'package:konoz/core/shared_model.dart/product_item_model.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_image.dart';
import 'package:konoz/core/widgets/custom_rating_widget.dart';
import 'package:konoz/core/widgets/quick_add_to_cart_button.dart';
import 'package:konoz/generated/locale_keys.g.dart';

class CollectionProductItem extends StatefulWidget {
  final ProductItemModel product;
  final bool isLoading;

  const CollectionProductItem({
    super.key,
    required this.product,
    required this.isLoading,
  });

  @override
  State<CollectionProductItem> createState() => _CollectionProductItemState();
}

class _CollectionProductItemState extends State<CollectionProductItem> {
  ProductSizeModel? _selectedSize;

  @override
  void initState() {
    super.initState();
    _selectedSize = _initialSize(widget.product);
  }

  @override
  void didUpdateWidget(covariant CollectionProductItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product.id != widget.product.id) {
      _selectedSize = _initialSize(widget.product);
    } else {
      _selectedSize =
          _sizeByLabel(widget.product, _selectedSize?.label) ??
          _initialSize(widget.product);
    }
  }

  ProductSizeModel? _initialSize(ProductItemModel product) {
    for (final size in product.sizes) {
      if (size.label.trim().toLowerCase() == '30 ml') return size;
    }
    if (product.sizes.isEmpty) return null;
    return product.sizes.reduce((a, b) => b.priceAfter < a.priceAfter ? b : a);
  }

  ProductSizeModel? _sizeByLabel(ProductItemModel product, String? label) {
    if (label == null) return null;
    for (final size in product.sizes) {
      if (size.label == label) return size;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final isLoading = widget.isLoading;
    final size = _selectedSize;
    final hasDiscount = size?.hasDiscount ?? false;
    final price = hasDiscount
        ? size!.priceAfter
        : (size?.price ?? product.fromPrice);
    final isInStock = product.sizes.any((size) => size.isSellable);
    final discountPercent = size == null || size.price <= 0
        ? 0
        : (((size.price - size.priceAfter) / size.price) * 100).round();
    final bool isLastFew =
        size?.status == "available" || size?.status == "out_of_stock";
    final colorScheme = Theme.of(context).colorScheme;
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    // المسار الحالي (/collections أو /collection-products)، عشان تفاصيل المنتج
    // تتفتح كـ child للصفحة اللي إحنا فيها، سواء التاب الرئيسي أو كولكشن معيّن.
    final basePath = GoRouterState.of(context).uri.path;

    return GestureDetector(
      onTap: isLoading
          ? null
          : () => context.push(
              '$basePath/${Routes.productDetails}',
              extra: product.id,
            ),
      child: Container(
        padding: paddingAll(12),
        decoration: BoxDecoration(
          borderRadius: AppRadius.br8,
          color: colorScheme.surfaceBright.withValues(alpha: 0.05),
          boxShadow: isDarkTheme
              ? const []
              : [
                  BoxShadow(
                    blurRadius: 1,
                    spreadRadius: 1,
                    color: AppColors.neutral500.withValues(alpha: .06),
                    offset: const Offset(0, 3),
                  ),
                ],
          border: Border.all(color: AppColors.neutral500.withAlpha(40)),
        ),
        child: Stack(
          children: [
            Row(
              children: [
                AppImage.cachedNetwork(
                  product.image ?? "",
                  width: 140,
                  height: 180,
                  fit: BoxFit.contain,
                ),
                Expanded(
                  child: Padding(
                    padding: paddingHorizontal(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.text12Bold,
                        ),
                        4.verticalSpace,
                        Row(
                          children: [
                            CustomRatingWidget(
                              initialRating: product.rating,
                              width: 12,
                            ),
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
                              child: Text(
                                '$price ${LocaleKeys.general_egp.tr()}',
                                style: AppTextStyles.text14Bold,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (hasDiscount) ...[
                              6.horizontalSpace,
                              Flexible(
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
                        2.verticalSpace,
                        Text(
                          "${LocaleKeys.product_details_sillage.tr()}: ${product.sillage} | ${LocaleKeys.product_details_longevity.tr()}: ${product.longevity}",
                          style: AppTextStyles.text10Regular.copyWith(
                            color: colorScheme.onSurface,
                          ),
                        ),
                        2.verticalSpace,
                        if (!isLastFew)
                          Text(
                            LocaleKeys.general_only_few_left.tr(),
                            style: AppTextStyles.text12Bold.copyWith(
                              color: AppColors.warning900,
                            ),
                          ),
                        2.verticalSpace,
                        if (!isInStock || (size != null && !size.isSellable))
                          Text(
                            LocaleKeys.general_out_of_stock.tr(),
                            style: AppTextStyles.text12Bold.copyWith(
                              color: AppColors.error700,
                            ),
                          ),
                        4.verticalSpace,
                        if (product.sizes.isNotEmpty)
                          Row(
                            children: [
                              Expanded(
                                child: _SizeSelector(
                                  sizes: product.sizes,
                                  selectedSize: size,
                                  enabled: !isLoading,
                                  onSelected: (selectedSize) {
                                    setState(
                                      () => _selectedSize = selectedSize,
                                    );
                                  },
                                ),
                              ),
                              if (size?.isSellable ?? false) ...[
                                6.horizontalSpace,
                                QuickAddToCartButton(
                                  product: product,
                                  isLoading: isLoading,
                                  size: 28.r,
                                  selectedSize: size,
                                ),
                              ],
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (hasDiscount)
              PositionedDirectional(
                top: 0,
                end: 0,
                child: Container(
                  padding: paddingSymmetric(8, 2),
                  decoration: BoxDecoration(
                    color: AppColors.error700,
                    borderRadius: AppRadius.br4,
                  ),
                  child: Text(
                    LocaleKeys.general_sale.tr(),
                    style: AppTextStyles.text10Bold.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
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
            padding: paddingSymmetric(6, 2),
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
