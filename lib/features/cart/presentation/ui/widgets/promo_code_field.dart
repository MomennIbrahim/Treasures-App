import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_button.dart';
import 'package:konoz/core/widgets/app_loading.dart';
import 'package:konoz/core/widgets/app_text_form_field.dart';
import 'package:konoz/core/widgets/app_toast.dart';
import 'package:konoz/features/cart/presentation/controller/cart/cart_cubit.dart';
import 'package:konoz/generated/locale_keys.g.dart';

/// كود الخصم في السلة:
/// - مطوي افتراضيًا ("عندك كود خصم؟")
/// - بعد التطبيق بيظهر الكود مع زرار إزالة
/// الكود المطبّق بييجي من ملخص السيرفر (summary.couponCode)، فبيفضل ظاهر
/// حتى لو خرجت ورجعت للسلة.
class PromoCodeField extends StatefulWidget {
  const PromoCodeField({super.key});

  @override
  State<PromoCodeField> createState() => _PromoCodeFieldState();
}

class _PromoCodeFieldState extends State<PromoCodeField> {
  final _controller = TextEditingController();
  bool _expanded = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final code = _controller.text.trim();
    if (code.isEmpty) {
      setState(() => _error = LocaleKeys.cart_promo_empty.tr());
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });

    final result = await context.read<CartCubit>().applyCoupon(code);
    if (!mounted) return;

    result.fold(
      (f) => setState(() {
        _loading = false;
        _error = f.message.toString();
      }),
      (_) {
        _controller.clear();
        setState(() {
          _loading = false;
          _expanded = false;
        });
      },
    );
  }

  Future<void> _remove() async {
    if (_loading) return;
    setState(() => _loading = true);

    final result = await context.read<CartCubit>().removeCoupon();
    if (!mounted) return;

    setState(() => _loading = false);
    result.fold(
      (f) => AppToast.show(
        context,
        message: f.message.toString(),
        type: AppToastType.error,
      ),
      (_) {},
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      buildWhen: (p, c) =>
          p.summary != c.summary || p.items != c.items || p.status != c.status,
      builder: (context, state) {
        // مفيش لازمة للكود لو السلة فاضية أو لسه بتحمّل
        if (state.isLoading || state.isFailure || state.isEmpty) {
          return const SizedBox.shrink();
        }

        final applied = state.summary?.couponCode;

        return Container(
          margin: paddingVertical(16),
          padding: paddingAll(16),
          decoration: BoxDecoration(
            color: AppColors.neutral500.withAlpha(30),
            borderRadius: AppRadius.br24,
          ),
          child: applied != null ? _buildApplied(applied) : _buildInput(),
        );
      },
    );
  }

  Widget _buildApplied(String code) {
    return Row(
      children: [
        Icon(
          Icons.check_circle_outline,
          color: AppColors.success800,
          size: 18.sp,
        ),
        8.horizontalSpace,
        Expanded(
          child: Text(
            '$code · ${LocaleKeys.cart_promo_applied.tr()}',
            style: AppTextStyles.text12Bold.copyWith(
              color: AppColors.success800,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        8.horizontalSpace,
        _loading
            ? SizedBox(
                width: 18.sp,
                height: 18.sp,
                child: const CircularProgressIndicator(strokeWidth: 2),
              )
            : InkWell(
                onTap: _remove,
                child: Icon(Icons.close, size: 18.sp),
              ),
      ],
    );
  }

  Widget _buildInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  LocaleKeys.cart_promo_have_code.tr(),
                  style: AppTextStyles.text12Bold.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
              Icon(
                _expanded ? Icons.expand_less : Icons.expand_more,
                color: AppColors.primary,
                size: 20.sp,
              ),
            ],
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: !_expanded
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: paddingOnly(top: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: AppTextFormField(
                              controller: _controller,
                              enabled: !_loading,
                              hint: LocaleKeys.cart_promo_hint.tr(),
                              textInputAction: TextInputAction.done,
                              onChanged: (_) {
                                if (_error != null) {
                                  setState(() => _error = null);
                                }
                              },
                              onFieldSubmitted: (_) => _apply(),
                            ),
                          ),
                          8.horizontalSpace,
                          if (_loading)
                            AppLoading(size: 18)
                          else
                            AppButton(
                              width: 70,
                              height: 40,
                              borderRadius: AppRadius.br12,
                              onPressed: _loading ? null : _apply,
                              label: LocaleKeys.cart_promo_apply.tr(),
                            ),
                        ],
                      ),
                      if (_error != null) ...[
                        6.verticalSpace,
                        Text(
                          _error!,
                          style: AppTextStyles.text12Regular.copyWith(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}
