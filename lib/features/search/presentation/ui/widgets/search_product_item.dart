import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/router/routes.dart';
import 'package:konoz/core/shared_model.dart/product_item_model.dart';
import 'package:konoz/core/shared_model/product_item_ext.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_image.dart';
import 'package:konoz/core/widgets/custom_rating_widget.dart';
import 'package:konoz/core/widgets/quick_add_to_cart_button.dart';
import 'package:konoz/generated/locale_keys.g.dart';

class SearchProductItem extends StatefulWidget {
  final ProductItemModel product;
  final bool isLoading;

  const SearchProductItem({
    super.key,
    required this.product,
    required this.isLoading,
  });

  @override
  State<SearchProductItem> createState() => _SearchProductItemState();
}

class _SearchProductItemState extends State<SearchProductItem> {
  ProductSizeModel? _selectedSize;

  @override
  void initState() {
    super.initState();
    _selectedSize = _initialSize(widget.product);
  }

  @override
  void didUpdateWidget(covariant SearchProductItem oldWidget) {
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
    return product.displaySize;
  }

  ProductSizeModel? _sizeByLabel(ProductItemModel product, String? label) {
    if (label == null) return null;
    for (final size in product.sizes) {
      if (size.label == label) return size;
    }
    return null;
  }

  bool get _inStock => widget.product.sizes.any((size) => size.isSellable);

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final isLoading = widget.isLoading;
    final colorScheme = Theme.of(context).colorScheme;
    final size = _selectedSize;
    final hasDiscount = size?.hasDiscount ?? false;

    // فيه خصم: السعر بعد الخصم + السعر الأصلي متشطب. مفيش خصم: السعر العادي بس.
    final price = hasDiscount
        ? size!.priceAfter
        : (size?.price ?? product.fromPrice);

    // "متبقي عدد قليل" بتظهر بس لو المنتج متاح فعلاً وحالته مش available/out_of_stock.
    final bool showLowStock =
        _inStock &&
        size != null &&
        size.status != "available" &&
        size.status != "out_of_stock";

    return GestureDetector(
      onTap: isLoading
          ? null
          : () => context.push(
              '${Routes.home}/${Routes.productDetails}',
              extra: product.id,
            ),
      child: Container(
        padding: paddingAll(8),
        decoration: BoxDecoration(
          borderRadius: AppRadius.br8,
          color: colorScheme.onSurface.withValues(alpha: 0.03),
          border: Border.all(color: AppColors.neutral500.withAlpha(40)),
        ),
        // الصورة تاخد طول الكارد اللي بيحدده المحتوى
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: 128.h),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── الصورة
                SizedBox(
                  width: 104.w,
                  child: ClipRRect(
                    borderRadius: AppRadius.br8,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: AppImage.cachedNetwork(
                            product.image ?? "",
                            fit: BoxFit.contain,
                          ),
                        ),

                        // لو مش متاح: طبقة غامقة + كلمة out of stock
                        if (!isLoading && !_inStock)
                          Positioned.fill(
                            child: ColoredBox(
                              color: AppColors.black.withValues(alpha: .55),
                              child: Center(
                                child: Padding(
                                  padding: paddingAll(4),
                                  child: Text(
                                    LocaleKeys.general_out_of_stock.tr(),
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.text12Bold.copyWith(
                                      color: AppColors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                        // بادج الخصم
                        if (hasDiscount)
                          PositionedDirectional(
                            top: 6,
                            start: 6,
                            child: Container(
                              padding: paddingSymmetric(6, 3),
                              decoration: BoxDecoration(
                                color: isLoading
                                    ? Colors.transparent
                                    : AppColors.error700,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '-${size!.discountPercent}%',
                                maxLines: 1,
                                style: AppTextStyles.text10Bold.copyWith(
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                10.horizontalSpace,

                // ── البيانات
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.text14Bold,
                          ),
                          6.verticalSpace,
                          Row(
                            children: [
                              CustomRatingWidget(
                                initialRating: product.rating,
                                width: 12,
                              ),
                              4.horizontalSpace,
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
                          if (product.description.trim().isNotEmpty) ...[
                            6.verticalSpace,
                            Text(
                              product.description.trim(),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.text10Regular,
                            ),
                          ],
                          if (product.longevity.trim().isNotEmpty ||
                              product.sillage.trim().isNotEmpty) ...[
                            6.verticalSpace,
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (product.longevity.trim().isNotEmpty)
                                  Text(
                                    '${LocaleKeys.product_details_longevity.tr()}: ${product.longevity}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.text10Regular,
                                  ),
                                if (product.longevity.trim().isNotEmpty &&
                                    product.sillage.trim().isNotEmpty)
                                  4.verticalSpace,
                                if (product.sillage.trim().isNotEmpty)
                                  Text(
                                    '${LocaleKeys.product_details_sillage.tr()}: ${product.sillage}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.text10Regular,
                                  ),
                              ],
                            ),
                          ],
                          if (product.sizes.isNotEmpty) ...[
                            10.verticalSpace,
                            _SizeChips(
                              sizes: product.sizes,
                              selectedSize: size,
                              enabled: !isLoading,
                              onSelected: (selectedSize) {
                                setState(() => _selectedSize = selectedSize);
                              },
                            ),
                          ],
                          if (showLowStock) ...[
                            6.verticalSpace,
                            Text(
                              LocaleKeys.general_only_few_left.tr(),
                              style: AppTextStyles.text10Bold.copyWith(
                                color: AppColors.warning900,
                              ),
                            ),
                          ],
                        ],
                      ),

                      10.verticalSpace,

                      // ── السعر + زرار الكارت
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (hasDiscount)
                                  Text(
                                    '${size!.price} ${LocaleKeys.general_egp.tr()}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.text12Regular.copyWith(
                                      decoration: TextDecoration.lineThrough,
                                      decorationColor: colorScheme.onSurface
                                          .withValues(alpha: .6),
                                      decorationThickness: 1.5,
                                      color: colorScheme.onSurface.withValues(
                                        alpha: .6,
                                      ),
                                    ),
                                  ),
                                Text(
                                  '$price ${LocaleKeys.general_egp.tr()}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.text16Bold.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (_inStock && (size?.isSellable ?? true)) ...[
                            6.horizontalSpace,
                            QuickAddToCartButton(
                              product: product,
                              isLoading: isLoading,
                              selectedSize: size,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SizeChips extends StatelessWidget {
  final List<ProductSizeModel> sizes;
  final ProductSizeModel? selectedSize;
  final bool enabled;
  final ValueChanged<ProductSizeModel> onSelected;

  const _SizeChips({
    required this.sizes,
    required this.selectedSize,
    required this.enabled,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: sizes.map((size) {
        final isSelected = size.label == selectedSize?.label;

        return GestureDetector(
          onTap: enabled ? () => onSelected(size) : null,
          child: Container(
            padding: paddingSymmetric(6, 2),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: isSelected
                    ? AppColors.primary
                    : Colors.amber.withValues(alpha: .7),
              ),
            ),
            child: Text(
              size.label,
              maxLines: 1,
              style: AppTextStyles.text10Bold.copyWith(
                color: isSelected ? AppColors.white : Colors.amber,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
