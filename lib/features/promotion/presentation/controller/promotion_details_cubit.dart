import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:konoz/core/cubits/safe_cubit.dart';
import 'package:konoz/core/error/app_failure.dart';
import 'package:konoz/features/promotion/data/model/promotion_model.dart';
import 'package:konoz/features/promotion/data/repo/promotion_repo.dart';

part 'promotion_details_state.dart';

class PromotionDetailsCubit extends SafeCubit<PromotionDetailsState> {
  final PromotionRepo _repo;

  PromotionDetailsCubit(this._repo) : super(const PromotionDetailsState());

  Future<void> getPromotion({required int promotionId}) async {
    emit(const PromotionDetailsState(status: PromotionDetailsStatus.loading));

    final result = await _repo.getPromotion(promotionId: promotionId);

    result.fold(
      (failure) => emit(
        PromotionDetailsState(
          status: PromotionDetailsStatus.failure,
          failure: failure,
        ),
      ),
      (promotion) => emit(
        PromotionDetailsState(
          status: PromotionDetailsStatus.success,
          promotion: promotion,
        ),
      ),
    );
  }
}
