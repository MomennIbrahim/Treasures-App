import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/constance/images_paths.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/features/stamp_rewards/data/model/stamp_card_model.dart';
import 'package:konoz/generated/locale_keys.g.dart';
import 'package:lottie/lottie.dart';

class StampProgressCard extends StatelessWidget {
  final StampCardModel card;

  const StampProgressCard({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: paddingAll(20),
      decoration: BoxDecoration(
        borderRadius: AppRadius.br16,
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            scheme.primary.withValues(alpha: .14),
            scheme.surfaceContainerHighest.withValues(alpha: .65),
          ],
        ),
        border: Border.all(color: scheme.primary.withValues(alpha: .22)),
      ),
      child: Column(
        children: [
          Lottie.asset(
            !card.canClaim
                ? ImagesPaths.giftPremiumLottie
                : ImagesPaths.giftBoxLottie,
            key: ValueKey(!card.canClaim),
            height: 100.h,
            fit: BoxFit.cover,
            repeat: !card.canClaim,
          ),
          10.verticalSpace,
          Text(
            LocaleKeys.stamp_rewards_title.tr(),
            style: AppTextStyles.text18Bold,
            textAlign: TextAlign.center,
          ),
          8.verticalSpace,
          Text(
            LocaleKeys.stamp_rewards_description.tr(
              args: ['${card.target}', card.rewardSize],
            ),
            style: AppTextStyles.text12Regular.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          8.verticalSpace,
          Text(
            LocaleKeys.stamp_rewards_stamp_timing.tr(),
            style: AppTextStyles.text12Regular.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          20.verticalSpace,
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10.w,
            runSpacing: 10.h,
            children: List.generate(
              card.target,
              (index) => _StampCircle(filled: index < card.filled),
            ),
          ),
          14.verticalSpace,
          Text(
            card.canClaim
                ? LocaleKeys.stamp_rewards_eligible.tr()
                : LocaleKeys.stamp_rewards_progress.tr(
                    args: ['${card.filled}', '${card.target}'],
                  ),
            style: AppTextStyles.text14Bold.copyWith(
              color: card.canClaim ? AppColors.primary : scheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _StampCircle extends StatelessWidget {
  final bool filled;

  const _StampCircle({required this.filled});

  @override
  Widget build(BuildContext context) {
    final color = filled ? AppColors.primary : AppColors.neutral500;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: 44.w,
      height: 44.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? color.withValues(alpha: .14) : Colors.transparent,
        border: Border.all(
          color: color.withValues(alpha: filled ? 1 : .45),
          width: 2,
        ),
      ),
      child: Icon(
        filled ? Icons.star_rounded : Icons.star_border_rounded,
        size: 25.sp,
        color: color,
      ),
    );
  }
}
