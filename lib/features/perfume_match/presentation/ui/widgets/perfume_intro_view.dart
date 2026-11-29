import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:konoz/generated/locale_keys.g.dart';

class PerfumeIntroView extends StatelessWidget {
  const PerfumeIntroView({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.all(24.w),
      child: Column(
        children: [
          const Spacer(),
          Container(
            padding: EdgeInsets.all(28.w),
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: .10),
              shape: BoxShape.circle,
            ),
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedAiChat02,
              size: 44.sp,
              color: scheme.primary,
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            LocaleKeys.perfume_match_intro_title.tr(),
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            LocaleKeys.perfume_match_intro_subtitle.tr(),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onStart,
              child: Text(LocaleKeys.perfume_match_start.tr()),
            ),
          ),
        ],
      ),
    );
  }
}
