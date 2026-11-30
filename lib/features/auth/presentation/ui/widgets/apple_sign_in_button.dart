import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/di/dependency_injection.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_loading.dart';
import 'package:konoz/core/widgets/app_toast.dart';
import 'package:konoz/features/auth/data/model/user_model.dart';
import 'package:konoz/features/auth/presentation/controllers/apple/apple_sign_in_cubit.dart';
import 'package:konoz/generated/locale_keys.g.dart';
// + imports الـ AppleSignInCubit والـ state

class AppleSignInButton extends StatelessWidget {
  const AppleSignInButton({super.key, required this.onSuccess});

  final void Function(AuthResponseModel auth) onSuccess;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    if (!Platform.isIOS) return const SizedBox.shrink();

    return BlocProvider(
      create: (_) => getIt<AppleSignInCubit>(),
      child: BlocConsumer<AppleSignInCubit, AppleSignInState>(
        listener: (context, state) {
          if (state.status == AppleStatus.success && state.auth != null) {
            onSuccess(state.auth!);
          } else if (state.status == AppleStatus.failure) {
            AppToast.show(
              context,
              message: state.failure?.message ?? '',
              type: AppToastType.error,
            );
          }
        },
        builder: (context, state) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              12.verticalSpace,
              Text(
                LocaleKeys.auth_or_login_with.tr(),
                style: AppTextStyles.text12Regular,
              ),
              12.verticalSpace,
              InkWell(
                borderRadius: AppRadius.br8,
                onTap: state.isLoading
                    ? null
                    : context.read<AppleSignInCubit>().signIn,
                child: Container(
                  padding: paddingAll(6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: colorScheme.onSurface),
                    color: colorScheme.onSurface,
                  ),
                  child: state.isLoading
                      ? AppLoading(size: 16)
                      : Icon(Icons.apple, size: 26.sp, color: AppColors.black),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
