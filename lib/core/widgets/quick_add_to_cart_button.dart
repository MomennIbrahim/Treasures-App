import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:konoz/core/helper/require_login.dart';
import 'package:konoz/core/shared_model.dart/product_item_model.dart';
import 'package:konoz/core/shared_model/product_item_ext.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/widgets/app_loading.dart';
import 'package:konoz/core/widgets/app_toast.dart';
import 'package:konoz/core/widgets/cart_product_quantity_control.dart';
import 'package:konoz/features/cart/presentation/controller/cart/cart_cubit.dart';
import 'package:konoz/generated/locale_keys.g.dart';

/// زر الإضافة السريعة أو عداد الكمية لو المنتج والمقاس موجودين في السلة.
/// بيضيف المقاس المختار أو المقاس الافتراضي المتاح، وبيدير الـ loading والـ toast.
/// لو اليوزر مش لوجين بيفتح شيت اللوجين الأول وبعدين بيكمل الإضافة.
class QuickAddToCartButton extends StatefulWidget {
  final ProductItemModel product;
  final bool isLoading; // حالة الـ skeleton بتاعة الكارت
  final double? size;
  final ProductSizeModel? selectedSize;
  final bool isStampReward;

  const QuickAddToCartButton({
    super.key,
    required this.product,
    this.isLoading = false,
    this.size,
    this.selectedSize,
    this.isStampReward = false,
  });

  @override
  State<QuickAddToCartButton> createState() => _QuickAddToCartButtonState();
}

class _QuickAddToCartButtonState extends State<QuickAddToCartButton> {
  bool _adding = false;

  Future<void> _addToCart() async {
    final size = widget.selectedSize ?? widget.product.cartSize;
    if (size == null || !size.isSellable || _adding) return;

    // 1. لازم يكون لوجين (لو لأ بيفتح شيت اللوجين)
    if (!await requireLogin(context)) return;
    if (!mounted) return;

    setState(() => _adding = true);

    var result = await context.read<CartCubit>().addToCart(
      productId: widget.product.id,
      size: size.label,
      isStampReward: widget.isStampReward,
    );

    if (!mounted) return;

    // 2. الجلسة كانت منتهية: ApiService جرّب الـ refresh وفشل ومسح التوكن،
    // يعني اليوزر ضيف فعلاً. نفتح شيت اللوجين ونعيد المحاولة مرة واحدة.
    if (result != null && result.isLeft() && !isLoggedIn) {
      setState(() => _adding = false);
      if (!await requireLogin(context)) return;
      if (!mounted) return;

      setState(() => _adding = true);
      result = await context.read<CartCubit>().addToCart(
        productId: widget.product.id,
        size: size.label,
        isStampReward: widget.isStampReward,
      );
      if (!mounted) return;
    }

    setState(() => _adding = false);

    // null = الضغطة اتجاهلت لأن فيه إضافة شغالة
    result?.fold(
      (failure) => AppToast.show(
        context,
        message: failure.getAllError(),
        type: AppToastType.error,
      ),
      (_) => AppToast.show(
        context,
        message: LocaleKeys.perfume_match_added_to_cart.tr(),
        type: AppToastType.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dimension = widget.size ?? 34.r;
    final selectedSize = widget.selectedSize ?? widget.product.cartSize;
    final enabled =
        !widget.isLoading && selectedSize != null && selectedSize.isSellable;

    return BlocBuilder<CartCubit, CartState>(
      buildWhen: (previous, current) =>
          previous.items != current.items || previous.status != current.status,
      builder: (context, state) {
        final cartItem = findCartItemForProductSize(
          widget.product,
          selectedSize,
          state.items,
          isStampReward: widget.isStampReward,
        );
        if (cartItem != null) {
          return CartProductQuantityControl(
            item: cartItem,
            isLoading: widget.isLoading || state.isLoading,
            buttonSize: dimension < 30.r ? 18.r : 22.r,
          );
        }

        if (!enabled) return const SizedBox.shrink();

        return Material(
          color: AppColors.primary,
          shape: const CircleBorder(),
          elevation: 1,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: _adding ? null : _addToCart,
            child: SizedBox(
              width: dimension,
              height: dimension,
              child: Center(
                child: _adding
                    ? SizedBox(
                        width: dimension * .47,
                        height: dimension * .47,
                        child: const AppLoading(
                          color: AppColors.white,
                          size: 16,
                        ),
                      )
                    : HugeIcon(
                        icon: HugeIcons.strokeRoundedShoppingCartAdd02,
                        size: dimension * .5,
                        strokeWidth: 2.2,
                        color: AppColors.white,
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}
