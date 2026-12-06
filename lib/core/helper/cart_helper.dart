import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:konoz/core/constance/app_keys.dart';
import 'package:konoz/core/helper/require_login.dart';
import 'package:konoz/core/router/routes.dart';
import 'package:konoz/core/widgets/app_toast.dart';
import 'package:konoz/features/cart/presentation/controller/cart/cart_cubit.dart';
import 'package:konoz/generated/locale_keys.g.dart';

/// [productId] هو الـ id النصي (ULID) و[size] هو الـ label زي ما السيرفر عايزه
/// (`"30 ml"` / `"50 ml"` / `"100 ml"`) — يعني `ProductSizeModel.label`.
Future<void> addProductToCart({
  required BuildContext context,
  required String productId,
  required String size,
  required VoidCallback onLoadingStart,
  required VoidCallback onLoadingEnd,
}) async {
  // TEMP debug: شيله بعد ما تتأكد. لو طبع null يبقى الضيف الحقيقي،
  // ولو طبع توكن وانت مش لوجين يبقى الجلسة قديمة (stale).
  debugPrint('addProductToCart | userToken = ${AppConstance.userToken}');

  // 1. Require login
  if (!await requireLogin(context)) return;
  if (!context.mounted) return;

  // 2. Start loading only after login succeeds
  onLoadingStart();

  try {
    // 3. Add product to cart
    var res = await context.read<CartCubit>().addToCart(
      productId: productId,
      size: size,
    );
    if (!context.mounted || res == null) return;

    // 3.b الجلسة كانت منتهية: ApiService جرّب الـ refresh وفشل ومسح التوكن،
    // يعني اليوزر ضيف فعلاً. نفتح شيت اللوجين ونعيد المحاولة مرة واحدة.
    if (res.isLeft() && AppConstance.userToken == null) {
      onLoadingEnd();
      if (!await requireLogin(context)) return;
      if (!context.mounted) return;

      onLoadingStart();
      res = await context.read<CartCubit>().addToCart(
        productId: productId,
        size: size,
      );
      if (!context.mounted || res == null) return;
    }

    // 4. Handle success and failure
    res.fold(
      (failure) {
        AppToast.show(
          context,
          message: failure.message,
          type: AppToastType.error,
        );
      },
      (_) {
        AppToast.show(
          context,
          message: LocaleKeys.general_product_added_to_cart.tr(),
          type: AppToastType.success,
          onTap: () => context.go(Routes.cart),
        );
      },
    );
  } finally {
    // 5. Always stop loading
    if (context.mounted) {
      onLoadingEnd();
    }
  }
}
