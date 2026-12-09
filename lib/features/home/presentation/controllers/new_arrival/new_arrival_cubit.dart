import 'package:equatable/equatable.dart';
import 'package:konoz/core/cubits/safe_cubit.dart';
import 'package:konoz/core/error/app_failure.dart';
import 'package:konoz/core/pagination/paged_list.dart';
import 'package:konoz/core/shared_model.dart/product_item_model.dart';
import 'package:konoz/features/home/data/repo/home_repo.dart';

part 'new_arrival_state.dart';

class NewArrivalCubit extends SafeCubit<NewArrivalState> {
  final HomeRepo _homeRepo;

  NewArrivalCubit(this._homeRepo) : super(const NewArrivalState());

  int _requestId = 0;

  Future<void> getNewArrivals() async {
    final id = ++_requestId;

    if (state.list.isEmpty) {
      emit(state.copyWith(status: NewArrivalStatus.loading));
    }

    final result = await _homeRepo.getNewArrivals();
    if (id != _requestId || isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: NewArrivalStatus.failure,
          failure: failure,
          list: PagedList(items: state.list.items, meta: state.list.meta),
        ),
      ),
      (page) => emit(
        state.copyWith(
          status: NewArrivalStatus.success,
          list: const PagedList<ProductItemModel>().first(page),
        ),
      ),
    );
  }

  Future<void> loadMore({bool retry = false}) async {
    final list = state.list;
    if (!state.isSuccess || list.isLoadingMore || !list.hasMore) return;
    if (list.loadMoreFailure != null && !retry) return;

    final id = _requestId;
    emit(state.copyWith(list: list.loadingMore()));

    final result = await _homeRepo.getNewArrivals(page: list.nextPage);
    if (id != _requestId || isClosed) return;

    result.fold(
      (failure) =>
          emit(state.copyWith(list: state.list.loadMoreFailed(failure))),
      (page) => emit(state.copyWith(list: state.list.appended(page))),
    );
  }
}
