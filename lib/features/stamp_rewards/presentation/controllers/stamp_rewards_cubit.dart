import 'package:equatable/equatable.dart';
import 'package:konoz/core/cubits/safe_cubit.dart';
import 'package:konoz/core/error/app_failure.dart';
import 'package:konoz/core/shared_model.dart/product_item_model.dart';
import 'package:konoz/features/collection_products/data/repo/collection_products_repo.dart';
import 'package:konoz/features/stamp_rewards/data/model/stamp_card_model.dart';
import 'package:konoz/features/stamp_rewards/data/repo/stamp_rewards_repo.dart';

part 'stamp_rewards_state.dart';

class StampRewardsCubit extends SafeCubit<StampRewardsState> {
  final StampRewardsRepo _repo;
  final CollectionProductsRepo _productsRepo;
  int _productsRequestId = 0;

  StampRewardsCubit(this._repo, this._productsRepo)
    : super(const StampRewardsState());

  Future<void> loadCard() async {
    emit(state.copyWith(status: StampCardStatus.loading));
    final result = await _repo.getStampCard();
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(status: StampCardStatus.failure, failure: failure),
      ),
      (card) =>
          emit(state.copyWith(status: StampCardStatus.success, card: card)),
    );
  }

  Future<void> loadRewardProducts({String? collectionId}) async {
    final card = state.card;
    if (card == null || !card.canClaim) return;

    final selectedCollectionId = collectionId ?? state.selectedCollectionId;
    final requestId = ++_productsRequestId;
    emit(
      state.copyWith(
        loadingProducts: true,
        productsFailure: null,
        productsPage: 1,
        products: const [],
        productsHasMore: false,
        selectedCollectionId: selectedCollectionId,
      ),
    );
    final result = await _productsRepo.getCollectionProducts(
      collectionId: selectedCollectionId.isEmpty ? null : selectedCollectionId,
      page: 1,
    );
    if (isClosed || requestId != _productsRequestId) return;
    result.fold(
      (failure) => emit(
        state.copyWith(loadingProducts: false, productsFailure: failure),
      ),
      (page) => emit(
        state.copyWith(
          loadingProducts: false,
          products: _eligible(page.items, card.rewardSize),
          productsPage: page.meta.currentPage,
          productsHasMore: page.meta.hasMore,
        ),
      ),
    );
  }

  Future<void> loadMoreProducts() async {
    final card = state.card;
    if (card == null ||
        state.loadingProducts ||
        !state.productsHasMore ||
        !card.canClaim) {
      return;
    }
    final requestId = _productsRequestId;
    final selectedCollectionId = state.selectedCollectionId;
    emit(state.copyWith(loadingProducts: true, productsFailure: null));
    final result = await _productsRepo.getCollectionProducts(
      collectionId: selectedCollectionId.isEmpty ? null : selectedCollectionId,
      page: state.productsPage + 1,
    );
    if (isClosed || requestId != _productsRequestId) return;
    result.fold(
      (failure) => emit(
        state.copyWith(loadingProducts: false, productsFailure: failure),
      ),
      (page) {
        final additions = _eligible(page.items, card.rewardSize);
        final seen = state.products.map((product) => product.id).toSet();
        emit(
          state.copyWith(
            loadingProducts: false,
            products: [
              ...state.products,
              ...additions.where((product) => seen.add(product.id)),
            ],
            productsPage: page.meta.currentPage,
            productsHasMore: page.meta.hasMore,
          ),
        );
      },
    );
  }

  List<ProductItemModel> _eligible(
    List<ProductItemModel> products,
    String rewardSize,
  ) {
    final key = _sizeKey(rewardSize);
    return products.where((product) {
      return product.sizes.any(
        (size) => _sizeKey(size.label) == key && size.isSellable,
      );
    }).toList();
  }

  String _sizeKey(String value) => value.replaceAll(RegExp(r'[^0-9]'), '');
}
