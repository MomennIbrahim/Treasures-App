import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/constance/images_paths.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/widgets/app_button.dart';
import 'package:konoz/generated/locale_keys.g.dart';
import 'package:lottie/lottie.dart';

class PerfumeIntroView extends StatelessWidget {
  const PerfumeIntroView({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: paddingAll(24),
      child: Column(
        children: [
          LottieBuilder.asset(ImagesPaths.aiLottie),
          24.verticalSpace,
          Text(
            LocaleKeys.perfume_match_intro_title.tr(),
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          12.verticalSpace,
          Text(
            LocaleKeys.perfume_match_intro_subtitle.tr(),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const Spacer(),
          AppButton(onPressed: onStart, label: LocaleKeys.perfume_match_start),
        ],
      ),
    );
  }
}
