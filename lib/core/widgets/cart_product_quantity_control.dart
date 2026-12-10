import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/shared_model.dart/product_item_model.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/features/cart/data/model/cart_item_model.dart';
import 'package:konoz/features/cart/presentation/controller/cart/cart_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

CartItemModel? findCartItemForProductSize(
  ProductItemModel product,
  ProductSizeModel? selectedSize,
  List<CartItemModel> items, {
  bool isStampReward = false,
}) {
  if (selectedSize == null || product.id.trim().isEmpty) return null;
  final productId = product.id.trim();
  final sizeLabel = _normalizeSizeLabel(selectedSize.label);

  for (final item in items) {
    if (item.type != 'package' &&
        item.isStampReward == isStampReward &&
        item.productId?.trim() == productId &&
        _normalizeSizeLabel(item.sizeLabel) == sizeLabel) {
      return item;
    }
  }
  return null;
}

String _normalizeSizeLabel(String value) {
  final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
  return digits.isEmpty
      ? value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '')
      : digits;
}

class CartProductQuantityControl extends StatelessWidget {
  final CartItemModel item;
  final bool isLoading;
  final double buttonSize;

  const CartProductQuantityControl({
    super.key,
    required this.item,
    required this.isLoading,
    required this.buttonSize,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CartCubit>();
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppColors.neutral500.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QuantityButton(
            icon: Icons.add,
            enabled: !isLoading && item.canIncrease,
            isLoading: isLoading,
            size: buttonSize,
            onTap: () => cubit.updateQuantity(item, item.quantity + 1),
          ),
          4.horizontalSpace,
          Text('${item.quantity}', style: AppTextStyles.text12Regular),
          4.horizontalSpace,
          _QuantityButton(
            icon: item.quantity == 1 ? Icons.delete_outline : Icons.remove,
            enabled: !isLoading,
            isLoading: isLoading,
            size: buttonSize,
            onTap: () => cubit.updateQuantity(item, item.quantity - 1),
          ),
        ],
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final bool isLoading;
  final double size;
  final VoidCallback onTap;

  const _QuantityButton({
    required this.icon,
    required this.enabled,
    required this.isLoading,
    required this.size,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: isLoading
                ? AppColors.neutral500.withAlpha(100)
                : AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.white, size: size * .65),
        ),
      ),
    );
  }
}
