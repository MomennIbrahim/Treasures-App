import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:konoz/core/extension/layout_builder.dart';
import 'package:konoz/core/shared_model.dart/product_item_model.dart';
import 'package:konoz/core/shared_model/product_item_ext.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_image.dart';
import 'package:konoz/core/widgets/quick_add_to_cart_button.dart';
import 'package:konoz/generated/locale_keys.g.dart';

/// Horizontal product recommendations shared by the product and cart screens.
class SimilarProductsSection extends StatelessWidget {
  final List<ProductItemModel> products;

  const SimilarProductsSection({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(top: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            LocaleKeys.product_details_similar_products.tr(),
            style: AppTextStyles.text16Bold,
          ),
          12.verticalSpace,
          LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = constraints.responsive(
                mobile: 140.w,
                tablet: 100.w,
              );
              final itemHeight = constraints.responsive(
                mobile: 285.h,
                tablet: 360.h,
              );

              return SizedBox(
                height: itemHeight,
                child: ListView.separated(
                  padding: EdgeInsets.zero,
                  scrollDirection: Axis.horizontal,
                  itemCount: products.length,
                  separatorBuilder: (_, _) => 16.horizontalSpace,
                  itemBuilder: (context, index) {
                    return _SimilarProductCard(
                      product: products[index],
                      width: itemWidth,
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SimilarProductCard extends StatelessWidget {
  final ProductItemModel product;
  final double width;

  const _SimilarProductCard({required this.product, required this.width});

  @override
  Widget build(BuildContext context) {
    final size = product.displaySize;
    final hasDiscount = size?.hasDiscount ?? false;
    final price = size?.priceAfter ?? product.fromPrice;
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => context.push('/products/${product.id}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppImage.cachedNetwork(
                  product.image ?? '',
                  width: width,
                  height: 170.h,
                  fit: BoxFit.cover,
                  borderRadius: AppRadius.br12,
                ),
                8.verticalSpace,
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.text12Bold,
                ),
                Text(
                  product.collection,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.text10Regular.copyWith(
                    color: colorScheme.secondary,
                  ),
                ),
                4.verticalSpace,
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '$price ${LocaleKeys.general_egp.tr()}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.text12Bold,
                      ),
                    ),
                    if (hasDiscount) ...[
                      6.horizontalSpace,
                      Flexible(
                        child: Text(
                          '${size!.price}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.text10Regular.copyWith(
                            decoration: TextDecoration.lineThrough,
                            color: colorScheme.secondary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          4.verticalSpace,
          Row(
            children: [
              Icon(Icons.star_rounded, color: Colors.amber, size: 14.sp),
              2.horizontalSpace,
              Expanded(
                child: Text(
                  '${product.rating.toStringAsFixed(1)} (${product.reviews})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.text10Regular,
                ),
              ),
              4.horizontalSpace,
              QuickAddToCartButton(product: product, size: 26.r),
            ],
          ),
        ],
      ),
    );
  }
}
