import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/shared_model.dart/product_item_model.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_image.dart';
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

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: paddingAll(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: .35),
        borderRadius: AppRadius.br12,
        border: Border.all(color: AppColors.neutral500.withValues(alpha: .2)),
      ),
      child: Row(
        children: [
          AppImage.cachedNetwork(
            product.image ?? '',
            width: 68.w,
            height: 68.w,
            fit: BoxFit.cover,
            borderRadius: AppRadius.br8,
          ),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.text12Bold,
                ),
                4.verticalSpace,
                Text(
                  rewardSize,
                  style: AppTextStyles.text10Regular.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                4.verticalSpace,
                Text(
                  LocaleKeys.stamp_rewards_free.tr(),
                  style: AppTextStyles.text12Bold.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          8.horizontalSpace,
          QuickAddToCartButton(
            product: product,
            selectedSize: size,
            isStampReward: true,
            size: 38.r,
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
