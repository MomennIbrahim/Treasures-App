part of 'perfume_match_cubit.dart';

enum PerfumeMatchPhase {
  loadingQuestions,
  questionsFailed,
  intro,
  asking,
  submitting,
  submitFailed,
  result,
}

class PerfumeMatchState extends Equatable {
  const PerfumeMatchState({
    this.phase = PerfumeMatchPhase.loadingQuestions,
    this.questions = const [],
    this.step = 0,
    this.answers = const {},
    this.results = const [],
    this.errorMessage,
  });

  final PerfumeMatchPhase phase;
  final List<PerfumeQuestion> questions;
  final int step;

  /// question id -> selected option ids.
  final Map<String, List<String>> answers;
  final List<PerfumeMatchResult> results;
  final String? errorMessage;

  PerfumeQuestion? get currentQuestion =>
      step >= 0 && step < questions.length ? questions[step] : null;

  bool get isLastStep => step >= questions.length - 1;

  List<String> selectedFor(String questionId) =>
      answers[questionId] ?? const <String>[];

  bool get canProceed {
    final q = currentQuestion;
    if (q == null) return false;
    return q.isOptional || selectedFor(q.id).isNotEmpty;
  }

  /// `errorMessage` is reset on purpose when it is not passed.
  PerfumeMatchState copyWith({
    PerfumeMatchPhase? phase,
    List<PerfumeQuestion>? questions,
    int? step,
    Map<String, List<String>>? answers,
    List<PerfumeMatchResult>? results,
    String? errorMessage,
  }) {
    return PerfumeMatchState(
      phase: phase ?? this.phase,
      questions: questions ?? this.questions,
      step: step ?? this.step,
      answers: answers ?? this.answers,
      results: results ?? this.results,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    phase,
    questions,
    step,
    answers,
    results,
    errorMessage,
  ];
}
