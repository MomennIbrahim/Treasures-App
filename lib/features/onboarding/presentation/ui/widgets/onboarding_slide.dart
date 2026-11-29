import 'package:flutter/material.dart';
import 'package:konoz/core/constance/images_paths.dart';
import 'package:konoz/generated/locale_keys.g.dart';

class OnboardingSlide {
  const OnboardingSlide({
    required this.image,
    required this.titleKey,
    required this.subtitleKey,
    required this.fallbackColors,
  });

  /// Full-bleed background (portrait, subject in the upper half).
  final String image;

  /// The word wrapped in *stars* inside the translation is highlighted.
  final String titleKey;
  final String subtitleKey;

  /// Shown when the image asset is missing, so the screen works on day one.
  final List<Color> fallbackColors;
}

abstract final class OnboardingSlides {
  static const List<OnboardingSlide> all = [
    OnboardingSlide(
      image: ImagesPaths.onboarding1,
      titleKey: LocaleKeys.onboarding_slide1_title,
      subtitleKey: LocaleKeys.onboarding_slide1_subtitle,
      fallbackColors: [Color(0xFF3B3A36), Color(0xFF0E0E0D)],
    ),
    OnboardingSlide(
      image: ImagesPaths.onboarding2,
      titleKey: LocaleKeys.onboarding_slide2_title,
      subtitleKey: LocaleKeys.onboarding_slide2_subtitle,
      fallbackColors: [Color(0xFF2F3A44), Color(0xFF0B0D10)],
    ),
    OnboardingSlide(
      image: ImagesPaths.onboarding3,
      titleKey: LocaleKeys.onboarding_slide3_title,
      subtitleKey: LocaleKeys.onboarding_slide3_subtitle,
      fallbackColors: [Color(0xFF443A2C), Color(0xFF100D09)],
    ),
  ];
}
