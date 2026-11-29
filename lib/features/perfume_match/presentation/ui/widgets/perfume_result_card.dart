import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:konoz/core/router/routes.dart';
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

    setState(() => _adding = true);
    final res = await context.read<CartCubit>().addToCart(
          productId: product.id,
          size: size.label,
        );
    if (!mounted) return;
    setState(() => _adding = false);
    if (res == null) return; // ignored by the cubit

    final messenger = ScaffoldMessenger.of(context);
    res.fold(
      (failure) => messenger.showSnackBar(
        SnackBar(content: Text(failure.message)),
      ),
      (_) => messenger.showSnackBar(
        SnackBar(content: Text(LocaleKeys.perfume_match_added_to_cart.tr())),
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
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: widget.isBest ? scheme.primary : scheme.outlineVariant,
          width: widget.isBest ? 1.6 : 1,
        ),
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
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: image.isEmpty
                    ? _imagePlaceholder(scheme)
                    : Image.network(
                        image,
                        width: 96.w,
                        height: 96.w,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _imagePlaceholder(scheme),
                      ),
              ),
              SizedBox(width: 12.w),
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
                      SizedBox(height: 2.h),
                      Text(
                        collection,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        Icon(Icons.star_rounded,
                            size: 16.sp, color: Colors.amber),
                        SizedBox(width: 4.w),
                        Text(
                          '${product.rating.toStringAsFixed(1)} (${product.reviews})',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      LocaleKeys.perfume_match_from_price
                          .tr(args: [_price(product.fromPrice)]),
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
            SizedBox(height: 12.h),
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
                      Icon(Icons.auto_awesome,
                          size: 16.sp, color: scheme.primary),
                      SizedBox(width: 6.w),
                      Text(
                        LocaleKeys.perfume_match_why_for_you.tr(),
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    reason,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
          ],
          if (longevity.isNotEmpty || sillage.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 6.h,
              children: [
                if (longevity.isNotEmpty)
                  _InfoChip(
                    label: LocaleKeys.perfume_match_longevity.tr(),
                    value: longevity,
                  ),
                if (sillage.isNotEmpty)
                  _InfoChip(
                    label: LocaleKeys.perfume_match_sillage.tr(),
                    value: sillage,
                  ),
              ],
            ),
          ],
          SizedBox(height: 14.h),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      context.push(Routes.productDetails, extra: product.id),
                  child: Text(LocaleKeys.perfume_match_view_product.tr()),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: FilledButton(
                  onPressed: canAdd && !_adding ? _addToCart : null,
                  child: _adding
                      ? SizedBox(
                          width: 18.w,
                          height: 18.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          canAdd
                              ? LocaleKeys.perfume_match_add_to_cart.tr()
                              : LocaleKeys.perfume_match_out_of_stock.tr(),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder(ColorScheme scheme) {
    return Container(
      width: 96.w,
      height: 96.w,
      color: scheme.surfaceContainerHighest,
      child: Icon(
        Icons.water_drop_outlined,
        color: scheme.onSurfaceVariant,
        size: 32.sp,
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            TextSpan(
              text: value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        style: theme.textTheme.bodySmall,
      ),
    );
  }
}
