import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_shimmer.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/custom_rating_widget.dart';
import 'package:konoz/features/product_details/data/model/product_details_model.dart';
import 'package:konoz/features/product_details/presentation/controllers/product_details/product_details_cubit.dart';
import 'package:konoz/features/product_details/presentation/ui/widgets/add_to_cart_button.dart';
import 'package:konoz/features/product_details/presentation/ui/widgets/product_details_error_view.dart';
import 'package:konoz/features/product_details/presentation/ui/widgets/product_images_and_sizing_section.dart';
import 'package:konoz/features/product_details/presentation/ui/widgets/product_information_section.dart';
import 'package:konoz/generated/locale_keys.g.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ProductDetailsScreen extends StatefulWidget {
  final String productId;
  const ProductDetailsScreen({super.key, required this.productId});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    context.read<ProductDetailsCubit>().getProductDetails(
      productId: widget.productId,
    );
  }

  String _fmt(num v) =>
      v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(2);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
        builder: (context, state) {
          final isLoading = state.isLoading || state.isInitial;

          // فشل أو product = null بعد التحميل: واجهة خطأ + رجوع + Retry.
          // (الـ empty() بيتستخدم وقت التحميل بس، مش بيانات وهمية في الفشل)
          if (!isLoading && state.product == null) {
            return ProductDetailsErrorView(onRetry: _load);
          }

          final product = state.product ?? ProductDetailsModel.empty();

          return Skeletonizer(
            enabled: isLoading,
            effect: AppShimmer.effect(context),
            child: Stack(
              children: [
                CustomScrollView(
                  slivers: [
                    ProductImagesAndSizingSection(productDetails: product),
                    SliverPadding(
                      padding: paddingAll(16),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.name,
                                        style: AppTextStyles.text18Bold,
                                      ),
                                      6.verticalSpace,
                                      Row(
                                        children: [
                                          CustomRatingWidget(
                                            initialRating: double.parse(
                                              product.rate.toString(),
                                            ),
                                          ),
                                          2.horizontalSpace,
                                          Flexible(
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(
                                                "${product.rate} | ${product.reviewCount} ${LocaleKeys.product_details_reviews.tr()}",
                                                style: AppTextStyles.text12Bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                8.horizontalSpace,
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "${LocaleKeys.product_details_longevity.tr()}: ${product.longevity}",
                                        style: AppTextStyles.text12Regular,
                                      ),
                                      6.verticalSpace,
                                      Text(
                                        "${LocaleKeys.product_details_sillage.tr()}: ${product.sillage}",
                                        style: AppTextStyles.text12Regular,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    SliverPadding(
                      padding: paddingOnly(
                        left: 16,
                        right: 16,
                        bottom: 170,
                        top: 12,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: ProductInformationSection(product: product),
                      ),
                    ),
                  ],
                ),

                _addToCartButtonAndPriceWidget(colorScheme, product, context),
              ],
            ),
          );
        },
      ),
    );
  }

  Positioned _addToCartButtonAndPriceWidget(
    ColorScheme colorScheme,
    ProductDetailsModel product,
    BuildContext context,
  ) {
    return Positioned(
      bottom: 10,
      right: 16,
      left: 16,
      child: Container(
        padding: paddingVertical(8),
        decoration: BoxDecoration(color: colorScheme.onSecondary),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
                buildWhen: (previous, current) =>
                    previous.selectedSize != current.selectedSize ||
                    previous.product != current.product,
                builder: (context, state) {
                  final size = state.selectedSize ?? product.sizes.firstOrNull;

                  final original = num.tryParse(size?.price?.toString() ?? '');
                  final discounted = num.tryParse(
                    size?.discountPrice.toString() ?? '',
                  );

                  final hasDiscount =
                      original != null &&
                      discounted != null &&
                      discounted > 0 &&
                      discounted < original;

                  final current = hasDiscount ? discounted : original;
                  final currentText = current == null ? '--' : _fmt(current);
                  final percent = hasDiscount
                      ? (((original - discounted) / original) * 100).round()
                      : 0;

                  return AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.3),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: Column(
                      key: ValueKey('$currentText-$hasDiscount'),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (hasDiscount)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "${_fmt(original)} ${LocaleKeys.general_egp.tr()}",
                                style: AppTextStyles.text12Regular.copyWith(
                                  decoration: TextDecoration.lineThrough,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                              6.horizontalSpace,
                              Container(
                                padding: paddingSymmetric(6, 2),
                                decoration: BoxDecoration(
                                  color: AppColors.error700,
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                                child: Text(
                                  "-$percent%",
                                  style: AppTextStyles.text10Bold.copyWith(
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        Text(
                          "$currentText ${LocaleKeys.general_egp.tr()}",
                          style: AppTextStyles.text16Bold.copyWith(
                            color: hasDiscount ? AppColors.white : null,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              16.horizontalSpace,
              AddToCartButton(product: product),
            ],
          ),
        ),
      ),
    );
  }
}
