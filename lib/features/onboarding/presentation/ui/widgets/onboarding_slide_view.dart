import 'dart:ui' show ImageFilter;

import 'package:animate_do/animate_do.dart';
import 'package:easy_localization/easy_localization.dart'
    show StringTranslateExtension;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_image.dart';
import 'package:konoz/features/onboarding/presentation/ui/widgets/onboarding_slide.dart';
import 'package:konoz/features/onboarding/presentation/ui/widgets/page_controller_x.dart';

class OnboardingSlideView extends StatelessWidget {
  const OnboardingSlideView({
    super.key,
    required this.slide,
    required this.index,
    required this.controller,
  });

  final OnboardingSlide slide;
  final int index;
  final PageController controller;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final width = MediaQuery.sizeOf(context).width;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final radius = AppRadius.br16;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final delta = controller.currentPage - index;
        final direction = isRtl ? -1.0 : 1.0;
        final visibility = (1 - delta.abs()).clamp(0.0, 1.0);

        return Stack(
          fit: StackFit.expand,
          children: [
            // Parallax: the image drifts slower than the page itself.
            Transform.translate(
              offset: Offset(delta * width * .12 * direction, 0),
              child: Transform.scale(
                scale: 1.25,
                child: AppImage.asset(slide.image, fit: BoxFit.fill),
              ),
            ),
            for (
              var imageIndex = 0;
              imageIndex < slide.foregroundImages.length;
              imageIndex++
            )
              Positioned.fill(
                child: visibility == 0
                    ? const SizedBox.shrink()
                    : _buildForegroundImage(
                        context,
                        image: slide.foregroundImages[imageIndex],
                        imageIndex: imageIndex,
                      ),
              ),
            Positioned(
              left: 14.w,
              right: 14.w,
              bottom: bottomInset + 6.h,
              child: ClipRRect(
                borderRadius: radius,
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
                  child: Container(
                    padding: paddingOnly(
                      left: 20,
                      top: 20,
                      right: 20,
                      bottom: 130,
                    ),
                    color: const Color.fromARGB(88, 71, 60, 71),
                    child: Opacity(
                      opacity: visibility,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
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
                              color: AppColors.white,
                              height: 1.4,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildForegroundImage(
    BuildContext context, {
    required String image,
    required int imageIndex,
  }) {
    final size = MediaQuery.sizeOf(context);
    final imageWidget = AppImage.asset(image, fit: BoxFit.contain);

    if (slide.foregroundAnimation ==
        OnboardingForegroundAnimation.slideFromSides) {
      final entersFromLeft = imageIndex == 0;
      final bottle = entersFromLeft
          ? SlideInLeft(
              key: ValueKey('bottle-$index-$imageIndex'),
              from: size.width,
              duration: const Duration(milliseconds: 950),
              delay: Duration(milliseconds: imageIndex * 180),
              curve: Curves.easeOutBack,
              child: imageWidget,
            )
          : SlideInRight(
              key: ValueKey('bottle-$index-$imageIndex'),
              from: size.width,
              duration: const Duration(milliseconds: 950),
              delay: Duration(milliseconds: imageIndex * 180),
              curve: Curves.easeOutBack,
              child: imageWidget,
            );

      return Align(
        alignment: Alignment(entersFromLeft ? -1 : 1, -0.8),
        child: SizedBox(
          width: size.width * 0.68,
          height: size.height * 0.8,
          child: bottle,
        ),
      );
    }

    return FadeInDown(
      key: ValueKey('bottle-$index-$imageIndex'),
      from: 220,
      duration: const Duration(milliseconds: 850),
      curve: Curves.easeOutCubic,
      child: Transform.translate(
        offset: Offset(0, -size.height * slide.foregroundLift),
        child: imageWidget,
      ),
    );
  }
}
