import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/helper/require_login.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_button.dart';
import 'package:konoz/core/widgets/app_image.dart';
import 'package:konoz/core/widgets/app_loading.dart';
import 'package:konoz/core/widgets/app_text_rich.dart';
import 'package:konoz/core/widgets/app_toast.dart';
import 'package:konoz/features/cart/presentation/controller/cart/cart_cubit.dart';
import 'package:konoz/features/perfume_match/data/model/perfume_match_result.dart';
import 'package:konoz/generated/locale_keys.g.dart';

String _text(Object? value) => value?.toString().trim() ?? '';

String _price(Object? value) {
  if (value is num) {
    return value % 1 == 0 ? value.toInt().toString() : value.toStringAsFixed(2);
  }
  return _text(value);
}

class PerfumeResultCard extends StatefulWidget {
  const PerfumeResultCard({
    super.key,
    required this.result,
    required this.isBest,
  });

  final PerfumeMatchResult result;
  final bool isBest;

  @override
  State<PerfumeResultCard> createState() => _PerfumeResultCardState();
}

class _PerfumeResultCardState extends State<PerfumeResultCard> {
  bool _adding = false;

  Future<void> _addToCart() async {
    final product = widget.result.product;
    final size = product.firstAvailableSize;
    if (size == null || _adding) return;

    // 1. لازم يكون لوجين (لو لأ بيفتح شيت اللوجين)
    if (!await requireLogin(context)) return;
    if (!mounted) return;

    setState(() => _adding = true);
    var res = await context.read<CartCubit>().addToCart(
      productId: product.id,
      size: size.label,
    );
    if (!mounted) return;

    // 2. الجلسة كانت منتهية: ApiService جرّب الـ refresh وفشل ومسح التوكن،
    // يعني اليوزر ضيف فعلاً. نفتح شيت اللوجين ونعيد المحاولة مرة واحدة.
    if (res != null && res.isLeft() && !isLoggedIn) {
      setState(() => _adding = false);
      if (!await requireLogin(context)) return;
      if (!mounted) return;

      setState(() => _adding = true);
      res = await context.read<CartCubit>().addToCart(
        productId: product.id,
        size: size.label,
      );
      if (!mounted) return;
    }

    setState(() => _adding = false);
    if (res == null) return; // ignored by the cubit

    res.fold(
      (failure) => AppToast.show(
        context,
        message: failure.message,
        type: AppToastType.error,
      ),
      (_) => AppToast.show(
        context,
        message: LocaleKeys.perfume_match_added_to_cart.tr(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final product = widget.result.product;
    final reason = widget.result.reason;

    final image = _text(product.image);
    final collection = _text(product.collection);
    final longevity = _text(product.longevity);
    final sillage = _text(product.sillage);
    final canAdd = product.firstAvailableSize != null;

    return Container(
      padding: paddingAll(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: AppRadius.br8,
        border: widget.isBest
            ? Border.all(color: scheme.primary.withAlpha(120), width: 1)
            : null,
        boxShadow: [
          BoxShadow(
            blurRadius: 7,
            spreadRadius: 5,
            color: AppColors.neutral500.withAlpha(20),
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: widget.isBest
                  ? scheme.primary
                  : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              widget.isBest
                  ? LocaleKeys.perfume_match_best_match.tr()
                  : LocaleKeys.perfume_match_also_for_you.tr(),
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: widget.isBest ? scheme.onPrimary : scheme.onSurface,
              ),
            ),
          ),
          12.verticalSpace,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppImage.cachedNetwork(
                image,
                width: 96,
                height: 96,
                borderRadius: AppRadius.br4,
              ),
              12.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (collection.isNotEmpty) ...[
                      2.verticalSpace,
                      Text(
                        collection,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    6.verticalSpace,
                    Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: 16.sp,
                          color: Colors.amber,
                        ),
                        4.horizontalSpace,
                        Text(
                          '${product.rating.toStringAsFixed(1)} (${product.reviews})',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    6.verticalSpace,
                    Text(
                      LocaleKeys.perfume_match_from_price.tr(
                        args: [_price(product.fromPrice)],
                      ),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (reason.isNotEmpty) ...[
            12.verticalSpace,
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.auto_awesome,
                        size: 16.sp,
                        color: scheme.primary,
                      ),
                      6.horizontalSpace,
                      Text(
                        LocaleKeys.perfume_match_why_for_you.tr(),
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ),
                  6.verticalSpace,
                  Text(
                    reason,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
          ],
          if (longevity.isNotEmpty || sillage.isNotEmpty) ...[
            12.verticalSpace,
            Wrap(
              spacing: 8.w,
              runSpacing: 6.h,
              children: [
                if (longevity.isNotEmpty)
                  AppRichText(
                    label: "${LocaleKeys.perfume_match_longevity.tr()}: ",
                    value: longevity,
                  ),
                if (sillage.isNotEmpty)
                  AppRichText(
                    label: "${LocaleKeys.perfume_match_sillage.tr()}: ",
                    value: sillage,
                  ),
              ],
            ),
          ],
          14.verticalSpace,
          Row(
            children: [
              Expanded(
                child: AppButton(
                  height: 35,
                  onPressed: () => context.push(
                    '/products/${product.id}',
                    extra: product.id,
                  ),
                  label: LocaleKeys.perfume_match_view_product.tr(),
                  variant: AppButtonVariant.outlined,
                  labelStyle: AppTextStyles.text12Bold,
                  icon: HugeIcon(
                    icon: HugeIcons.strokeRoundedView,
                    size: 16.sp,
                  ),
                ),
              ),
              12.horizontalSpace,
              Expanded(
                child: _adding
                    ? AppLoading()
                    : AppButton(
                        height: 35,
                        labelStyle: AppTextStyles.text12Bold,
                        onPressed: canAdd && !_adding ? _addToCart : null,
                        icon: HugeIcon(
                          icon: HugeIcons.strokeRoundedShoppingBagAdd,
                          size: 16.sp,
                        ),

                        label: canAdd
                            ? LocaleKeys.perfume_match_add_to_cart.tr()
                            : LocaleKeys.perfume_match_out_of_stock.tr(),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
