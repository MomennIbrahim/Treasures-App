import 'package:animate_do/animate_do.dart';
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

  @override
  Widget build(BuildContext context) {
    final displayProducts = isLoading
        ? List.generate(8, (_) => ProductItemModel.empty())
        : products;
    final showFooter = !isLoading && footer != null;

    return LayoutBuilder(
      builder: (context, constrains) {
        final itemWidth = constrains.responsive(mobile: 150.w, tablet: 100.w);
        final itemHeight = constrains.responsive(mobile: 315.h, tablet: 380.h);

        return SizedBox(
          height: itemHeight,
          child: LoadMoreListener(
            axis: Axis.horizontal,
            threshold: 200,
            onLoadMore: onLoadMore,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: paddingHorizontal(16),
              itemCount: displayProducts.length + (showFooter ? 1 : 0),
              separatorBuilder: (_, _) => 10.horizontalSpace,
              itemBuilder: (context, index) {
                if (index >= displayProducts.length) {
                  return Padding(
                    padding: EdgeInsetsDirectional.only(end: 16.w),
                    child: footer,
                  );
                }
                return ZoomInDown(
                  child: SizedBox(
                    width: itemWidth,
                    child: CurrentlyTrendingItem(
                      product: displayProducts[index],
                      isLoading: isLoading,
                      constraints: constrains,
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
