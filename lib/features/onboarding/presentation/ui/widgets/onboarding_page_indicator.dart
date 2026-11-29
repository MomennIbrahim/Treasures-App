import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/features/onboarding/presentation/ui/widgets/page_controller_x.dart';

/// Pills that stretch smoothly while the user swipes.
class OnboardingPageIndicator extends StatelessWidget {
  const OnboardingPageIndicator({
    super.key,
    required this.controller,
    required this.count,
  });

  final PageController controller;
  final int count;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final page = controller.currentPage;

        return Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(count, (i) {
            final t = (1 - (page - i).abs()).clamp(0.0, 1.0);
            return Container(
              margin: EdgeInsetsDirectional.only(end: 6.w),
              width: 6.w + (28.w - 6.w) * t,
              height: 6.h,
              decoration: BoxDecoration(
                color: Color.lerp(Colors.white54, AppColors.primary, t),
                borderRadius: AppRadius.br4,
              ),
            );
          }),
        );
      },
    );
  }
}
