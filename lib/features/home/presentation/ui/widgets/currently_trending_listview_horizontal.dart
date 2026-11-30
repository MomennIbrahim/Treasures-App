import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/extension/layout_builder.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/pagination/load_more_listener.dart';
import 'package:konoz/core/shared_model.dart/product_item_model.dart';
import 'package:konoz/features/home/presentation/ui/widgets/currently_trending_item.dart';

class CurrentlyTrendingListviewHorizontal extends StatelessWidget {
  final List<ProductItemModel> products;
  final bool isLoading;

  /// بيتنادى لما اليوزر يقرّب من آخر الليست
  final VoidCallback onLoadMore;

  /// loading / إعادة في آخر الليست (null = مفيش)
  final Widget? footer;

  const CurrentlyTrendingListviewHorizontal({
    super.key,
    required this.products,
    required this.isLoading,
    required this.onLoadMore,
    this.footer,
  });

  static const int _rowsCount = 2;

  @override
  Widget build(BuildContext context) {
    final displayProducts = isLoading
        ? List.generate(8, (_) => ProductItemModel.empty())
        : products;
    final showFooter = !isLoading && footer != null;

    return LayoutBuilder(
      builder: (context, constrains) {
        // نفس ارتفاع الصف القديم، فالكارت مش هيحصله overflow
        final rowHeight = constrains.responsive(mobile: 235.h, tablet: 280.h);
        // نفس عرض الكارت جوه CurrentlyTrendingItem
        final itemWidth = constrains.responsive(mobile: 140.w, tablet: 100.w);
        final spacing = 8.w;

        return SizedBox(
          height: (rowHeight * _rowsCount) + spacing,
          child: LoadMoreListener(
            axis: Axis.horizontal,
            threshold: 200,
            onLoadMore: onLoadMore,
            child: CustomScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: paddingHorizontal(16),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: _rowsCount, // صفين فوق بعض
                      mainAxisSpacing: spacing, // المسافة الأفقية بين الأعمدة
                      crossAxisSpacing: spacing, // المسافة الرأسية بين الصفين
                      mainAxisExtent: itemWidth, // عرض الكارت
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => CurrentlyTrendingItem(
                        product: displayProducts[index],
                        isLoading: isLoading,
                        constraints: constrains,
                      ),
                      childCount: displayProducts.length,
                    ),
                  ),
                ),
                if (showFooter)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(end: 16.w),
                      child: footer,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
