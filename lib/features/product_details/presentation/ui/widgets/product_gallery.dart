import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_image.dart';

/// لون سطح الصور: درجة خفيفة فوق لون الشاشة (opaque).
Color galleryBackground(BuildContext context) {
  final theme = Theme.of(context);
  return Color.alphaBlend(
    theme.colorScheme.onSurface.withValues(alpha: .0),
    theme.scaffoldBackgroundColor,
  );
}

/// صورة منتج. في الـ Light mode بنعمل multiply بلون السطح،
/// فالخلفية البيضا في الـ packshot بتدوب في السطح من غير مربع أبيض حواليها.
class GalleryImage extends StatelessWidget {
  final String url;
  final BoxFit fit;

  const GalleryImage({super.key, required this.url, this.fit = BoxFit.contain});

  @override
  Widget build(BuildContext context) {
    final image = AppImage.cachedNetwork(url, fit: fit);
    if (Theme.of(context).brightness != Brightness.light) return image;

    return ColorFiltered(
      colorFilter: ColorFilter.mode(
        galleryBackground(context),
        BlendMode.multiply,
      ),
      child: image,
    );
  }
}

// ─────────────────────────────────────────────────────────────
// الصفحات الرئيسية (صورة واحدة في النص + ظل تحتها)
// ─────────────────────────────────────────────────────────────
class ProductGalleryPager extends StatelessWidget {
  final List<String> images;
  final PageController controller;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onTap;
  final EdgeInsets padding;
  final String? heroTag;

  const ProductGalleryPager({
    super.key,
    required this.images,
    required this.controller,
    required this.onPageChanged,
    required this.onTap,
    required this.padding,
    this.heroTag,
  });

  double _currentPage() {
    if (controller.hasClients) {
      final position = controller.position;
      if (position.hasPixels && position.hasContentDimensions) {
        return controller.page ?? controller.initialPage.toDouble();
      }
    }
    return controller.initialPage.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: controller,
      itemCount: images.length,
      onPageChanged: onPageChanged,
      itemBuilder: (context, i) => AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          final t = (_currentPage() - i).abs().clamp(0.0, 1.0).toDouble();
          return Transform.scale(
            scale: 1 - (t * 0.12),
            child: Opacity(opacity: 1 - (t * 0.5), child: child),
          );
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onTap(i),
          child: Padding(
            padding: padding,
            child: Stack(
              children: [
                // ظل أرضي ناعم تحت الزجاجة
                Align(
                  alignment: Alignment.bottomCenter,
                  child: FractionallySizedBox(
                    widthFactor: .5,
                    child: Container(
                      height: 10.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(100),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: .22),
                            blurRadius: 22,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: i == 0 && heroTag != null
                      ? Hero(
                          tag: heroTag!,
                          flightShuttleBuilder:
                              (
                                flightContext,
                                animation,
                                flightDirection,
                                fromHeroContext,
                                toHeroContext,
                              ) {
                                return AppImage.cachedNetwork(
                                  images[i],
                                  fit: BoxFit.contain,
                                );
                              },
                          child: AppImage.cachedNetwork(
                            images[i],
                            fit: BoxFit.contain,
                          ),
                        )
                      : GalleryImage(url: images[i]),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// شريط الـ thumbnails
// ─────────────────────────────────────────────────────────────
class GalleryThumbnails extends StatelessWidget {
  final List<String> images;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const GalleryThumbnails({
    super.key,
    required this.images,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final side = 58.r;

    return SizedBox(
      height: side,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        separatorBuilder: (_, _) => SizedBox(width: 8.w),
        itemBuilder: (context, i) {
          final selected = i == selectedIndex;
          return GestureDetector(
            onTap: () => onSelected(i),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: selected ? 1 : .6,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: side,
                height: side,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: galleryBackground(context),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected
                        ? AppColors.primary
                        : onSurface.withValues(alpha: .08),
                    width: selected ? 1.6 : 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: GalleryImage(url: images[i]),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// المعرض بملء الشاشة (سوايب + زوم). بيرجّع آخر index اتشاف.
// ─────────────────────────────────────────────────────────────
Future<int?> showProductGallery(
  BuildContext context, {
  required List<String> images,
  required int initialIndex,
}) {
  return Navigator.of(context, rootNavigator: true).push<int>(
    PageRouteBuilder<int>(
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, animation, secondaryAnimation) =>
          _FullscreenGallery(images: images, initialIndex: initialIndex),
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

class _FullscreenGallery extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const _FullscreenGallery({required this.images, required this.initialIndex});

  @override
  State<_FullscreenGallery> createState() => _FullscreenGalleryState();
}

class _FullscreenGalleryState extends State<_FullscreenGallery> {
  late final PageController _controller = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final padding = MediaQuery.of(context).padding;

    return PopScope(
      canPop: false,
      // زرار الرجوع / السوايب بيرجّعوا آخر index عشان الشاشة اللي ورا تتزامن
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        Navigator.of(context).pop(_index);
      },
      child: Scaffold(
        backgroundColor: galleryBackground(context),
        body: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: widget.images.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) => InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: SizedBox.expand(
                  child: Padding(
                    padding: EdgeInsets.all(16.r),
                    child: GalleryImage(url: widget.images[i]),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              top: padding.top + 8,
              start: 8,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(_index),
                icon: Icon(Icons.close_rounded, color: onSurface),
              ),
            ),
            if (widget.images.length > 1)
              Positioned(
                bottom: padding.bottom + 20,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    '${_index + 1} / ${widget.images.length}',
                    style: AppTextStyles.text12Bold.copyWith(color: onSurface),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// زرار دايري فوق الصور (لونه من الـ theme فيبان في الـ light والـ dark).
class GalleryCircleButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  const GalleryCircleButton({super.key, required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface.withValues(alpha: .92),
      shape: const CircleBorder(),
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: .25),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42.r,
          height: 42.r,
          child: Center(child: child),
        ),
      ),
    );
  }
}
