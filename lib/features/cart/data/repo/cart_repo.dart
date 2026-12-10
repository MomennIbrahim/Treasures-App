import 'package:dartz/dartz.dart';
import 'package:konoz/core/error/app_failure.dart';
import 'package:konoz/features/cart/data/model/cart_model.dart';

/// كل العمليات بترجّع السلة كاملة (items + العدد + الأرقام) من السيرفر،
/// فمفيش getSummary ولا getCartCount لوحدهم.
abstract class CartRepo {
  Future<Either<AppFailure, CartModel>> getCart();

  /// [size] هو الـ label زي ما السيرفر عايزه: "30 ml" | "50 ml" | "100 ml"
  Future<Either<AppFailure, CartModel>> addToCart({
    required String productId,
    required String size,
    int quantity = 1,
    bool isStampReward = false,
  });

  /// بيضيف باكدج كاملة بـ id بتاعها (السيرفر هو اللي بيفرد منتجاتها).
  Future<Either<AppFailure, CartModel>> addPackageToCart({
    required String packageId,
    int quantity = 1,
  });

  Future<Either<AppFailure, CartModel>> updateQuantity({
    required int itemId,
    required int quantity,
  });

  Future<Either<AppFailure, CartModel>> removeItem(int itemId);

  /// بيطبّق كود خصم على السلة ويرجّع السلة بعد الخصم.
  Future<Either<AppFailure, CartModel>> applyCoupon(String code);

  /// بيشيل كود الخصم من السلة ويرجّع السلة.
  Future<Either<AppFailure, CartModel>> removeCoupon();
}
