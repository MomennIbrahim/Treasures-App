import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:konoz/core/extension/layout_builder.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/router/routes.dart';
import 'package:konoz/core/shared_model.dart/product_item_model.dart';
import 'package:konoz/core/shared_model/product_item_ext.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_image.dart';
import 'package:konoz/core/widgets/quick_add_to_cart_button.dart';
import 'package:konoz/features/cart/presentation/controller/cart/cart_cubit.dart';
import 'package:konoz/features/product_details/presentation/ui/screens/product_details_screen.dart';
import 'package:konoz/generated/locale_keys.g.dart' show LocaleKeys;

class CurrentlyTrendingItem extends StatelessWidget {
  final ProductItemModel product;
  final bool isLoading;
  final BoxConstraints constraints;
  final double? imageHeight;

  const CurrentlyTrendingItem({
    super.key,
    required this.product,
    required this.isLoading,
    required this.constraints,
    this.imageHeight,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final size = product.displaySize;
    final hasDiscount = size?.hasDiscount ?? false;
    final priceAfter = size?.priceAfter ?? product.fromPrice;
    final heroTag = ProductDetailsArgs.buildHeroTag(product.id);
    final isProductInCart = context.select<CartCubit, bool>(
      (cubit) => cubit.state.items.any(
        (item) =>
            item.type == 'product' &&
            !item.isStampReward &&
            item.productId?.trim() == product.id.trim(),
      ),
    );
    final quickAddToCartButton = QuickAddToCartButton(
      product: product,
      isLoading: isLoading,
      size: constraints.responsive(mobile: 26.r, tablet: 30.r),
    );
    final productImage = AppImage.cachedNetwork(
      product.image ?? "",
      height:
          imageHeight ?? constraints.responsive(mobile: 175.h, tablet: 300.h),
      width: double.infinity,
      fit: BoxFit.cover,
      borderRadius: AppRadius.only(
        topLeft: AppRadius.radius12,
        bottomRight: AppRadius.radius12,
      ),
    );

    return GestureDetector(
      onTap: isLoading
          ? null
          : () => context.push(
              "${Routes.home}/${Routes.productDetails}",
              extra: ProductDetailsArgs(
                productId: product.id,
                heroImage: product.image,
              ),
            ),
      child: Container(
        width: constraints.responsive(mobile: 140.w, tablet: 100.w),
        decoration: BoxDecoration(
          borderRadius: AppRadius.br16,
          color: Colors.transparent,
          border: Border.all(color: colorScheme.onSurfaceVariant.withAlpha(20)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                isLoading || heroTag == null
                    ? productImage
                    : Hero(tag: heroTag, child: productImage),
                if (hasDiscount)
                  Positioned(
                    top: 6,
                    left: 6,
                    child: CircleAvatar(
                      backgroundColor: isLoading
                          ? Colors.transparent
                          : AppColors.error700,
                      radius: constraints.responsive(
                        mobile: 13.r,
                        tablet: 18.r,
                      ),
                      child: Text(
                        '${size!.discountPercent}%',
                        style: AppTextStyles.text10Bold,
                      ),
                    ),
                  ),
              ],
            ),
            8.verticalSpace,
            Padding(
              padding: paddingHorizontal(8),
              child: Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.text14Bold,
              ),
            ),
            Padding(
              padding: paddingHorizontal(8),
              child: Text(
                product.collection,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.text10Regular,
              ),
            ),
            2.verticalSpace,
            Padding(
              padding: paddingHorizontal(8),
              child: Row(
                children: [
                  Flexible(
                    flex: 2,
                    child: Text(
                      '$priceAfter ${LocaleKeys.general_egp.tr()}',
                      style: AppTextStyles.text12Bold,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (hasDiscount) ...[
                    4.horizontalSpace,
                    Flexible(
                      child: Text(
                        '${size!.price}',
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: AppTextStyles.text12Regular.copyWith(
                          decoration: TextDecoration.lineThrough,
                          decorationColor: AppColors.primary,
                          decorationThickness: 1.8,
                          color: colorScheme.onSurfaceVariant.withAlpha(150),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (!isLoading && !isProductInCart && size != null) ...[
              Padding(
                padding: paddingSymmetric(8, 2),
                child: Text(
                  size.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.text10Regular.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (product.sillage.trim().isNotEmpty)
                Padding(
                  padding: paddingHorizontal(8),
                  child: Text(
                    '${LocaleKeys.product_details_sillage.tr()}: ${product.sillage}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.text10Regular.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
            8.verticalSpace,

            // ── التقييم + زرار الإضافة للسلة في نفس الصف
            Padding(
              padding: paddingHorizontal(8),
              child: Row(
                children: [
                  Icon(Icons.star, color: Colors.amber, size: 14.sp),
                  2.horizontalSpace,
                  Expanded(
                    child: Text(
                      '${product.rating.toStringAsFixed(1)} (${product.reviews})',
                      style: AppTextStyles.text10Regular,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (!isProductInCart) quickAddToCartButton,
                ],
              ),
            ),
            if (isProductInCart) ...[
              8.verticalSpace,
              Padding(
                padding: paddingHorizontal(8),
                child: quickAddToCartButton,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
