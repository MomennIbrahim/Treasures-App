 
import 'package:equatable/equatable.dart';
import 'package:konoz/core/cubits/safe_cubit.dart';
import 'package:konoz/features/perfume_match/data/model/perfume_match_result.dart';
import 'package:konoz/features/perfume_match/data/model/perfume_question_model.dart';
import 'package:konoz/features/perfume_match/data/repo/perfume_match_repo.dart';

part 'perfume_match_state.dart';

class PerfumeMatchCubit extends SafeCubit<PerfumeMatchState> {
  PerfumeMatchCubit(this._repo) : super(const PerfumeMatchState());

  final PerfumeMatchRepo _repo;
  int _submitId = 0;

  // ---------------------------------------------------------------- questions

  Future<void> loadQuestions({bool force = false}) async {
    if (!force && state.questions.isNotEmpty) return;

    emit(state.copyWith(phase: PerfumeMatchPhase.loadingQuestions));
    final result = await _repo.getQuestions();
    if (isClosed) return;

    result.fold(
      (failure) {
        emit(state.copyWith(
          phase: PerfumeMatchPhase.questionsFailed,
          errorMessage: failure.message,
        ));
      },
      (questions) {
        if (questions.isEmpty) {
          emit(state.copyWith(phase: PerfumeMatchPhase.questionsFailed));
          return;
        }
        emit(state.copyWith(
          phase: PerfumeMatchPhase.intro,
          questions: questions,
        ));
      },
    );
  }

  void start() {
    emit(state.copyWith(
      phase: PerfumeMatchPhase.asking,
      step: 0,
      answers: const {},
      results: const [],
    ));
  }

  // ------------------------------------------------------------------ answers

  void selectSingle(PerfumeQuestion question, PerfumeOption option) {
    final next = Map<String, List<String>>.from(state.answers)
      ..[question.id] = [option.id];
    emit(state.copyWith(answers: next));
  }

  void toggleMulti(PerfumeQuestion question, PerfumeOption option) {
    final current = List<String>.from(state.selectedFor(question.id));

    if (current.contains(option.id)) {
      current.remove(option.id);
    } else {
      if (current.length >= PerfumeQuestion.maxMultiSelection) return;
      current.add(option.id);
    }

    final next = Map<String, List<String>>.from(state.answers)
      ..[question.id] = current;

    // The API rejects the same note in `notes` and `avoid`.
    final opposite = switch (question.id) {
      PerfumeQuestionKeys.notes => PerfumeQuestionKeys.avoid,
      PerfumeQuestionKeys.avoid => PerfumeQuestionKeys.notes,
      _ => null,
    };
    if (opposite != null && current.contains(option.id)) {
      final other = next[opposite];
      if (other != null) {
        next[opposite] = other.where((id) => id != option.id).toList();
      }
    }

    emit(state.copyWith(answers: next));
  }

  /// Notes already loved are not offered again in the "avoid" question.
  bool isHidden(PerfumeQuestion question, PerfumeOption option) {
    return question.id == PerfumeQuestionKeys.avoid &&
        state.selectedFor(PerfumeQuestionKeys.notes).contains(option.id);
  }

  // --------------------------------------------------------------- navigation

  void next() {
    if (!state.canProceed) return;
    if (state.isLastStep) {
      submit();
      return;
    }
    emit(state.copyWith(step: state.step + 1));
  }

  void back() {
    if (state.step > 0) {
      emit(state.copyWith(step: state.step - 1));
    } else {
      emit(state.copyWith(phase: PerfumeMatchPhase.intro));
    }
  }

  void restart() {
    _submitId++;
    start();
  }

  // ------------------------------------------------------------------- submit

  Future<void> submit() async {
    final id = ++_submitId;
    emit(state.copyWith(phase: PerfumeMatchPhase.submitting));

    final result = await _repo.match(_buildBody());
    if (isClosed || id != _submitId) return;

    result.fold(
      (failure) {
        emit(state.copyWith(
          phase: PerfumeMatchPhase.submitFailed,
          errorMessage: failure.message,
        ));
      },
      (results) {
        emit(state.copyWith(
          phase: PerfumeMatchPhase.result,
          results: results,
        ));
      },
    );
  }

  Map<String, dynamic> _buildBody() {
    final body = <String, dynamic>{};
    for (final q in state.questions) {
      final ids = state.selectedFor(q.id);
      if (q.isMultiple) {
        // Note ids are numeric on the server; "1" is accepted too.
        body[q.id] = ids.map((id) => int.tryParse(id) ?? id).toList();
      } else if (ids.isNotEmpty) {
        body[q.id] = ids.first;
      }
    }
    return body;
  }
}
