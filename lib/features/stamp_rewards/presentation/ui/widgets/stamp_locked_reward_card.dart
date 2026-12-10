import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/features/stamp_rewards/data/model/stamp_card_model.dart';
import 'package:konoz/generated/locale_keys.g.dart';

class StampLockedRewardCard extends StatelessWidget {
  final StampCardModel card;

  const StampLockedRewardCard({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final remaining = (card.target - card.filled).clamp(0, card.target);

    return Container(
      padding: paddingAll(14),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.br12,
        border: Border.all(color: AppColors.neutral500.withValues(alpha: .2)),
      ),
      child: Row(
        children: [
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colorScheme.onSurface.withValues(alpha: .06),
            ),
            child: Icon(
              Icons.lock_outline_rounded,
              color: colorScheme.onSurfaceVariant,
              size: 22.sp,
            ),
          ),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  LocaleKeys.stamp_rewards_locked_reward_title.tr(
                    args: [card.rewardSize, '${card.target}'],
                  ),
                  style: AppTextStyles.text12Bold,
                ),
                4.verticalSpace,
                Text(
                  LocaleKeys.stamp_rewards_locked_reward_remaining.tr(
                    args: ['$remaining'],
                  ),
                  style: AppTextStyles.text12Regular.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
