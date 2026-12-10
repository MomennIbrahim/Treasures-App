import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/extension/locale_extension.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_shimmer.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/features/product_details/presentation/ui/widgets/product_details_error_view.dart';
import 'package:konoz/features/promotion/data/model/promotion_model.dart';
import 'package:konoz/features/promotion/presentation/controller/promotion_details_cubit.dart';
import 'package:konoz/features/promotion/presentation/ui/widgets/promotion_product_tile.dart';
import 'package:konoz/generated/locale_keys.g.dart';
import 'package:skeletonizer/skeletonizer.dart';

class PromotionDetailsScreen extends StatefulWidget {
  final int promotionId;
  const PromotionDetailsScreen({super.key, required this.promotionId});

  @override
  State<PromotionDetailsScreen> createState() => _PromotionDetailsScreenState();
}

class _PromotionDetailsScreenState extends State<PromotionDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  Widget build(BuildContext context) {
    final isAr = context.isArabic;

    return Scaffold(
      body: BlocBuilder<PromotionDetailsCubit, PromotionDetailsState>(
        builder: (context, state) {
          final isLoading = state.isLoading || state.isInitial;

          // فشل أو 404 (العرض انتهى / استُنفد): واجهة خطأ + رجوع + Retry
          if (!isLoading && state.promotion == null) {
            return ProductDetailsErrorView(onRetry: _load);
          }

          final promotion = state.promotion ?? PromotionModel.empty();

          return Skeletonizer(
            enabled: isLoading,
            effect: AppShimmer.effect(context),
            child: SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: paddingSymmetric(16, 8),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        Text(
                          promotion.localizedName(isAr),
                          style: AppTextStyles.text18Bold,
                        ),
                        8.verticalSpace,
                        Text(
                          _summary(promotion),
                          style: AppTextStyles.text14Bold.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ]),
                    ),
                  ),
                  ..._section(
                    LocaleKeys.promotion_included_products.tr(),
                    promotion.buyProducts,
                    isLoading,
                  ),
                  ..._section(
                    LocaleKeys.promotion_gifts.tr(),
                    promotion.giftProducts,
                    isLoading,
                  ),
                  SliverToBoxAdapter(child: 24.verticalSpace),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _load() {
    context.read<PromotionDetailsCubit>().getPromotion(
      promotionId: widget.promotionId,
    );
  }

  String _summary(PromotionModel p) {
    if (p.isPercentage) {
      return LocaleKeys.promotion_percentage.tr(args: ['${p.percent ?? 0}']);
    }
    if (p.isBundle) {
      return LocaleKeys.promotion_bundle.tr(
        args: ['${p.bundlePrice ?? 0}', LocaleKeys.general_egp.tr()],
      );
    }
    if (p.isBuyXGetY) {
      return LocaleKeys.promotion_buy_x_get_y.tr(
        args: ['${p.buyQuantity ?? 1}', '${p.giftQuantity ?? 1}'],
      );
    }
    return '';
  }

  List<Widget> _section(
    String title,
    List<PromotionProductModel> products,
    bool isLoading,
  ) {
    if (products.isEmpty) return const [];
    return [
      SliverPadding(
        padding: paddingOnly(left: 16, right: 16, top: 4, bottom: 10),
        sliver: SliverToBoxAdapter(
          child: Text(title, style: AppTextStyles.text16Bold),
        ),
      ),
      SliverPadding(
        padding: paddingHorizontal(16),
        sliver: SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12.h,
            crossAxisSpacing: 12.w,
            childAspectRatio: 0.67,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, i) => PromotionProductTile(
              product: products[i],
              isLoading: isLoading,
            ),
            childCount: products.length,
          ),
        ),
      ),
    ];
  }
}
