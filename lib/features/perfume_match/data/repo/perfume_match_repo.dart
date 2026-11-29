import 'package:dartz/dartz.dart';
import 'package:konoz/core/error/app_failure.dart';
import 'package:konoz/features/perfume_match/data/model/perfume_match_result.dart';
import 'package:konoz/features/perfume_match/data/model/perfume_question_model.dart';

abstract class PerfumeMatchRepo {
  /// GET /perfume-match
  Future<Either<AppFailure, List<PerfumeQuestion>>> getQuestions();

  /// POST /perfume-match. An empty list means "nothing in stock matches".
  Future<Either<AppFailure, List<PerfumeMatchResult>>> match(
    Map<String, dynamic> body,
  );
}
