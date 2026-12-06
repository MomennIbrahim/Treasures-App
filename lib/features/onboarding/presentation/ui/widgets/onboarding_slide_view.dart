import 'package:easy_localization/easy_localization.dart'
    show StringTranslateExtension;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/extension/locale_extension.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_image.dart';
import 'package:konoz/features/onboarding/presentation/ui/widgets/onboarding_slide.dart';
import 'package:konoz/features/onboarding/presentation/ui/widgets/page_controller_x.dart';

/// Gold accent for the highlighted word. Change it to the brand color.
const Color kOnboardingHighlight = Color(0xFFE3C16F);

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
    final theme = Theme.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final isArabic = context.isArabic;
    final width = MediaQuery.sizeOf(context).width;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final titleStyle = theme.textTheme.displaySmall?.copyWith(
      color: Colors.white,
      fontSize: 38.sp,
      height: 1.1,
      fontWeight: FontWeight.w800,
      // Letter spacing would break Arabic letter joining.
      letterSpacing: isArabic ? 0 : -1,
    );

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
                child: AppImage.asset(slide.image),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.25, 0.55, 1.0],
                  colors: [
                    Color(0x66000000),
                    Color(0x00000000),
                    Color(0x59000000),
                    Color(0xF2000000),
                  ],
                ),
              ),
            ),
            Align(
              alignment: AlignmentDirectional.bottomStart,
              child: Padding(
                // Leaves room for the indicator + button stacked above.
                padding: EdgeInsetsDirectional.fromSTEB(
                  24.w,
                  0,
                  24.w,
                  bottomInset + 150.h,
                ),
                child: Opacity(
                  opacity: visibility,
                  child: Transform.translate(
                    offset: Offset(0, 28.h * (1 - visibility)),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Center(
                          child: Text.rich(
                            TextSpan(
                              style: titleStyle,
                              children: _titleSpans(
                                slide.titleKey.tr(),
                                titleStyle?.copyWith(
                                  color: kOnboardingHighlight,
                                  fontSize: 24.sp,
                                ),
                              ),
                            ),
                          ),
                        ),
                        12.verticalSpace,
                        Center(
                          child: Text(
                            slide.subtitleKey.tr(),

                            style: AppTextStyles.text12Bold.copyWith(
                              color: AppColors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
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

  /// "Discover *Perfumes* you'll love" -> the starred part gets [highlight].
  List<InlineSpan> _titleSpans(String text, TextStyle? highlight) {
    final spans = <InlineSpan>[];
    var last = 0;
    for (final m in RegExp(r'\*(.+?)\*').allMatches(text)) {
      if (m.start > last) {
        spans.add(
          TextSpan(
            text: text.substring(last, m.start),
            style: AppTextStyles.text24Bold,
          ),
        );
      }
      spans.add(TextSpan(text: m.group(1), style: highlight));
      last = m.end;
    }
    if (last < text.length) {
      spans.add(
        TextSpan(text: text.substring(last), style: AppTextStyles.text24Bold),
      );
    }
    return spans;
  }
}
