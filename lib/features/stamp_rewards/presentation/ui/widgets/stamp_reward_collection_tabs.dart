import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/features/collection_products/presentation/ui/widgets/category_tab_item.dart';
import 'package:konoz/features/collections/presentation/controllers/collections/collections_cubit.dart';
import 'package:konoz/features/stamp_rewards/presentation/controllers/stamp_rewards_cubit.dart';
import 'package:konoz/generated/locale_keys.g.dart';

class StampRewardCollectionTabs extends StatelessWidget {
  const StampRewardCollectionTabs({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CollectionsCubit, CollectionsState>(
      buildWhen: (previous, current) =>
          previous.collections != current.collections,
      builder: (context, collectionsState) {
        return BlocBuilder<StampRewardsCubit, StampRewardsState>(
          buildWhen: (previous, current) =>
              previous.selectedCollectionId != current.selectedCollectionId,
          builder: (context, rewardsState) {
            final tabs = <({String id, String label})>[
              (id: '', label: LocaleKeys.collections_collections_all.tr()),
              for (final collection in collectionsState.collections)
                (id: collection.id, label: collection.name),
            ];

            return SizedBox(
              height: 35.h,
              child: ListView.separated(
                padding: paddingHorizontal(16),
                scrollDirection: Axis.horizontal,
                itemCount: tabs.length,
                separatorBuilder: (_, _) => 8.horizontalSpace,
                itemBuilder: (context, index) {
                  final tab = tabs[index];
                  return CategoryChip(
                    label: tab.label,
                    isSelected: tab.id == rewardsState.selectedCollectionId,
                    onTap: () => context
                        .read<StampRewardsCubit>()
                        .loadRewardProducts(collectionId: tab.id),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
