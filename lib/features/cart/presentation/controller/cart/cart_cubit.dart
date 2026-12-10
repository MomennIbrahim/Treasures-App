import 'package:dartz/dartz.dart' show Either, Left, Right, Unit, unit;
import 'package:konoz/core/constance/app_keys.dart';
import 'package:konoz/core/cubits/safe_cubit.dart';
import 'package:konoz/core/error/app_failure.dart';
import 'package:konoz/core/shared_model.dart/product_item_model.dart';
import 'package:konoz/features/cart/data/model/cart_item_model.dart';
import 'package:konoz/features/cart/data/model/cart_model.dart';
import 'package:konoz/features/cart/data/model/cart_summary_model.dart';
import 'package:konoz/features/cart/data/repo/cart_repo.dart';

part 'cart_cubit_actions.dart';
part 'cart_cubit_coupons.dart';
part 'cart_cubit_mutations.dart';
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
    final mutation = _mutation;
    final result = await _repo.getCart();

    if (isClosed || mutation != _mutation) return;

    var loaded = false;
    result.fold(
      (_) {},
      (cart) {
        loaded = true;
        emit(_withCart(cart, status: CartStatus.success));
      },
    );
    if (loaded) await _syncCoupon();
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
