part of 'cart_cubit.dart';

extension CartCubitActions on CartCubit {
  /// إضافة منتج واحد.
  Future<Either<AppFailure, Unit>?> addToCart({
    required String productId,
    required String size,
    int quantity = 1,
    bool isStampReward = false,
  }) => _add(
    () => _repo.addToCart(
      productId: productId,
      size: size,
      quantity: quantity,
      isStampReward: isStampReward,
    ),
  );

  /// إضافة باكدج كاملة بـ id بتاعها (السيرفر بيفرد منتجاتها).
  Future<Either<AppFailure, Unit>?> addPackage({
    required String packageId,
    int quantity = 1,
  }) => _add(
    () => _repo.addPackageToCart(packageId: packageId, quantity: quantity),
  );

  Future<Either<AppFailure, Unit>?> _add(
    Future<Either<AppFailure, CartModel>> Function() call,
  ) async {
    if (state.isAdding) return null;
    emit(
      state.copyWith(
        actionStatus: CartActionStatus.loading,
        action: CartAction.add,
      ),
    );

    final result = await call();
    final out = result.fold<Either<AppFailure, Unit>>(
      (failure) {
        emit(
          state.copyWith(
            actionStatus: CartActionStatus.failure,
            action: CartAction.add,
            actionFailure: failure,
          ),
        );
        return Left(failure);
      },
      (cart) {
        _mutation++;
        emit(
          _withCart(
            cart,
            status: CartStatus.success,
            actionStatus: CartActionStatus.success,
            action: CartAction.add,
          ),
        );
        return const Right(unit);
      },
    );
    if (out.isRight()) await _syncCoupon();
    return out;
  }
}
