import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/app_update_config.dart';
import 'package:konoz/core/constance/app_keys.dart';
import 'package:konoz/core/di/dependency_injection.dart';
import 'package:konoz/core/router/app_router.dart';
import 'package:konoz/core/theme/app_theme_data.dart';
import 'package:konoz/features/cart/presentation/controller/cart/cart_cubit.dart';
import 'package:konoz/features/layout/presentation/controller/layout_cubit.dart';
import 'package:konoz/features/profile/presentation/controllers/profile/profile_cubit.dart';
import 'package:upgrader/upgrader.dart';

class TreasuresApp extends StatefulWidget {
  const TreasuresApp({super.key});

  @override
  State<TreasuresApp> createState() => _TreasuresAppState();
}

class _TreasuresAppState extends State<TreasuresApp> {
  bool _firstFrameScheduled = false;

  // Created once (not inside build) so the store check isn't repeated every
  // time the theme or language changes.
  late final Upgrader _upgrader;

  @override
  void initState() {
    super.initState();
    _upgrader = Upgrader(
      // iOS looks the app up in a specific country's App Store; the default
      // is US, so it must be set for the Egyptian store.
      countryCode: 'EG',
      // From Firebase Remote Config (`min_app_version`). null = not forced.
      minAppVersion: AppUpdateConfig.minAppVersion,
      // Uncomment ONLY to test the dialog locally, then remove:
      // debugDisplayAlways: true,
      // debugLogging: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 800),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) => GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: MultiBlocProvider(
          providers: [
            BlocProvider(create: (context) => LayoutCubit()),
            BlocProvider.value(value: getIt<ProfileCubit>()..getProfile()),
            BlocProvider.value(value: getIt<CartCubit>()),
          ],
          child: BlocBuilder<LayoutCubit, LayoutState>(
            builder: (context, state) {
              AppConstance.currentLanguage = context.locale.languageCode;

              return MaterialApp.router(
                builder: (context, child) {
                  if (!_firstFrameScheduled) {
                    _firstFrameScheduled = true;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      WidgetsBinding.instance.allowFirstFrame();
                    });
                  }
                  return UpgradeAlert(
                    upgrader: _upgrader,
                    // Required with GoRouter so the dialog uses the right
                    // Navigator context.
                    navigatorKey: AppRouter.router.routerDelegate.navigatorKey,
                    child: child ?? const SizedBox.shrink(),
                  );
                },
                debugShowCheckedModeBanner: false,
                routerConfig: AppRouter.router,
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
                title: 'Knooz',
                theme: AppThemeData.light,
                darkTheme: AppThemeData.dark,
                themeMode: state.themeMode,
              );
            },
          ),
        ),
      ),
    );
  }
}
