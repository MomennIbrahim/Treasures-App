import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:konoz/core/router/routes.dart';
import 'package:konoz/core/services/share_service.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/custom_back_icon.dart';
import 'package:konoz/features/product_details/data/model/product_details_model.dart';
import 'package:konoz/features/product_details/presentation/controllers/product_details/product_details_cubit.dart';
import 'package:konoz/features/product_details/presentation/ui/widgets/product_size_item.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'product_gallery.dart';

class ProductImagesAndSizingSection extends StatefulWidget {
  final ProductDetailsModel productDetails;

  /// صورة الكارت: بتتعرض أثناء التحميل بدل الصور الوهمية
  final String? heroImage;
  final bool isLoading;
  final String? heroTag;

  const ProductImagesAndSizingSection({
    super.key,
    required this.productDetails,
    this.heroImage,
    this.isLoading = false,
    this.heroTag,
  });

  @override
  State<ProductImagesAndSizingSection> createState() =>
      _ProductImagesAndSizingSectionState();
}

class _ProductImagesAndSizingSectionState
    extends State<ProductImagesAndSizingSection> {
  final PageController _pageController = PageController();
  int _index = 0;

  List<String> get _images => (widget.isLoading && widget.heroImage != null)
      ? [widget.heroImage!]
      : widget.productDetails.images;

  @override
  void didUpdateWidget(covariant ProductImagesAndSizingSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    // مثلًا: صورة الكارت وقت التحميل ← الصور الحقيقية
    if (_index >= _images.length) {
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
      images: _images,
      initialIndex: i,
    );
    if (!mounted || result == null || result == _index) return;
    if (_pageController.hasClients) _pageController.jumpToPage(result);
  }

  void goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      // فتحنا الشاشة من deep link (مفيش stack)
      context.go(Routes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final images = _images;

    final imageHeight = 450.h;
    final overlap = 28.h;
    final topInset = MediaQuery.of(context).padding.top;
    final current = images.isEmpty ? 0 : _index.clamp(0, images.length - 1);

    return SliverToBoxAdapter(
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          // ── الصور (Parallax) — Skeleton.ignore عشان الصورة متتحولش لـ bones
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: imageHeight,
            child: Skeleton.ignore(
              child: _ParallaxHeader(
                child: ColoredBox(
                  color: galleryBackground(context),
                  child: images.isEmpty
                      ? const SizedBox.expand()
                      : ProductGalleryPager(
                          images: images,
                          controller: _pageController,
                          onPageChanged: (i) => setState(() => _index = i),
                          onTap: _openFullscreen,
                          heroTag: widget.heroTag,
                          padding: EdgeInsets.fromLTRB(
                            24.w,
                            topInset + 64.h,
                            24.w,
                            overlap + 28.h,
                          ),
                        ),
                ),
              ),
            ),
          ),

          // ── الـ sheet اللي بتطلع فوق الصورة: thumbnails + المقاسات (من غير شادو)
          Padding(
            padding: EdgeInsets.only(top: imageHeight - overlap),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.only(top: 14.h),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
              ),
              child: Column(
                children: [
                  if (images.length > 1) ...[
                    Skeleton.ignore(
                      child: GalleryThumbnails(
                        images: images,
                        selectedIndex: current,
                        onSelected: _selectImage,
                      ),
                    ),
                    14.verticalSpace,
                  ],
                  BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
                    buildWhen: (previous, current) =>
                        previous.selectedSize != current.selectedSize,
                    builder: (context, state) {
                      final sizes = widget.productDetails.sizes;
                      return SizedBox(
                        height: 40.h,
                        child: ListView.separated(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          scrollDirection: Axis.horizontal,
                          itemCount: sizes.length,
                          separatorBuilder: (context, index) =>
                              10.horizontalSpace,
                          itemBuilder: (context, index) {
                            final size = sizes[index];
                            final isSelected =
                                state.selectedSize?.displayName ==
                                size.displayName;

                            return FadeInRight(
                              from: 30,
                              delay: Duration(milliseconds: 150 + index * 80),
                              child: ProductSizeItem(
                                size: size,
                                isSelected: isSelected,
                                onTap: () => context
                                    .read<ProductDetailsCubit>()
                                    .selectSize(size),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // ── الشير + عداد الصور: صف واحد فوق الـ sheet (على نفس الخط)
          PositionedDirectional(
            top: imageHeight - overlap - 42.r - 12.h,
            start: 16.w,
            end: 16.w,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // مشاركة (بداية)
                FadeInUp(
                  child: Builder(
                    builder: (btnContext) => Opacity(
                      opacity: widget.isLoading ? 0.4 : 1,
                      child: GalleryCircleButton(
                        onTap: widget.isLoading
                            ? null
                            : () => ShareService.shareProduct(
                                btnContext,
                                id: widget.productDetails.id,
                                name: widget.productDetails.name,
                              ),
                        child: HugeIcon(
                          icon: HugeIcons.strokeRoundedShare01,
                          color: colorScheme.onSurface,
                          size: 20.sp,
                        ),
                      ),
                    ),
                  ),
                ),

                // عداد الصور (نهاية)
                if (images.length > 1)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.onSurface.withValues(alpha: .08),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${current + 1}/${images.length}',
                      style: AppTextStyles.text12Bold,
                    ),
                  ),
              ],
            ),
          ),

          // ── رجوع (بداية)
          PositionedDirectional(
            top: 0,
            start: 16.w,
            child: SafeArea(child: FadeInDown(child: CustomBackIcon())),
          ),
        ],
      ),
    );
  }
}

/// بيحرّك الصورة لتحت بـ 40% من سرعة السكرول، فالمحتوى بيعدّي فوقها أسرع منها.
class _ParallaxHeader extends StatefulWidget {
  final Widget child;
  const _ParallaxHeader({required this.child});

  @override
  State<_ParallaxHeader> createState() => _ParallaxHeaderState();
}

class _ParallaxHeaderState extends State<_ParallaxHeader> {
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
  }

  @override
  Widget build(BuildContext context) {
    final position = _position;

    return ClipRect(
      child: AnimatedBuilder(
        animation: position ?? const AlwaysStoppedAnimation<double>(0),
        child: widget.child,
        builder: (context, child) {
          final pixels = (position != null && position.hasPixels)
              ? position.pixels
              : 0.0;
          final dy = pixels > 0 ? pixels * 0.4 : 0.0;
          return Transform.translate(offset: Offset(0, dy), child: child);
        },
      ),
    );
  }
}
