import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/generated/locale_keys.g.dart';
import 'package:lottie/lottie.dart';

class NoInternetWidget extends StatelessWidget {
  final VoidCallback onRetry;

  const NoInternetWidget({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Lottie.asset(
            'assets/lottie/lost_connection.json',
            width: 180.w,
            height: 180.w,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => Icon(
              Icons.wifi_off_rounded,
              size: 56.sp,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          12.verticalSpace,
          Text(
            LocaleKeys.errors_errors_no_internet.tr(),
            style: AppTextStyles.text12Regular,
            textAlign: TextAlign.center,
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(LocaleKeys.general_retry.tr()),
          ),
        ],
      ),
    );
  }
}
