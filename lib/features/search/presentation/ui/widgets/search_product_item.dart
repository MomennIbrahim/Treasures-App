import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/router/routes.dart';
import 'package:konoz/core/shared_model.dart/product_item_model.dart';
import 'package:konoz/core/shared_model/product_item_ext.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_image.dart';
import 'package:konoz/core/widgets/custom_rating_widget.dart';
import 'package:konoz/core/widgets/quick_add_to_cart_button.dart';
import 'package:konoz/generated/locale_keys.g.dart';

class SearchProductItem extends StatelessWidget {
  final ProductItemModel product;
  final bool isLoading;

  const SearchProductItem({
    super.key,
    required this.product,
    required this.isLoading,
  });

  /// أقصى عدد مقاسات بيتعرضوا في الكارد، والباقي بيتلخص في "+N".
  static const int _maxVisibleSizes = 3;

  bool get _inStock => product.sizes.any((size) => size.isSellable);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final size = product.displaySize;
    final hasDiscount = size?.hasDiscount ?? false;

    // فيه خصم: السعر بعد الخصم + السعر الأصلي متشطب. مفيش خصم: السعر العادي بس.
    final price = hasDiscount
        ? size!.priceAfter
        : (size?.price ?? product.fromPrice);

    // "متبقي عدد قليل" بتظهر بس لو المنتج متاح فعلاً وحالته مش available/out_of_stock.
    final bool showLowStock =
        _inStock &&
        size != null &&
        size.status != "available" &&
        size.status != "out_of_stock";

    return GestureDetector(
      onTap: isLoading
          ? null
          : () => context.push(
              '${Routes.home}/${Routes.productDetails}',
              extra: product.id,
            ),
      child: Container(
        padding: paddingAll(8),
        decoration: BoxDecoration(
          borderRadius: AppRadius.br8,
          color: colorScheme.onSurface.withValues(alpha: 0.03),
          border: Border.all(color: AppColors.neutral500.withAlpha(40)),
        ),
        // الصورة تاخد طول الكارد اللي بيحدده المحتوى
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: 128.h),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── الصورة
                SizedBox(
                  width: 104.w,
                  child: ClipRRect(
                    borderRadius: AppRadius.br8,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: AppImage.cachedNetwork(
                            product.image ?? "",
                            fit: BoxFit.contain,
                          ),
                        ),

                        // لو مش متاح: طبقة غامقة + كلمة out of stock
                        if (!isLoading && !_inStock)
                          Positioned.fill(
                            child: ColoredBox(
                              color: AppColors.black.withValues(alpha: .55),
                              child: Center(
                                child: Padding(
                                  padding: paddingAll(4),
                                  child: Text(
                                    LocaleKeys.general_out_of_stock.tr(),
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.text12Bold.copyWith(
                                      color: AppColors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                        // بادج الخصم
                        if (hasDiscount)
                          PositionedDirectional(
                            top: 6,
                            start: 6,
                            child: Container(
                              padding: paddingSymmetric(6, 3),
                              decoration: BoxDecoration(
                                color: isLoading
                                    ? Colors.transparent
                                    : AppColors.error700,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '-${size!.discountPercent}%',
                                maxLines: 1,
                                style: AppTextStyles.text10Bold.copyWith(
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                10.horizontalSpace,

                // ── البيانات
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.text14Bold,
                          ),
                          4.verticalSpace,
                          Row(
                            children: [
                              CustomRatingWidget(
                                initialRating: product.rating,
                                width: 12,
                              ),
                              4.horizontalSpace,
                              Expanded(
                                child: Text(
                                  '${product.rating.toStringAsFixed(1)} (${product.reviews})',
                                  style: AppTextStyles.text10Regular,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ], 
                          ),
                          if (product.sizes.isNotEmpty) ...[
                            6.verticalSpace,
                            _SizeChips(
                              labels: product.sizes
                                  .map((s) => s.label.toString())
                                  .toList(),
                              maxVisible: _maxVisibleSizes,
                            ),
                          ],
                          if (showLowStock) ...[
                            4.verticalSpace,
                            Text(
                              LocaleKeys.general_only_few_left.tr(),
                              style: AppTextStyles.text10Bold.copyWith(
                                color: AppColors.warning900,
                              ),
                            ),
                          ],
                        ],
                      ),

                      6.verticalSpace,

                      // ── السعر + زرار الكارت
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (hasDiscount)
                                  Text(
                                    '${size!.price} ${LocaleKeys.general_egp.tr()}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.text10Regular.copyWith(
                                      decoration: TextDecoration.lineThrough,
                                      decorationColor: colorScheme.onSurface
                                          .withValues(alpha: .6),
                                      decorationThickness: 1.5,
                                      color: colorScheme.onSurface.withValues(
                                        alpha: .6,
                                      ),
                                    ),
                                  ),
                                Text(
                                  '$price ${LocaleKeys.general_egp.tr()}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.text12Bold.copyWith(
                                    fontSize: 14.sp,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (_inStock) ...[
                            6.horizontalSpace,
                            QuickAddToCartButton(
                              product: product,
                              isLoading: isLoading,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// شيبس صغيرة للمقاسات (أول [maxVisible] بس + "+N" للباقي).
class _SizeChips extends StatelessWidget {
  final List<String> labels;
  final int maxVisible;

  const _SizeChips({required this.labels, required this.maxVisible});

  @override
  Widget build(BuildContext context) {
    final visible = labels.take(maxVisible).toList();
    final extra = labels.length - visible.length;

    Widget chip(String text) => Container(
      padding: paddingSymmetric(6, 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.amber.withValues(alpha: .7)),
      ),
      child: Text(
        text,
        maxLines: 1,
        style: AppTextStyles.text10Bold.copyWith(color: Colors.amber),
      ),
    );

    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [...visible.map(chip), if (extra > 0) chip('+$extra')],
    );
  }
}
