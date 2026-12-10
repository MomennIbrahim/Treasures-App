import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_button.dart';
import 'package:konoz/core/widgets/app_loading.dart';
import 'package:konoz/core/widgets/custom_back_icon.dart';
import 'package:konoz/features/collections/presentation/controllers/collections/collections_cubit.dart';
import 'package:konoz/features/stamp_rewards/presentation/controllers/stamp_rewards_cubit.dart';
import 'package:konoz/features/stamp_rewards/presentation/ui/widgets/stamp_locked_reward_card.dart';
import 'package:konoz/features/stamp_rewards/presentation/ui/widgets/stamp_progress_card.dart';
import 'package:konoz/features/stamp_rewards/presentation/ui/widgets/stamp_reward_collection_tabs.dart';
import 'package:konoz/features/stamp_rewards/presentation/ui/widgets/stamp_reward_product_tile.dart';
import 'package:konoz/generated/locale_keys.g.dart';

class StampRewardsScreen extends StatefulWidget {
  const StampRewardsScreen({super.key});

  @override
  State<StampRewardsScreen> createState() => _StampRewardsScreenState();
}

class _StampRewardsScreenState extends State<StampRewardsScreen> {
  bool _choosingReward = false;

  @override
  void initState() {
    super.initState();
    final collectionsCubit = context.read<CollectionsCubit>();
    if (!collectionsCubit.state.isSuccess &&
        !collectionsCubit.state.isLoading) {
      collectionsCubit.getCollections();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.stamp_rewards_title.tr()),
        backgroundColor: Colors.transparent,
        leading: Padding(
          padding: paddingHorizontal(8),
          child: CustomBackIcon(),
        ),
      ),
      body: BlocBuilder<StampRewardsCubit, StampRewardsState>(
        builder: (context, state) {
          if (state.card == null && state.isLoading) {
            return const AppLoading();
          }
          if (state.card == null) {
            return _RetryView(
              message: state.failure?.getAllError() ?? '',
              onRetry: context.read<StampRewardsCubit>().loadCard,
            );
          }

          final card = state.card!;
          return RefreshIndicator(
            onRefresh: context.read<StampRewardsCubit>().loadCard,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: paddingAll(16),
                  sliver: SliverToBoxAdapter(
                    child: StampProgressCard(card: card),
                  ),
                ),
                if (!card.canClaim)
                  SliverPadding(
                    padding: paddingOnly(left: 16, right: 16, bottom: 16),
                    sliver: SliverToBoxAdapter(
                      child: StampLockedRewardCard(card: card),
                    ),
                  ),
                if (!_choosingReward)
                  SliverPadding(
                    padding: paddingHorizontal(16),
                    sliver: SliverToBoxAdapter(
                      child: AppButton(
                        label: LocaleKeys.stamp_rewards_choose_reward.tr(),
                        onPressed: card.canClaim
                            ? () {
                                setState(() => _choosingReward = true);
                                context
                                    .read<StampRewardsCubit>()
                                    .loadRewardProducts();
                              }
                            : null,
                      ),
                    ),
                  ),
                if (card.canClaim && _choosingReward) ...[
                  SliverPadding(
                    padding: paddingOnly(
                      left: 16,
                      right: 16,
                      top: 20,
                      bottom: 12,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        LocaleKeys.stamp_rewards_eligible_products.tr(
                          args: [card.rewardSize],
                        ),
                        style: AppTextStyles.text16Bold,
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(child: StampRewardCollectionTabs()),
                  SliverToBoxAdapter(child: 12.verticalSpace),
                  if (state.loadingProducts && state.products.isEmpty)
                    SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: paddingAll(24),
                          child: AppLoading(),
                        ),
                      ),
                    )
                  else if (state.productsFailure != null &&
                      state.products.isEmpty)
                    SliverToBoxAdapter(
                      child: _RetryView(
                        message: state.productsFailure!.getAllError(),
                        onRetry: () => context
                            .read<StampRewardsCubit>()
                            .loadRewardProducts(),
                      ),
                    )
                  else if (state.products.isEmpty && !state.productsHasMore)
                    SliverPadding(
                      padding: paddingHorizontal(16),
                      sliver: SliverToBoxAdapter(
                        child: Text(
                          LocaleKeys.stamp_rewards_no_products.tr(),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: paddingHorizontal(16),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            if (index == state.products.length) {
                              return _LoadMore(
                                loading: state.loadingProducts,
                                failure: state.productsFailure,
                                onTap: context
                                    .read<StampRewardsCubit>()
                                    .loadMoreProducts,
                              );
                            }
                            return StampRewardProductTile(
                              product: state.products[index],
                              rewardSize: card.rewardSize,
                            );
                          },
                          childCount:
                              state.products.length +
                              (state.productsHasMore ? 1 : 0),
                        ),
                      ),
                    ),
                ],
                SliverToBoxAdapter(child: SafeArea(child: SizedBox.shrink())),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RetryView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _RetryView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: paddingAll(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (message.isNotEmpty) Text(message, textAlign: TextAlign.center),
          12.verticalSpace,
          AppButton(
            label: LocaleKeys.stamp_rewards_retry.tr(),
            onPressed: onRetry,
          ),
        ],
      ),
    ),
  );
}

class _LoadMore extends StatelessWidget {
  final bool loading;
  final Object? failure;
  final VoidCallback onTap;

  const _LoadMore({
    required this.loading,
    required this.failure,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Center(
        child: Padding(padding: paddingAll(16), child: AppLoading()),
      );
    }
    return TextButton(
      onPressed: onTap,
      child: Text(
        failure == null
            ? LocaleKeys.stamp_rewards_load_more.tr()
            : LocaleKeys.stamp_rewards_retry.tr(),
      ),
    );
  }
}
