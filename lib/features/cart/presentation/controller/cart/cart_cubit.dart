import 'package:dartz/dartz.dart' show Either, Left, Right, Unit, unit;
import 'package:konoz/core/constance/app_keys.dart';
import 'package:konoz/core/cubits/safe_cubit.dart';
import 'package:konoz/core/error/app_failure.dart';
import 'package:konoz/core/shared_model.dart/product_item_model.dart';
import 'package:konoz/features/cart/data/model/cart_item_model.dart';
import 'package:konoz/features/cart/data/model/cart_model.dart';
import 'package:konoz/features/cart/data/model/cart_summary_model.dart';
import 'package:konoz/features/cart/data/repo/cart_repo.dart';

part 'cart_state.dart';

class CartCubit extends SafeCubit<CartState> {
  final CartRepo _repo;
  CartCubit(this._repo) : super(const CartState());

  /// عداد للعمليات (+/-/حذف). آخر عملية بس هي اللي رد السيرفر بتاعها بيتطبق،
  /// فلو اليوزر ضغط بسرعة مفيش رد قديم يرجّع الكمية لورا.
  int _mutation = 0;

  /// كود الخصم المطبّق. السيرفر (GET /cart) مش بيرجّع الخصم، فبنحتفظ بالكود
  /// هنا ونعيد تطبيقه بعد أي تحديث للسلة (تحميل / إضافة / تعديل / حذف).
  String? _coupon;

  bool get _loggedIn => AppConstance.userToken != null;

  // ───────── badge ─────────
  Future<void> loadCount() async {
    if (!_loggedIn) return;
    final result = await _repo.getCart();
    result.fold((_) {}, (cart) => emit(state.copyWith(count: cart.itemCount)));
  }

  // ───────── تحميل السلة ─────────
  Future<void> getCart() async {
    // مفيش skeleton لو عندنا داتا بالفعل (refresh هادي)
    if (state.items.isEmpty) {
      emit(state.copyWith(status: CartStatus.loading));
    }
    final result = await _repo.getCart();

    var ok = false;
    result.fold(
      (f) => emit(state.copyWith(status: CartStatus.failure, failure: f)),
      (cart) {
        ok = true;
        emit(_withCart(cart, status: CartStatus.success));
      },
    );
    if (ok) await _syncCoupon();
  }

  /// alias لو في أماكن (زي CheckoutCubit) لسه بتنادي loadCart
  Future<void> loadCart() => getCart();

  // ───────── كود الخصم ─────────
  // الـ loading والـ error بتتعامل معاهم الـ UI نفسها من الـ Either المرتجع،
  // والكود المطبّق نفسه بييجي من state.summary.couponCode.

  /// بيطبّق كود الخصم. الـ repo بيرجّع الأصناف + الأرقام بعد الخصم.
  Future<Either<AppFailure, Unit>> applyCoupon(String code) async {
    final trimmed = code.trim();
    final res = await _couponCall(() => _repo.applyCoupon(trimmed));
    if (res.isRight()) _coupon = trimmed;
    return res;
  }

  /// بيشيل كود الخصم من السلة.
  Future<Either<AppFailure, Unit>> removeCoupon() async {
    final res = await _couponCall(_repo.removeCoupon);
    if (res.isRight()) _coupon = null;
    return res;
  }

  Future<Either<AppFailure, Unit>> _couponCall(
    Future<Either<AppFailure, CartModel>> Function() call,
  ) async {
    final result = await call();
    return result.fold<Either<AppFailure, Unit>>(Left.new, (cart) {
      // رد السيرفر هنا أحدث حاجة، فأي رد قديم لسه راجع يتجاهل
      _mutation++;
      emit(_withCart(cart, status: CartStatus.success));
      return const Right(unit);
    });
  }

  /// لو فيه كود محفوظ والـ summary الحالي من غير كوبون (لأن السيرفر مرجّعوش)،
  /// بنعيد تطبيقه ونحدّث الـ summary بس.
  Future<void> _syncCoupon() async {
    final code = _coupon;
    if (code == null) return;
    if (state.items.isEmpty) {
      _coupon = null; // السلة فضيت، مفيش كود
      return;
    }
    if (state.summary?.couponCode == code) return;

    final seq = _mutation;
    final res = await _repo.applyCoupon(code);
    // لو حصلت عملية أحدث أو الكود اتغيّر أثناء الانتظار نتجاهل
    if (isClosed || seq != _mutation || _coupon != code) return;

    res.fold(
      (_) => _coupon = null, // الكود بقى مش صالح (انتهى / الحد الأدنى...)
      (cart) => emit(state.copyWith(summary: cart.summary)),
    );
  }

