import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/router/routes.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_image.dart';
import 'package:konoz/features/product_details/data/model/product_details_model.dart';
import 'package:konoz/features/promotion/data/model/promotion_model.dart';
import 'package:konoz/generated/locale_keys.g.dart';

/// كارت منتج داخل العرض: نفس شكل PromotionItem (صورة + gradient + بيانات فوقها).
/// بيتحط جوه GridView، فالعرض والطول بييجوا من الـ grid.
class PromotionProductTile extends StatelessWidget {
  final PromotionProductModel product;
  final bool isLoading;

  /// نسبة خصم العرض نفسه (promotion.percent). null لو العرض مش percentage.
  final num? percent;

  const PromotionProductTile({
    super.key,
    required this.product,
    this.isLoading = false,
    this.percent,
  });

  /// أول مقاس للمنتج.
  ProductSizeModel? get _size =>
      product.sizes.isEmpty ? null : product.sizes.first;

  String _fmt(num v) =>
      v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final isAr = context.locale.languageCode == 'ar';
    final size = _size;
    final priceAfter = size?.discountPrice ?? '--';
    final price = size?.price;
    final showPercent = percent != null && percent! > 0;

    return GestureDetector(
      onTap: isLoading
          ? null
          : () => context.push(
              "${Routes.home}/${Routes.productDetails}",
              extra: product.id,
            ),
      child: Container(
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
              Positioned.fill(
                child: AppImage.cachedNetwork(
                  product.image,
                  width: double.infinity,
                  height: double.infinity,
                  borderRadius: AppRadius.br16,
                ),
              ),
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
              // ── البادجات اللي فوق: "بروموشن" بالأصفر + نسبة خصم العرض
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
                              Icons.local_offer_rounded,
                              size: 12.sp,
                              color: AppColors.black,
                            ),
                            2.horizontalSpace,
                            Flexible(
                              child: Text(
                                LocaleKeys.promotion_badge.tr(),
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
                    if (showPercent) ...[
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
                          '-${_fmt(percent!)}%',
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

              PositionedDirectional(
                bottom: 8,
                start: 8,
                end: 8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      product.localizedName(isAr),
                      style: AppTextStyles.text12Bold.copyWith(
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
                        if (price != null) ...[
                          4.horizontalSpace,
                          Flexible(
                            child: Text(
                              price,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              style: AppTextStyles.text10Regular.copyWith(
                                decoration: TextDecoration.lineThrough,
                                decorationColor: AppColors.white,
                                decorationThickness: 1.5,
                                color: AppColors.white.withValues(alpha: .65),
                              ),
                            ),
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
    );
  }
}
