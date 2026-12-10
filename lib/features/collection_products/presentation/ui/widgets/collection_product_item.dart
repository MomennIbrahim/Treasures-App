import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/router/routes.dart';
import 'package:konoz/core/shared_model.dart/product_item_model.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_image.dart';
import 'package:konoz/features/collection_products/presentation/ui/widgets/collection_product_details.dart';
import 'package:konoz/generated/locale_keys.g.dart';

class CollectionProductItem extends StatefulWidget {
  final ProductItemModel product;
  final bool isLoading;

  const CollectionProductItem({
    super.key,
    required this.product,
    required this.isLoading,
  });

  @override
  State<CollectionProductItem> createState() => _CollectionProductItemState();
}

class _CollectionProductItemState extends State<CollectionProductItem> {
  ProductSizeModel? _selectedSize;

  @override
  void initState() {
    super.initState();
    _selectedSize = _initialSize(widget.product);
  }

  @override
  void didUpdateWidget(covariant CollectionProductItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product.id != widget.product.id) {
      _selectedSize = _initialSize(widget.product);
    } else {
      _selectedSize =
          _sizeByLabel(widget.product, _selectedSize?.label) ??
          _initialSize(widget.product);
    }
  }

  ProductSizeModel? _initialSize(ProductItemModel product) {
    for (final size in product.sizes) {
      if (size.label.trim().toLowerCase() == '30 ml') return size;
    }
    if (product.sizes.isEmpty) return null;
    return product.sizes.reduce((a, b) => b.priceAfter < a.priceAfter ? b : a);
  }

  ProductSizeModel? _sizeByLabel(ProductItemModel product, String? label) {
    if (label == null) return null;
    for (final size in product.sizes) {
      if (size.label == label) return size;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final isLoading = widget.isLoading;
    final size = _selectedSize;
    final hasDiscount = size?.hasDiscount ?? false;
    final colorScheme = Theme.of(context).colorScheme;
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    // المسار الحالي (/collections أو /collection-products)، عشان تفاصيل المنتج
    // تتفتح كـ child للصفحة اللي إحنا فيها، سواء التاب الرئيسي أو كولكشن معيّن.
    final basePath = GoRouterState.of(context).uri.path;

    return GestureDetector(
      onTap: isLoading
          ? null
          : () => context.push(
              '$basePath/${Routes.productDetails}',
              extra: product.id,
            ),
      child: Container(
        padding: paddingAll(12),
        decoration: BoxDecoration(
          borderRadius: AppRadius.br8,
          color: colorScheme.surfaceBright.withValues(alpha: 0.05),
          boxShadow: isDarkTheme
              ? const []
              : [
                  BoxShadow(
                    blurRadius: 1,
                    spreadRadius: 1,
                    color: AppColors.neutral500.withValues(alpha: .06),
                    offset: const Offset(0, 3),
                  ),
                ],
          border: Border.all(color: AppColors.neutral500.withAlpha(40)),
        ),
        child: Stack(
          children: [
            Row(
              children: [
                AppImage.cachedNetwork(
                  product.image ?? "",
                  width: 140,
                  height: 180,
                  fit: BoxFit.contain,
                ),
                Expanded(
                  child: Padding(
                    padding: paddingHorizontal(12),
                    child: CollectionProductDetails(
                      product: product,
                      selectedSize: size,
                      isLoading: isLoading,
                      onSizeSelected: (selectedSize) {
                        setState(() => _selectedSize = selectedSize);
                      },
                    ),
                  ),
                ),
              ],
            ),
            if (hasDiscount)
              PositionedDirectional(
                top: 0,
                start: 0,
                child: Container(
                  padding: paddingSymmetric(8, 2),
                  decoration: BoxDecoration(
                    color: AppColors.error700,
                    borderRadius: AppRadius.br4,
                  ),
                  child: Text(
                    LocaleKeys.general_sale.tr(),
                    style: AppTextStyles.text10Bold.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
