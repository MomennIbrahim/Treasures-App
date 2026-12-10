part of 'stamp_rewards_cubit.dart';

enum StampCardStatus { initial, loading, success, failure }

class StampRewardsState extends Equatable {
  final StampCardStatus status;
  final AppFailure? failure;
  final StampCardModel? card;
  final List<ProductItemModel> products;
  final bool loadingProducts;
  final AppFailure? productsFailure;
  final int productsPage;
  final bool productsHasMore;
  final String selectedCollectionId;

  const StampRewardsState({
    this.status = StampCardStatus.initial,
    this.failure,
    this.card,
    this.products = const [],
    this.loadingProducts = false,
    this.productsFailure,
    this.productsPage = 0,
    this.productsHasMore = false,
    this.selectedCollectionId = '',
  });

  bool get isLoading => status == StampCardStatus.loading;

  StampRewardsState copyWith({
    StampCardStatus? status,
    AppFailure? failure,
    StampCardModel? card,
    List<ProductItemModel>? products,
    bool? loadingProducts,
    AppFailure? productsFailure,
    int? productsPage,
    bool? productsHasMore,
    String? selectedCollectionId,
  }) => StampRewardsState(
    status: status ?? this.status,
    failure: failure,
    card: card ?? this.card,
    products: products ?? this.products,
    loadingProducts: loadingProducts ?? this.loadingProducts,
    productsFailure: productsFailure,
    productsPage: productsPage ?? this.productsPage,
    productsHasMore: productsHasMore ?? this.productsHasMore,
    selectedCollectionId: selectedCollectionId ?? this.selectedCollectionId,
  );

  @override
  List<Object?> get props => [
    status,
    failure,
    card,
    products,
    loadingProducts,
    productsFailure,
    productsPage,
    productsHasMore,
    selectedCollectionId,
  ];
}
