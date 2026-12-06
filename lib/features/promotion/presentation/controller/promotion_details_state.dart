part of 'promotion_details_cubit.dart';

enum PromotionDetailsStatus { initial, loading, success, failure }

extension PromotionDetailsStatusX on PromotionDetailsState {
  bool get isInitial => status == PromotionDetailsStatus.initial;
  bool get isLoading => status == PromotionDetailsStatus.loading;
  bool get isSuccess => status == PromotionDetailsStatus.success;
  bool get isFailure => status == PromotionDetailsStatus.failure;
}

@immutable
class PromotionDetailsState extends Equatable {
  final PromotionDetailsStatus status;
  final PromotionModel? promotion;
  final AppFailure? failure;

  const PromotionDetailsState({
    this.status = PromotionDetailsStatus.initial,
    this.promotion,
    this.failure,
  });

  @override
  List<Object?> get props => [status, promotion, failure];
}
