import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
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
import 'package:konoz/generated/locale_keys.g.dart';

class BestSellingItem extends StatelessWidget {
  final ProductItemModel product;
  final bool isLoading;
  final BoxConstraints constraints;
  final String? badgeLabel;

  const BestSellingItem({
    super.key,
    required this.product,
    required this.isLoading,
    required this.constraints,
    this.badgeLabel,
  });

  @override
  Widget build(BuildContext context) {
    final size = product.displaySize;
    final hasDiscount = size?.hasDiscount ?? false;
    final priceAfter = size?.priceAfter ?? product.fromPrice;

    return GestureDetector(
      onTap: isLoading
          ? null
          : () => context.push(
              "${Routes.home}/${Routes.productDetails}",
              extra: product.id,
            ),
      child: Container(
        width: constraints.responsive(mobile: 160.w, tablet: 115.w),
        height: 200.h,
        decoration: BoxDecoration(
          borderRadius: AppRadius.br16,
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withValues(alpha: .12),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: AppRadius.br16,
          child: Stack(
            children: [
              // ── الصورة
              Positioned.fill(
                child: AppImage.cachedNetwork(
                  product.image ?? "",
                  width: double.infinity,
                  height: double.infinity,
                  borderRadius: AppRadius.br16,
                ),
              ),

              // ── gradient ناعم
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.0, 0.45, 1.0],
                      colors: [
                        isLoading
                            ? Colors.transparent
                            : AppColors.black.withValues(alpha: .25),
                        Colors.transparent,
                        isLoading
                            ? Colors.transparent
                            : AppColors.black.withValues(alpha: .88),
                      ],
                    ),
                  ),
                ),
              ),

              // ── البادجات اللي فوق
              PositionedDirectional(
                top: 8,
                start: 8,
                end: 8,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(
                      child: Container(
                        padding: paddingSymmetric(6, 3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: isLoading
                              ? null
                              : const LinearGradient(
                                  colors: [
                                    Color(0xFFFFD54F),
                                    Color(0xFFFFA000),
                                  ],
                                ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.local_fire_department_rounded,
                              size: 12.sp,
                              color: AppColors.black,
                            ),
                            2.horizontalSpace,
                            Flexible(
                              child: Text(
                                badgeLabel ?? LocaleKeys.home_best_selling.tr(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.text10Bold.copyWith(
                                  color: AppColors.black,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (hasDiscount) ...[
                      4.horizontalSpace,
                      Container(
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
                    ],
                  ],
                ),
              ),

              // ── البيانات + زرار الكارت
              PositionedDirectional(
                bottom: 8,
                start: 8,
                end: 8,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.star_rounded,
                                color: Colors.amber,
                                size: 14.sp,
                              ),
                              2.horizontalSpace,
                              Expanded(
                                child: Text(
                                  '${product.rating.toStringAsFixed(1)} (${product.reviews})',
                                  style: AppTextStyles.text10Regular.copyWith(
                                    color: AppColors.white,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          2.verticalSpace,
                          Text(
                            product.name,
                            style: AppTextStyles.text14Bold.copyWith(
                              color: AppColors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          2.verticalSpace,
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  '$priceAfter ${LocaleKeys.general_egp.tr()}',
                                  style: AppTextStyles.text12Bold.copyWith(
                                    color: AppColors.white,
                                  ),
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
                                    style: AppTextStyles.text10Regular.copyWith(
                                      decoration: TextDecoration.lineThrough,
                                      decorationColor: AppColors.white,
                                      decorationThickness: 1.5,
                                      color: AppColors.white.withValues(
                                        alpha: .65,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    6.horizontalSpace,
                    QuickAddToCartButton(
                      product: product,
                      isLoading: isLoading,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
