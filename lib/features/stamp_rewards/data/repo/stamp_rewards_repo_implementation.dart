import 'package:dartz/dartz.dart';
import 'package:konoz/core/error/app_failure.dart';
import 'package:konoz/core/networking/api_service.dart';
import 'package:konoz/core/networking/endpoints.dart';
import 'package:konoz/features/home/data/repo/home_repo_implementation.dart'
    show toFailure;
import 'package:konoz/features/stamp_rewards/data/model/stamp_card_model.dart';
import 'package:konoz/features/stamp_rewards/data/repo/stamp_rewards_repo.dart';

class StampRewardsRepoImplementation implements StampRewardsRepo {
  final ApiService _api;
  StampRewardsRepoImplementation(this._api);

  @override
  Future<Either<AppFailure, StampCardModel>> getStampCard() async {
    try {
      final response = await _api.getData(endPoint: EndPoint.stampCard);
      return Right(StampCardModel.fromApi(response.data));
    } catch (error) {
      return Left(toFailure(error));
    }
  }
}
