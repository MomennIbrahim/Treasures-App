import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/widgets/app_button.dart';
import 'package:konoz/features/perfume_match/data/model/perfume_match_result.dart';
import 'package:konoz/features/perfume_match/presentation/controllers/perfume_match_cubit.dart';
import 'package:konoz/features/perfume_match/presentation/ui/widgets/perfume_result_card.dart';
import 'package:konoz/generated/locale_keys.g.dart';

class PerfumeResultView extends StatelessWidget {
  const PerfumeResultView({super.key, required this.results});

  final List<PerfumeMatchResult> results;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: paddingOnly(left: 24, top: 16, right: 24, bottom: 24),
      children: [
        Text(
          LocaleKeys.perfume_match_result_title.tr(),
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        16.verticalSpace,
        for (var i = 0; i < results.length; i++) ...[
          PerfumeResultCard(result: results[i], isBest: i == 0),
          16.verticalSpace,
        ],
        AppButton(
          onPressed: context.read<PerfumeMatchCubit>().restart,
          label: LocaleKeys.perfume_match_start_over.tr(),
        ),
      ],
    );
  }
}