  // ───────── إضافة ─────────
  // null = الضغطة اتجاهلت لأن فيه إضافة شغالة

  /// إضافة منتج واحد.
  Future<Either<AppFailure, Unit>?> addToCart({
    required String productId,
    required String size,
    int quantity = 1,
  }) => _add(
    () => _repo.addToCart(productId: productId, size: size, quantity: quantity),
  );

  /// إضافة باكدج كاملة بـ id بتاعها (السيرفر بيفرد منتجاتها).
  Future<Either<AppFailure, Unit>?> addPackage({
    required String packageId,
    int quantity = 1,
  }) => _add(
    () => _repo.addPackageToCart(packageId: packageId, quantity: quantity),
  );

  /// المنطق المشترك للإضافة (منتج أو باكدج).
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
      (f) {
        emit(
          state.copyWith(
            actionStatus: CartActionStatus.failure,
            action: CartAction.add,
            actionFailure: f,
          ),
        );
        return Left(f);
      },
      (cart) {
        _mutation++;
        // emit واحد بس عشان الـ toast ميظهرش مرتين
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

  // ───────── تعديل الكمية (optimistic) ─────────
  Future<void> updateQuantity(CartItemModel item, int newQty) async {
    if (newQty < 1) return removeItem(item);
    if (newQty > item.inStock) return; // الزرار المفروض معطّل أصلًا

    final seq = ++_mutation;
    final old = state.items;
    final updated = [
      for (final i in old) i.id == item.id ? i.copyWith(quantity: newQty) : i,
    ];
    emit(
      state.copyWith(
        items: updated,
        count: _count(updated),
        actionStatus: CartActionStatus.loading,
        action: CartAction.update,
      ),
    );

    final result = await _repo.updateQuantity(
      itemId: item.id,
      quantity: newQty,
    );
    await _applyMutationResult(result, seq, old, CartAction.update);
  }

  // ───────── حذف (optimistic) ─────────
  Future<void> removeItem(CartItemModel item) async {
    final seq = ++_mutation;
    final old = state.items;
    final updated = old.where((i) => i.id != item.id).toList();
    emit(
      state.copyWith(
        items: updated,
        count: _count(updated),
        actionStatus: CartActionStatus.loading,
        action: CartAction.remove,
      ),
    );

    final result = await _repo.removeItem(item.id);
    await _applyMutationResult(result, seq, old, CartAction.remove);
  }

  // ───────── مشترك بين التعديل والحذف ─────────
  Future<void> _applyMutationResult(
    Either<AppFailure, CartModel> result,
    int seq,
    List<CartItemModel> old,
    CartAction action,
  ) async {
    final isLatest = seq == _mutation;
    var applied = false;
    result.fold(
      (f) {
        emit(
          state.copyWith(
            // نرجّع القديم بس لو مفيش عملية أحدث بعدها
            items: isLatest ? old : null,
            count: isLatest ? _count(old) : null,
            actionStatus: CartActionStatus.failure,
            action: action,
            actionFailure: f,
          ),
        );
      },
      (cart) {
        if (isLatest) {
          applied = true;
          emit(
            _withCart(
              cart,
              actionStatus: CartActionStatus.success,
              action: action,
            ),
          );
        } else {
          // فيه عملية أحدث لسه شغالة؛ رَدّها هو اللي هيحدّث الأرقام
          emit(
            state.copyWith(
              actionStatus: CartActionStatus.success,
              action: action,
            ),
          );
        }
      },
    );
    if (applied) await _syncCoupon();
  }

  /// بيطبّق رد السيرفر (items + count + summary) في emit واحد
  CartState _withCart(
    CartModel cart, {
    CartStatus? status,
    CartActionStatus? actionStatus,
    CartAction? action,
  }) {
    return state.copyWith(
      status: status,
      items: cart.items,
      count: cart.itemCount,
      summary: cart.summary,
      similarProducts: cart.similarProducts,
      actionStatus: actionStatus,
      action: action,
    );
  }

  /// عند الـ logout
  void clear() {
    _mutation++;
    _coupon = null;
    emit(const CartState());
  }

  /// عدد الأصناف مش مجموع الكميات
  int _count(List<CartItemModel> items) => items.length;
}
