import 'package:dartz/dartz.dart';
import 'package:konoz/core/error/app_failure.dart';
import 'package:konoz/core/networking/api_service.dart';
import 'package:konoz/core/networking/endpoints.dart';
import 'package:konoz/features/home/data/repo/home_repo_implementation.dart';
import 'package:konoz/features/perfume_match/data/model/perfume_match_result.dart';
import 'package:konoz/features/perfume_match/data/model/perfume_question_model.dart';
import 'package:konoz/features/perfume_match/data/repo/perfume_match_repo.dart';
 

class PerfumeMatchRepoImplementation implements PerfumeMatchRepo {
  PerfumeMatchRepoImplementation(this._api);

  final ApiService _api;

  @override
  Future<Either<AppFailure, List<PerfumeQuestion>>> getQuestions() async {
    try {
      final res = await _api.getData(endPoint: EndPoint.perfumeMatch);
      return Right(_rows(res.data).map(PerfumeQuestion.fromApi).toList());
    } catch (e) {
      return Left(toFailure(e));
    }
  }

  @override
  Future<Either<AppFailure, List<PerfumeMatchResult>>> match(
    Map<String, dynamic> body,
  ) async {
    try {
      final res = await _api.postData(
        endPoint: EndPoint.perfumeMatch,
        data: body,
      );
      return Right(_rows(res.data).map(PerfumeMatchResult.fromApi).toList());
    } catch (e) {
      return Left(toFailure(e));
    }
  }

  List<Map<String, dynamic>> _rows(dynamic body) {
    final data = body is Map ? body['data'] : null;
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }
}
