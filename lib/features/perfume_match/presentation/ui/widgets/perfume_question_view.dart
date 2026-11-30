import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_button.dart';
import 'package:konoz/features/perfume_match/data/model/perfume_question_model.dart';
import 'package:konoz/features/perfume_match/presentation/controllers/perfume_match_cubit.dart';
import 'package:konoz/features/perfume_match/presentation/ui/widgets/perfume_option_tile.dart';
import 'package:konoz/generated/locale_keys.g.dart';

class PerfumeQuestionView extends StatelessWidget {
  const PerfumeQuestionView({super.key, required this.state});

  final PerfumeMatchState state;

  @override
  Widget build(BuildContext context) {
    final question = state.currentQuestion;
    if (question == null) return const SizedBox.shrink();

    final cubit = context.read<PerfumeMatchCubit>();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final selected = state.selectedFor(question.id);
    final options = question.options
        .where((o) => !cubit.isHidden(question, o))
        .toList();

    final hints = <String>[
      if (question.isMultiple)
        LocaleKeys.perfume_match_choose_up_to.tr(
          args: ['${PerfumeQuestion.maxMultiSelection}'],
        ),
      if (question.isOptional) LocaleKeys.perfume_match_optional.tr(),
    ];

    final isLast = state.isLastStep;
    final isSkip = question.isOptional && selected.isEmpty;
    final buttonLabel = isLast
        ? LocaleKeys.perfume_match_see_result.tr()
        : isSkip
        ? LocaleKeys.perfume_match_skip.tr()
        : LocaleKeys.perfume_match_next.tr();

    void onTap(PerfumeOption option) => question.isMultiple
        ? cubit.toggleMulti(question, option)
        : cubit.selectSingle(question, option);

    return Column(
      children: [
        Padding(
          padding: paddingOnly(left: 24, top: 8, right: 24, bottom: 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                LocaleKeys.perfume_match_step_of.tr(
                  args: ['${state.step + 1}', '${state.questions.length}'],
                ),
                style: AppTextStyles.text12Regular,
              ),
              8.verticalSpace,
              LinearProgressIndicator(
                value: (state.step + 1) / state.questions.length,
                minHeight: 6.h,
                borderRadius: AppRadius.br8,
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: paddingOnly(left: 24, top: 24, right: 24, bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(question.prompt, style: AppTextStyles.text18Bold),
                if (hints.isNotEmpty) ...[
                  6.verticalSpace,
                  Text(
                    hints.join(' • '),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
                10.verticalSpace,
                if (question.isMultiple)
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children: [
                      for (final o in options)
                        PerfumeOptionTile(
                          option: o,
                          selected: selected.contains(o.id),
                          onTap: () => onTap(o),
                        ),
                    ],
                  )
                else
                  Column(
                    children: [
                      for (final o in options)
                        Padding(
                          padding: paddingOnly(bottom: 12),
                          child: PerfumeOptionTile(
                            expanded: true,
                            option: o,
                            selected: selected.contains(o.id),
                            onTap: () => onTap(o),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: paddingOnly(left: 24, top: 24, right: 24, bottom: 16),
          child: Row(
            children: [
              if (state.step > 0) ...[
                Expanded(
                  child: InkWell(
                    onTap: cubit.back,
                    child: CircleAvatar(
                      backgroundColor: AppColors.lightWhite,
                      child: Icon(Icons.arrow_back),
                    ),
                  ),
                ),
                12.horizontalSpace,
              ],
              Expanded(
                child: AppButton(
                  onPressed: state.canProceed ? cubit.next : null,
                  label: buttonLabel,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
