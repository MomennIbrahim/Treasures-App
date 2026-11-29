import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:konoz/core/widgets/app_loading.dart';
import 'package:konoz/features/perfume_match/presentation/controllers/perfume_match_cubit.dart';
import 'package:konoz/features/perfume_match/presentation/ui/widgets/perfume_intro_view.dart';
import 'package:konoz/features/perfume_match/presentation/ui/widgets/perfume_loading_view.dart';
import 'package:konoz/features/perfume_match/presentation/ui/widgets/perfume_message_view.dart';
import 'package:konoz/features/perfume_match/presentation/ui/widgets/perfume_question_view.dart';
import 'package:konoz/features/perfume_match/presentation/ui/widgets/perfume_result_view.dart';
import 'package:konoz/generated/locale_keys.g.dart';

class PerfumeMatchScreen extends StatelessWidget {
  const PerfumeMatchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _PerfumeMatchView();
  }
}

class _PerfumeMatchView extends StatelessWidget {
  const _PerfumeMatchView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PerfumeMatchCubit, PerfumeMatchState>(
      builder: (context, state) {
        final cubit = context.read<PerfumeMatchCubit>();
        final isAsking = state.phase == PerfumeMatchPhase.asking;

        return PopScope(
          // While answering, the system back goes to the previous question.
          canPop: !isAsking,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && isAsking) cubit.back();
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(LocaleKeys.perfume_match_title.tr()),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => context.pop(),
              ),
            ),
            body: SafeArea(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: KeyedSubtree(
                  key: ValueKey(
                    isAsking ? 'question_${state.step}' : state.phase.name,
                  ),
                  child: _body(context, cubit, state),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _body(
    BuildContext context,
    PerfumeMatchCubit cubit,
    PerfumeMatchState state,
  ) {
    switch (state.phase) {
      case PerfumeMatchPhase.loadingQuestions:
        return const AppLoading();

      case PerfumeMatchPhase.questionsFailed:
        return PerfumeMessageView(
          icon: Icons.error_outline,
          title: LocaleKeys.perfume_match_error_title.tr(),
          subtitle: state.errorMessage,
          primaryLabel: LocaleKeys.perfume_match_retry.tr(),
          onPrimary: () => cubit.loadQuestions(force: true),
        );

      case PerfumeMatchPhase.intro:
        return PerfumeIntroView(onStart: cubit.start);

      case PerfumeMatchPhase.asking:
        return PerfumeQuestionView(state: state);

      case PerfumeMatchPhase.submitting:
        return const PerfumeLoadingView();

      case PerfumeMatchPhase.submitFailed:
        return PerfumeMessageView(
          icon: Icons.error_outline,
          title: LocaleKeys.perfume_match_error_title.tr(),
          subtitle: state.errorMessage,
          primaryLabel: LocaleKeys.perfume_match_retry.tr(),
          onPrimary: cubit.submit,
          secondaryLabel: LocaleKeys.perfume_match_start_over.tr(),
          onSecondary: cubit.restart,
        );

      case PerfumeMatchPhase.result:
        if (state.results.isEmpty) {
          return PerfumeMessageView(
            icon: Icons.search_off,
            title: LocaleKeys.perfume_match_empty_title.tr(),
            subtitle: LocaleKeys.perfume_match_empty_subtitle.tr(),
            primaryLabel: LocaleKeys.perfume_match_start_over.tr(),
            onPrimary: cubit.restart,
          );
        }
        return PerfumeResultView(results: state.results);
    }
  }
}
