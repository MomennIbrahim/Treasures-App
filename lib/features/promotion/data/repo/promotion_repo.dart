import 'package:dartz/dartz.dart';
import 'package:konoz/core/error/app_failure.dart';
import 'package:konoz/features/promotion/data/model/promotion_model.dart';
 
abstract class PromotionRepo {
  Future<Either<AppFailure, PromotionModel>> getPromotion({
    required int promotionId,
  });
}
