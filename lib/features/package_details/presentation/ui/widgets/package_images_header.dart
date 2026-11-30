import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:konoz/core/router/routes.dart';
import 'package:konoz/core/theme/app_text_style.dart';
// عدّل المسار حسب مكان الملف عندك
import 'package:konoz/features/product_details/presentation/ui/widgets/product_gallery.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// صور الباكدج: نفس شكل معرض المنتج (صورة كبيرة على سطح هادي + thumbnails
/// + فتح بملء الشاشة بزوم) + زرار الرجوع.
/// images فاضية = placeholder (وقت الـ skeleton).
class PackageImagesHeader extends StatefulWidget {
  final List<String> images;

  const PackageImagesHeader({super.key, required this.images});

  @override
  State<PackageImagesHeader> createState() => _PackageImagesHeaderState();
}

class _PackageImagesHeaderState extends State<PackageImagesHeader> {
  final PageController _pageController = PageController();
  int _index = 0;

  @override
  void didUpdateWidget(covariant PackageImagesHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_index >= widget.images.length) {
      _index = 0;
      if (_pageController.hasClients) _pageController.jumpToPage(0);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _selectImage(int i) {
    if (!_pageController.hasClients) return;
    _pageController.animateToPage(
      i,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _openFullscreen(int i) async {
    final result = await showProductGallery(
      context,
      images: widget.images,
      initialIndex: i,
    );
    if (!mounted || result == null || result == _index) return;
    if (_pageController.hasClients) _pageController.jumpToPage(result);
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      // فتحنا الشاشة من deep link (مفيش stack)
      context.go(Routes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final images = widget.images;
    final topInset = MediaQuery.of(context).padding.top;
    final current = images.isEmpty ? 0 : _index.clamp(0, images.length - 1);

    return Stack(
      children: [
        if (images.isEmpty)
          Skeleton.leaf(
            child: Container(
              height: 400.h,
              width: double.infinity,
              color: Colors.black12,
            ),
          )
        else
          // Skeleton.ignore عشان الصور متتحولش لـ bones
          Skeleton.ignore(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(28),
              ),
              child: ColoredBox(
                color: galleryBackground(context),
                child: SizedBox(
                  height: 400.h,
                  width: double.infinity,
                  child: Column(
                    children: [
                      Expanded(
                        child: ProductGalleryPager(
                          images: images,
                          controller: _pageController,
                          onPageChanged: (i) => setState(() => _index = i),
                          onTap: _openFullscreen,
                          padding: EdgeInsets.fromLTRB(
                            24.w,
                            topInset + 56.h,
                            24.w,
                            8.h,
                          ),
                        ),
                      ),
                      if (images.length > 1) ...[
                        8.verticalSpace,
                        GalleryThumbnails(
                          images: images,
                          selectedIndex: current,
                          onSelected: _selectImage,
                        ),
                        16.verticalSpace,
                      ] else
                        24.verticalSpace,
                    ],
                  ),
                ),
              ),
            ),
          ),

        // ── رجوع (بداية)
        PositionedDirectional(
          start: 16.w,
          top: topInset + 8.h,
          child: Skeleton.ignore(
            child: FadeInDown(
              child: GalleryCircleButton(
                onTap: _goBack,
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 18.sp,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ),

        // ── عداد الصور (نهاية)
        if (images.length > 1)
          PositionedDirectional(
            end: 16.w,
            top: topInset + 18.h,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: colorScheme.onSurface.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${current + 1}/${images.length}',
                style: AppTextStyles.text12Bold,
              ),
            ),
          ),
      ],
    );
  }
}