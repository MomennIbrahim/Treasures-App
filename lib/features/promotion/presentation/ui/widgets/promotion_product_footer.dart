import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/quick_add_to_cart_button.dart';
import 'package:konoz/features/product_details/data/model/product_details_model.dart'
    as details;
import 'package:konoz/features/promotion/data/model/promotion_model.dart';
import 'package:konoz/features/promotion/presentation/ui/widgets/promotion_cart_product_adapter.dart';
import 'package:konoz/generated/locale_keys.g.dart';

class PromotionProductFooter extends StatefulWidget {
  final PromotionProductModel product;
  final bool isLoading;
  final bool isArabic;

  const PromotionProductFooter({
    super.key,
    required this.product,
    required this.isLoading,
    required this.isArabic,
  });

  @override
  State<PromotionProductFooter> createState() => _PromotionProductFooterState();
}

class _PromotionProductFooterState extends State<PromotionProductFooter> {
  details.ProductSizeModel? _selectedSize;

  @override
  void initState() {
    super.initState();
    _selectedSize = _initialSize(widget.product);
  }

  @override
  void didUpdateWidget(covariant PromotionProductFooter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product.id != widget.product.id) {
      _selectedSize = _initialSize(widget.product);
    } else {
      _selectedSize =
          _sizeByLabel(widget.product, _selectedSize) ??
          _initialSize(widget.product);
    }
  }

  details.ProductSizeModel? _initialSize(PromotionProductModel product) {
    for (final size in product.sizes) {
      if (_sizeKey(_label(size)) == '30') return size;
    }
    return product.sizes.isEmpty ? null : product.sizes.first;
  }

  details.ProductSizeModel? _sizeByLabel(
    PromotionProductModel product,
    details.ProductSizeModel? size,
  ) {
    if (size == null) return null;
    final label = _sizeKey(_label(size));
    for (final candidate in product.sizes) {
      if (_sizeKey(_label(candidate)) == label) return candidate;
    }
    return null;
  }

  String _label(details.ProductSizeModel size) =>
      '${size.value} ${size.unit}'.trim();

  String _sizeKey(String value) => value.replaceAll(RegExp(r'[^0-9]'), '');

  @override
  Widget build(BuildContext context) {
    final size = _selectedSize;
    final price = size?.price;
    final cartProduct = promotionCartProduct(widget.product, widget.isArabic);
    final cartSize = size == null ? null : promotionCartSize(size);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.product.localizedName(widget.isArabic),
          style: AppTextStyles.text12Bold.copyWith(color: AppColors.white),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        2.verticalSpace,
        Row(
          children: [
            Flexible(
              child: Text(
                '${size?.discountPrice ?? '--'} ${LocaleKeys.general_egp.tr()}',
                style: AppTextStyles.text12Bold.copyWith(
                  color: AppColors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (price != null) ...[
              4.horizontalSpace,
              Flexible(
                child: Text(
                  price,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: AppTextStyles.text10Regular.copyWith(
                    decoration: TextDecoration.lineThrough,
                    decorationColor: AppColors.white,
                    decorationThickness: 1.5,
                    color: AppColors.white.withValues(alpha: .65),
                  ),
                ),
              ),
            ],
          ],
        ),
        // if (widget.product.sizes.length > 1) ...[
        //   4.verticalSpace,
        //   Wrap(
        //     spacing: 4.w,
        //     runSpacing: 4.h,
        //     children: widget.product.sizes.map((option) {
        //       final isSelected = option == size;
        //       return GestureDetector(
        //         onTap: widget.isLoading
        //             ? null
        //             : () => setState(() => _selectedSize = option),
        //         child: Container(
        //           padding: paddingSymmetric(5, 2),
        //           decoration: BoxDecoration(
        //             color: isSelected ? AppColors.primary : Colors.transparent,
        //             borderRadius: AppRadius.br4,
        //             border: Border.all(
        //               color: isSelected
        //                   ? AppColors.primary
        //                   : AppColors.white.withValues(alpha: .6),
        //             ),
        //           ),
        //           child: Text(
        //             _label(option).toUpperCase(),
        //             style: AppTextStyles.text10Bold.copyWith(
        //               color: AppColors.white,
        //             ),
        //           ),
        //         ),
        //       );
        //     }).toList(),
        //   ),
        // ],
        if (cartSize != null) ...[
          8.verticalSpace,
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: QuickAddToCartButton(
              product: cartProduct,
              isLoading: widget.isLoading,
              size: 28.r,
              selectedSize: cartSize,
            ),
          ),
        ],
      ],
    );
  }
}
