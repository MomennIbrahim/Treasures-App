import 'dart:ui' show ImageFilter;

import 'package:easy_localization/easy_localization.dart'
    show StringTranslateExtension;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/features/onboarding/presentation/ui/widgets/onboarding_slide.dart';
import 'package:konoz/features/onboarding/presentation/ui/widgets/page_controller_x.dart';

const Color kOnboardingPink = Color(0xFFFF7A9C);

/// Frosted glass panel: title + subtitle of the current page, then [footer]
/// (the indicator and the button). The panel stays still while pages swipe.
class OnboardingGlassPanel extends StatelessWidget {
  const OnboardingGlassPanel({
    super.key,
    required this.slides,
    required this.controller,
    required this.footer,
  });

  final List<OnboardingSlide> slides;
  final PageController controller;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22.r);

    // ClipRRect keeps the blur inside the rounded corners.
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 16.h),
          decoration: BoxDecoration(
            borderRadius: radius,
            // Smoky tint, so white text stays readable on light images.
            color: const Color(0x59302830),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [_buildTexts(context), 16.verticalSpace, footer],
          ),
        ),
      ),
    );
  }

  /// All texts are stacked, so the panel takes the tallest height and
  /// doesn't jump between pages.
  Widget _buildTexts(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Stack(
          alignment: Alignment.center,
          children: [
            for (var i = 0; i < slides.length; i++)
              _buildText(
                context,
                slides[i],
                (1 - (controller.currentPage - i).abs()).clamp(0.0, 1.0),
              ),
          ],
        );
      },
    );
  }

  Widget _buildText(
    BuildContext context,
    OnboardingSlide slide,
    double visibility,
  ) {
    return Opacity(
      opacity: visibility,
      child: Transform.translate(
        offset: Offset(0, 16.h * (1 - visibility)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              // The image has one color title, so drop the * markers.
              slide.titleKey.tr().replaceAll('*', ''),
              style: AppTextStyles.text24Bold.copyWith(
                color: AppColors.white,
                height: 1.25,
              ),
              textAlign: TextAlign.center,
            ),
            10.verticalSpace,
            Text(
              slide.subtitleKey.tr(),
              style: AppTextStyles.text12Bold.copyWith(
                color: const Color(0xE6FFFFFF),
                fontWeight: FontWeight.w400,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
