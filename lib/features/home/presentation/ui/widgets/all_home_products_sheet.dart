import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/pagination/load_more_listener.dart';
import 'package:konoz/core/pagination/paged_list.dart';
import 'package:konoz/core/shared_model.dart/product_item_model.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_loading.dart';
import 'package:konoz/core/widgets/custom_back_icon.dart';

Future<void> showAllHomeProductsSheet<B extends StateStreamableSource<S>, S>({
  required BuildContext context,
  required B cubit,
  required String title,
  required List<ProductItemModel> Function(S state) productsOf,
  required PagedList<ProductItemModel> Function(S state) listOf,
  required bool Function(S state) isLoadingOf,
  required VoidCallback onLoadMore,
  required void Function({bool retry}) onLoadMoreRetry,
  required double gridChildAspectRatio,
  required Widget Function(
    BuildContext context,
    ProductItemModel product,
    bool isLoading,
    BoxConstraints constraints,
  )
  itemBuilder,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.black.withValues(alpha: 0.35),
    useSafeArea: true,
    builder: (sheetContext) => ClipRRect(
      borderRadius: AppRadius.only(
        topLeft: AppRadius.radius24,
        topRight: AppRadius.radius24,
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(sheetContext).brightness == Brightness.dark
                ? AppColors.darkBackground.withValues(alpha: 0.78)
                : AppColors.white.withValues(alpha: 0.82),
            borderRadius: AppRadius.only(
              topLeft: AppRadius.radius24,
              topRight: AppRadius.radius24,
            ),
            border: Border(
              top: BorderSide(
                color: AppColors.white.withValues(alpha: 0.28),
                width: 1,
              ),
            ),
          ),
          child: BlocProvider<B>.value(
            value: cubit,
            child: AllHomeProductsSheet<B, S>(
              title: title,
              productsOf: productsOf,
              listOf: listOf,
              isLoadingOf: isLoadingOf,
              onLoadMore: onLoadMore,
              onLoadMoreRetry: onLoadMoreRetry,
              gridChildAspectRatio: gridChildAspectRatio,
              itemBuilder: itemBuilder,
            ),
          ),
        ),
      ),
    ),
  );
}

class AllHomeProductsSheet<B extends StateStreamableSource<S>, S>
    extends StatelessWidget {
  const AllHomeProductsSheet({
    super.key,
    required this.title,
    required this.productsOf,
    required this.listOf,
    required this.isLoadingOf,
    required this.onLoadMore,
    required this.onLoadMoreRetry,
    required this.gridChildAspectRatio,
    required this.itemBuilder,
  });

  final String title;
  final List<ProductItemModel> Function(S state) productsOf;
  final PagedList<ProductItemModel> Function(S state) listOf;
  final bool Function(S state) isLoadingOf;
  final VoidCallback onLoadMore;
  final void Function({bool retry}) onLoadMoreRetry;
  final double gridChildAspectRatio;
  final Widget Function(
    BuildContext context,
    ProductItemModel product,
    bool isLoading,
    BoxConstraints constraints,
  )
  itemBuilder;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.88,
      child: BlocBuilder<B, S>(
        builder: (context, state) {
          final isLoading = isLoadingOf(state);
          final products = isLoading
              ? List.generate(6, (_) => ProductItemModel.empty())
              : productsOf(state);
          final list = listOf(state);
          final showFooter =
              !isLoading &&
              (list.isLoadingMore || list.loadMoreFailure != null);

          return Column(
            children: [
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(16.w, 4.h, 16.w, 8.h),
                child: Row(
                  children: [
                    Padding(
                      padding: paddingAll(8),
                      child: CustomBackIcon(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    12.horizontalSpace,
                    Expanded(
                      child: Text(title, style: AppTextStyles.text16Bold),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return LoadMoreListener(
                      axis: Axis.vertical,
                      threshold: 300,
                      onLoadMore: onLoadMore,
                      child: SafeArea(
                        top: false,
                        child: GridView.builder(
                          padding: paddingOnly(
                            left: 16,
                            top: 8,
                            right: 16,
                            bottom: 16,
                          ),
                          physics: const BouncingScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 12.h,
                                crossAxisSpacing: 10.w,
                                childAspectRatio: gridChildAspectRatio,
                              ),
                          itemCount: products.length + (showFooter ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index >= products.length) {
                              return list.isLoadingMore
                                  ? const AppLoading()
                                  : TextButton(
                                      onPressed: () =>
                                          onLoadMoreRetry(retry: true),
                                      child: const Icon(Icons.refresh),
                                    );
                            }
                            return itemBuilder(
                              context,
                              products[index],
                              isLoading,
                              constraints,
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
