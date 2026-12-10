import 'package:dartz/dartz.dart';
import 'package:konoz/core/error/app_failure.dart';
import 'package:konoz/features/stamp_rewards/data/model/stamp_card_model.dart';

abstract class StampRewardsRepo {
  Future<Either<AppFailure, StampCardModel>> getStampCard();
}
