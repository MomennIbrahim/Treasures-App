import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:konoz/core/shared_model.dart/product_item_model.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_button.dart';
import 'package:konoz/core/widgets/quick_add_to_cart_button.dart';
import 'package:konoz/generated/locale_keys.g.dart';

class PerfumeResultActions extends StatelessWidget {
  final ProductItemModel product;

  const PerfumeResultActions({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final size = product.firstAvailableSize;
    return Row(
      children: [
        Expanded(
          child: AppButton(
            height: 35,
            onPressed: () =>
                context.push('/products/${product.id}', extra: product.id),
            label: LocaleKeys.perfume_match_view_product.tr(),
            variant: AppButtonVariant.outlined,
            labelStyle: AppTextStyles.text12Bold,
            icon: HugeIcon(icon: HugeIcons.strokeRoundedView, size: 16.sp),
          ),
        ),
        12.horizontalSpace,
        if (size != null)
          Expanded(
            child: Center(
              child: QuickAddToCartButton(
                product: product,
                selectedSize: size,
                size: 38.r,
              ),
            ),
          )
        else
          Expanded(
            child: AppButton(
              height: 35,
              onPressed: null,
              label: LocaleKeys.perfume_match_out_of_stock.tr(),
              labelStyle: AppTextStyles.text12Bold,
            ),
          ),
      ],
    );
  }
}
