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
import 'package:konoz/features/home/presentation/controllers/new_arrival/new_arrival_cubit.dart';
import 'package:konoz/features/home/presentation/ui/widgets/all_home_products_sheet.dart';
import 'package:konoz/features/home/presentation/ui/widgets/best_selling_item.dart';
import 'package:konoz/features/home/presentation/ui/widgets/best_selling_listview_horizontal.dart';
import 'package:konoz/generated/locale_keys.g.dart';
import 'package:skeletonizer/skeletonizer.dart';

class NewArrivalSection extends StatefulWidget {
  const NewArrivalSection({super.key});

  @override
  State<NewArrivalSection> createState() => _NewArrivalSectionState();
}

class _NewArrivalSectionState extends State<NewArrivalSection> {
  @override
  void initState() {
    super.initState();
    context.read<NewArrivalCubit>().getNewArrivals();
  }

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: BlocConsumer<NewArrivalCubit, NewArrivalState>(
        listener: (context, state) {
          if (state.isFailure && state.failure != null) {
            AppToast.show(
              context,
              message:
                  state.failure?.getAllError() ??
                  LocaleKeys.errors_errors_unexpected.tr(),
              type: AppToastType.error,
            );
          }
        },
        builder: (context, state) {
          final isLoading = state.isLoading || state.isInitial;
          final products = state.products;

          if (products.isEmpty && !isLoading) {
            return const SizedBox.shrink();
          }

          final list = state.list;
          final cubit = context.read<NewArrivalCubit>();
          final title = LocaleKeys.home_new_arrival.tr();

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
                      Text(title, style: AppTextStyles.text16Bold),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () =>
                            showAllHomeProductsSheet<
                              NewArrivalCubit,
                              NewArrivalState
                            >(
                              context: context,
                              cubit: cubit,
                              title: title,
                              productsOf: (state) => state.products,
                              listOf: (state) => state.list,
                              isLoadingOf: (state) =>
                                  state.isLoading || state.isInitial,
                              onLoadMore: cubit.loadMore,
                              onLoadMoreRetry: cubit.loadMore,
                              gridChildAspectRatio: 0.75,
                              itemBuilder:
                                  (context, product, isLoading, constraints) =>
                                      BestSellingItem(
                                        product: product,
                                        isLoading: isLoading,
                                        constraints: constraints,
                                        badgeLabel: title,
                                      ),
                            ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 8.h,
                          ),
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
                BestSellingListviewHorizontal(
                  products: products.isEmpty && isLoading
                      ? List.generate(3, (_) => ProductItemModel.empty())
                      : products,
                  isLoading: isLoading,
                  onLoadMore: cubit.loadMore,
                  badgeLabel: title,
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
