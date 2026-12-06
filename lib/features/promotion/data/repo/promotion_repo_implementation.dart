import 'package:dartz/dartz.dart';
import 'package:konoz/core/error/app_failure.dart';
import 'package:konoz/core/networking/api_service.dart';
import 'package:konoz/core/networking/endpoints.dart';
import 'package:konoz/features/home/data/repo/home_repo_implementation.dart';
import 'package:konoz/features/promotion/data/model/promotion_model.dart';
import 'package:konoz/features/promotion/data/repo/promotion_repo.dart';
 
class PromotionRepoImplementation implements PromotionRepo {
  final ApiService _apiService;
  PromotionRepoImplementation(this._apiService);

  @override
  Future<Either<AppFailure, PromotionModel>> getPromotion({
    required int promotionId,
  }) async {
    try {
      final data = await _apiService.getData(
        endPoint: EndPoint.promotionDetails(promotionId.toString()),
      );

      return Right(PromotionModel.fromJson(data.data));
    } catch (e) {
      return Left(toFailure(e));
    }
  }
}
