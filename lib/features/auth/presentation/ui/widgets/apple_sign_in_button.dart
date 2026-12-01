import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/constance/images_paths.dart';
import 'package:konoz/core/di/dependency_injection.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_image.dart';
import 'package:konoz/core/widgets/app_loading.dart';
import 'package:konoz/core/widgets/app_toast.dart';
import 'package:konoz/features/auth/data/model/user_model.dart';
import 'package:konoz/features/auth/presentation/controllers/apple/apple_sign_in_cubit.dart';
import 'package:konoz/features/auth/presentation/controllers/google_signin/google_sign_in_cubit.dart';
import 'package:konoz/generated/locale_keys.g.dart';

class SocialSignInRow extends StatelessWidget {
  const SocialSignInRow({super.key, required this.onSuccess});

  final void Function(AuthResponseModel auth) onSuccess;

  void _error(BuildContext context, String? message) =>
      AppToast.show(context, message: message ?? '', type: AppToastType.error);

  @override
  Widget build(BuildContext context) {
    final showApple = Platform.isIOS;
    final scheme = Theme.of(context).colorScheme;

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<GoogleSignInCubit>()),
        if (showApple) BlocProvider(create: (_) => getIt<AppleSignInCubit>()),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<GoogleSignInCubit, GoogleSignInState>(
            listener: (context, s) {
              if (s.status == GoogleStatus.success && s.auth != null) {
                onSuccess(s.auth!);
              } else if (s.status == GoogleStatus.failure) {
                _error(context, s.failure?.message);
              }
            },
          ),
          if (showApple)
            BlocListener<AppleSignInCubit, AppleSignInState>(
              listener: (context, s) {
                if (s.status == AppleStatus.success && s.auth != null) {
                  onSuccess(s.auth!);
                } else if (s.status == AppleStatus.failure) {
                  _error(context, s.failure?.message);
                }
              },
            ),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            12.verticalSpace,
            Text(
              LocaleKeys.auth_or_login_with.tr(),
              style: AppTextStyles.text12Regular,
            ),
            12.verticalSpace,
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                BlocBuilder<GoogleSignInCubit, GoogleSignInState>(
                  builder: (context, s) => _SocialCircle(
                    isLoading: s.isLoading,
                    onTap: context.read<GoogleSignInCubit>().signIn,
                    child: AppImage.asset(ImagesPaths.google, width: 24),
                  ),
                ),
                if (showApple) ...[
                  16.horizontalSpace,
                  BlocBuilder<AppleSignInCubit, AppleSignInState>(
                    builder: (context, s) => _SocialCircle(
                      isLoading: s.isLoading,
                      onTap: context.read<AppleSignInCubit>().signIn,
                      child: AppImage.asset(
                        ImagesPaths.apple,
                        width: 24,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SocialCircle extends StatelessWidget {
  const _SocialCircle({
    required this.child,
    required this.onTap,
    required this.isLoading,
  });

  final Widget child;
  final VoidCallback onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      customBorder: const CircleBorder(),
      onTap: isLoading ? null : onTap,
      child: Container(
        padding: paddingAll(6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: scheme.onSecondary,
        ),
        child: SizedBox(
          width: 26.sp,
          height: 26.sp,
          child: Center(child: isLoading ? AppLoading(size: 16) : child),
        ),
      ),
    );
  }
}
