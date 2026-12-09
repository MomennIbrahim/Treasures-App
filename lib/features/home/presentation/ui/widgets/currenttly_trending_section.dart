import 'dart:developer';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/pagination/load_more_footer.dart';
import 'package:konoz/core/shared_model.dart/product_item_model.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_shimmer.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_toast.dart';
import 'package:konoz/features/home/presentation/controllers/currently_trending/currently_trending_cubit.dart';
import 'package:konoz/features/home/presentation/ui/widgets/all_home_products_sheet.dart';
import 'package:konoz/features/home/presentation/ui/widgets/currently_trending_item.dart';
import 'package:konoz/features/home/presentation/ui/widgets/currently_trending_listview_horizontal.dart';
import 'package:konoz/generated/locale_keys.g.dart';
import 'package:skeletonizer/skeletonizer.dart';

class CurrenttlyTrendingSection extends StatefulWidget {
  const CurrenttlyTrendingSection({super.key});

  @override
  State<CurrenttlyTrendingSection> createState() =>
      _CurrenttlyTrendingSectionState();
}

class _CurrenttlyTrendingSectionState extends State<CurrenttlyTrendingSection> {
  @override
  void initState() {
    super.initState();
    context.read<CurrentlyTrendingCubit>().getCurrentlyTrending();
  }

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: BlocConsumer<CurrentlyTrendingCubit, CurrentlyTrendingState>(
        listener: (context, state) {
          if (state.isFailure && state.failure != null) {
            AppToast.show(
              context,
              message:
                  state.failure?.getAllError() ??
                  LocaleKeys.errors_errors_unexpected.tr(),
              type: AppToastType.error,
            );
            log(state.failure?.getAllError() ?? "");
          }
        },
        builder: (context, state) {
          final bool isLoading = state.isLoading || state.isInitial;

          final products = state.products;
          final displayCurrentlyTrending = isLoading
              ? List.generate(4, (_) => ProductItemModel.empty())
              : products;

          if (products.isEmpty && !isLoading) {
            return const SizedBox.shrink();
          }

          final list = state.list;
          final cubit = context.read<CurrentlyTrendingCubit>();

          return Skeletonizer(
            enabled: isLoading,
            effect: AppShimmer.effect(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: paddingOnly(left: 16, right: 16, top: 16, bottom: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        LocaleKeys.home_currently_trending.tr(),
                        style: AppTextStyles.text14Bold,
                      ),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () =>
                            showAllHomeProductsSheet<
                              CurrentlyTrendingCubit,
                              CurrentlyTrendingState
                            >(
                              context: context,
                              cubit: cubit,
                              title: LocaleKeys.home_currently_trending.tr(),
                              productsOf: (state) => state.products,
                              listOf: (state) => state.list,
                              isLoadingOf: (state) =>
                                  state.isLoading || state.isInitial,
                              onLoadMore: cubit.loadMore,
                              onLoadMoreRetry: cubit.loadMore,
                              gridChildAspectRatio: 0.60,
                              itemBuilder:
                                  (context, product, isLoading, constraints) =>
                                      CurrentlyTrendingItem(
                                        product: product,
                                        isLoading: isLoading,
                                        constraints: constraints,
                                        imageHeight: 160.h,
                                      ),
                            ),
                        child: Padding(
                          padding: paddingAll(8),
                          child: Text(
                            LocaleKeys.home_view_all.tr(),
                            style: AppTextStyles.text12Bold.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                10.verticalSpace,
                CurrentlyTrendingListviewHorizontal(
                  products: displayCurrentlyTrending,
                  isLoading: isLoading,
                  onLoadMore: cubit.loadMore,
                  footer: (list.isLoadingMore || list.loadMoreFailure != null)
                      ? LoadMoreFooter(
                          axis: Axis.horizontal,
                          isLoading: list.isLoadingMore,
                          onRetry: () => cubit.loadMore(retry: true),
                        )
                      : null,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
