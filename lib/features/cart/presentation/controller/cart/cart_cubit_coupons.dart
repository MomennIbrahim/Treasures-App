part of 'cart_cubit.dart';

extension CartCubitCoupons on CartCubit {
  /// بيطبّق كود الخصم. الـ repo بيرجّع الأصناف + الأرقام بعد الخصم.
  Future<Either<AppFailure, Unit>> applyCoupon(String code) async {
    final trimmed = code.trim();
    final result = await _couponCall(() => _repo.applyCoupon(trimmed));
    if (result.isRight()) _coupon = trimmed;
    return result;
  }

  /// بيشيل كود الخصم من السلة.
  Future<Either<AppFailure, Unit>> removeCoupon() async {
    final result = await _couponCall(_repo.removeCoupon);
    if (result.isRight()) _coupon = null;
    return result;
  }

  Future<Either<AppFailure, Unit>> _couponCall(
    Future<Either<AppFailure, CartModel>> Function() call,
  ) async {
    final result = await call();
    return result.fold<Either<AppFailure, Unit>>(Left.new, (cart) {
      _mutation++;
      emit(_withCart(cart, status: CartStatus.success));
      return const Right(unit);
    });
  }
}
