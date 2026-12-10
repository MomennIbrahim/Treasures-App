import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:konoz/core/constance/app_keys.dart';
import 'package:konoz/core/error/app_failure.dart';
import 'package:konoz/core/shared_model.dart/product_item_model.dart';
import 'package:konoz/features/cart/data/model/cart_item_model.dart';
import 'package:konoz/features/cart/data/model/cart_model.dart';
import 'package:konoz/features/cart/data/model/cart_summary_model.dart';
import 'package:konoz/features/cart/data/repo/cart_repo.dart';
import 'package:konoz/features/cart/presentation/controller/cart/cart_cubit.dart';

void main() {
  late String? originalToken;

  setUp(() {
    originalToken = AppConstance.userToken;
    AppConstance.userToken = 'test-token';
  });

  tearDown(() {
    AppConstance.userToken = originalToken;
  });

  test('loadCount hydrates cart items for product cards', () async {
    final cart = CartModel(
      items: [
        const CartItemModel(
          id: 1,
          type: 'product',
          productId: 'product-1',
          name: 'Test product',
          image: '',
          sizeLabel: '30 ml',
          unitPrice: 100,
          quantity: 1,
          total: 100,
          isAvailable: true,
          inStock: 2,
        ),
      ],
      itemCount: 1,
      summary: CartSummaryModel.fromSubtotal(100),
      similarProducts: const <ProductItemModel>[],
    );
    final cubit = CartCubit(_FakeCartRepo(cart));

    await cubit.loadCount();

    expect(cubit.state.items, hasLength(1));
    expect(cubit.state.items.single.productId, 'product-1');
    expect(cubit.state.status, CartStatus.success);
    await cubit.close();
  });
}

class _FakeCartRepo implements CartRepo {
  final CartModel cart;

  _FakeCartRepo(this.cart);

  @override
  Future<Either<AppFailure, CartModel>> getCart() async => Right(cart);

  @override
  Future<Either<AppFailure, CartModel>> addToCart({
    required String productId,
    required String size,
    int quantity = 1,
    bool isStampReward = false,
  }) => throw UnimplementedError();

  @override
  Future<Either<AppFailure, CartModel>> addPackageToCart({
    required String packageId,
    int quantity = 1,
  }) => throw UnimplementedError();

  @override
  Future<Either<AppFailure, CartModel>> updateQuantity({
    required int itemId,
    required int quantity,
  }) => throw UnimplementedError();

  @override
  Future<Either<AppFailure, CartModel>> removeItem(int itemId) =>
      throw UnimplementedError();

  @override
  Future<Either<AppFailure, CartModel>> applyCoupon(String code) =>
      throw UnimplementedError();

  @override
  Future<Either<AppFailure, CartModel>> removeCoupon() =>
      throw UnimplementedError();
}
