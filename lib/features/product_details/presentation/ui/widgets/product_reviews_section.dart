import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/features/product_details/data/model/product_details_model.dart';
import 'package:konoz/generated/locale_keys.g.dart';

class ProductReviewsSection extends StatelessWidget {
  final ProductDetailsModel product;
  const ProductReviewsSection({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final reviews = product.reviewList;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "${LocaleKeys.product_details_reviews.tr()} (${product.reviewCount})",
          style: AppTextStyles.text16Bold,
        ),
        12.verticalSpace,
        if (reviews.isEmpty)
          Text(
            LocaleKeys.product_details_no_reviews.tr(),
            style: AppTextStyles.text12Regular.copyWith(
              color: colorScheme.secondary,
            ),
          )
        else
          ...reviews.map((r) => _ReviewItem(review: r)),
      ],
    );
  }
}

class _ReviewItem extends StatelessWidget {
  final ProductReviewModel review;
  const _ReviewItem({required this.review});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final date = review.createdAt == null
        ? ''
        : DateFormat.yMMMd(
            context.locale.toString(),
          ).format(review.createdAt!.toLocal());

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 10.h),
      padding: paddingAll(12),
      decoration: BoxDecoration(
        color: colorScheme.onSurface.withValues(alpha: 0.05),
        borderRadius: AppRadius.br12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  review.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.text12Bold,
                ),
              ),
              Text(date, style: AppTextStyles.text10Regular),
            ],
          ),
          6.verticalSpace,
          Row(
            children: List.generate(
              5,
              (i) => Icon(
                i < review.rating
                    ? Icons.star_rounded
                    : Icons.star_outline_rounded,
                size: 16.sp,
                color: Colors.amber,
              ),
            ),
          ),
          if (review.review.trim().isNotEmpty) ...[
            8.verticalSpace,
            Text(
              review.review,
              style: AppTextStyles.text12Regular.copyWith(height: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}
