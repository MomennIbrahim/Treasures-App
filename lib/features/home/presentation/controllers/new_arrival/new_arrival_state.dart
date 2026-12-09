part of 'new_arrival_cubit.dart';

enum NewArrivalStatus { initial, loading, success, failure }

extension NewArrivalStatusX on NewArrivalState {
  bool get isInitial => status == NewArrivalStatus.initial;

  bool get isLoading => status == NewArrivalStatus.loading;

  bool get isSuccess => status == NewArrivalStatus.success;

  bool get isFailure => status == NewArrivalStatus.failure;

  bool get isLoadingMore => list.isLoadingMore;
}

class NewArrivalState extends Equatable {
  final NewArrivalStatus status;
  final PagedList<ProductItemModel> list;
  final AppFailure? failure;

  const NewArrivalState({
    this.status = NewArrivalStatus.initial,
    this.list = const PagedList(),
    this.failure,
  });

  List<ProductItemModel> get products => list.items;

  NewArrivalState copyWith({
    NewArrivalStatus? status,
    PagedList<ProductItemModel>? list,
    AppFailure? failure,
  }) {
    return NewArrivalState(
      status: status ?? this.status,
      list: list ?? this.list,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [status, list, failure];
}
