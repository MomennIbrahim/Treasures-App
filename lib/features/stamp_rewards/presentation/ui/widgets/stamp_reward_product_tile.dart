import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/shared_model.dart/product_item_model.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_image.dart';
import 'package:konoz/core/widgets/custom_rating_widget.dart';
import 'package:konoz/core/widgets/quick_add_to_cart_button.dart';
import 'package:konoz/generated/locale_keys.g.dart';

class StampRewardProductTile extends StatelessWidget {
  final ProductItemModel product;
  final String rewardSize;

  const StampRewardProductTile({
    super.key,
    required this.product,
    required this.rewardSize,
  });

  @override
  Widget build(BuildContext context) {
    final size = _rewardSize;
    if (size == null) return const SizedBox.shrink();
    final colorScheme = Theme.of(context).colorScheme;
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: paddingOnly(bottom: 12),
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
      child: Row(
        children: [
          AppImage.cachedNetwork(
            product.image ?? '',
            width: 110,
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
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.text14Bold,
                  ),
                  8.verticalSpace,
                  Row(
                    children: [
                      CustomRatingWidget(
                        initialRating: product.rating,
                        width: 15,
                      ),
                      2.horizontalSpace,
                      Expanded(
                        child: Text(
                          '${product.rating.toStringAsFixed(1)} (${product.reviews})',
                          style: AppTextStyles.text12Regular,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  12.verticalSpace,
                  Row(
                    children: [
                      Container(
                        padding: paddingSymmetric(6, 3),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: AppRadius.br4,
                        ),
                        child: Text(
                          rewardSize.toUpperCase(),
                          style: AppTextStyles.text12Bold.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        LocaleKeys.stamp_rewards_free.tr(),
                        style: AppTextStyles.text12Bold.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  12.verticalSpace,
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: QuickAddToCartButton(
                      product: product,
                      selectedSize: size,
                      isStampReward: true,
                      size: 38.r,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  ProductSizeModel? get _rewardSize {
    final key = rewardSize.replaceAll(RegExp(r'[^0-9]'), '');
    for (final size in product.sizes) {
      if (size.label.replaceAll(RegExp(r'[^0-9]'), '') == key &&
          size.isSellable) {
        return size;
      }
    }
    return null;
  }
}
