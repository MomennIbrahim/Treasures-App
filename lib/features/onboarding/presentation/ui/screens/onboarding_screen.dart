import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/extension/locale_extension.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_button.dart';
import 'package:konoz/features/onboarding/presentation/ui/widgets/onboarding_page_indicator.dart';
import 'package:konoz/features/onboarding/presentation/ui/widgets/onboarding_slide.dart';
import 'package:konoz/features/onboarding/presentation/ui/widgets/onboarding_slide_view.dart';
import 'package:konoz/generated/locale_keys.g.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onFinished});

  /// Called by "Get Started" and "Skip". Save the flag and navigate there.
  final VoidCallback onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _slides = OnboardingSlides.all;

  final PageController _controller = PageController();
  int _index = 0;
  bool _precached = false;

  bool get _isLast => _index == _slides.length - 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Only once: this method also runs on every locale change, and
    // re-decoding all the slide images then makes the switch janky.
    if (_precached) return;
    _precached = true;
    for (final slide in _slides) {
      precacheImage(AssetImage(slide.image), context, onError: (_, _) {});
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPrimary() {
    if (_isLast) {
      widget.onFinished();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: _slides.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (_, i) => OnboardingSlideView(
                slide: _slides[i],
                index: i,
                controller: _controller,
              ),
            ),

            // Top bar: language switch + skip.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: paddingSymmetric(24, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => context.isArabic
                            ? context.setLocale(const Locale('en'))
                            : context.setLocale(const Locale('ar')),
                        child: Row(
                          children: [
                            Text(
                              context.isArabic ? "English" : "العربية",
                              style: AppTextStyles.text14Bold.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            4.horizontalSpace,
                            Icon(Icons.language, color: AppColors.white),
                          ],
                        ),
                      ),
                      AnimatedOpacity(
                        duration: const Duration(milliseconds: 250),
                        opacity: _isLast ? 0 : 1,
                        child: IgnorePointer(
                          ignoring: _isLast,
                          child: _GlassButton(
                            label: LocaleKeys.onboarding_skip.tr(),
                            onTap: widget.onFinished,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom: indicator + primary button.
            Positioned(
              left: 0,
              right: 0,
              bottom: 4.h,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: paddingOnly(
                    left: 24,
                    top: 24,
                    right: 24,
                    bottom: 16,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // The indicator repaints on every scroll frame; isolate
                      // it so the rest of the screen isn't repainted with it.
                      RepaintBoundary(
                        child: OnboardingPageIndicator(
                          controller: _controller,
                          count: _slides.length,
                        ),
                      ),
                      24.verticalSpace,
                      AnimatedSwitcher(
                        key: ValueKey(_isLast),
                        duration: const Duration(milliseconds: 250),
                        child: AppButton(
                          height: 45,
                          padding: paddingHorizontal(32),
                          buttonColor: AppColors.primary,
                          borderRadius: AppRadius.br16,
                          onPressed: _onPrimary,

                          label: _isLast
                              ? LocaleKeys.onboarding_get_started.tr()
                              : LocaleKeys.onboarding_next.tr(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Translucent "glass" pill used for Skip.
///
/// No BackdropFilter on purpose: a live blur over a PageView that is
/// animating is re-computed every frame and is the heaviest thing on this
/// screen. A translucent fill + hairline border looks almost the same and
/// costs nothing.
class _GlassButton extends StatelessWidget {
  const _GlassButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: .32),
      shape: StadiumBorder(
        side: BorderSide(color: Colors.white.withValues(alpha: .22)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: paddingSymmetric(16, 8),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
