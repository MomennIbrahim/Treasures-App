import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:konoz/core/constance/images_paths.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/router/routes.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_image.dart';
import 'package:konoz/features/cart/presentation/controller/cart/cart_cubit.dart';
import 'package:konoz/generated/locale_keys.g.dart';

class AppBottomNavBar extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppBottomNavBar({super.key, required this.navigationShell});

  void _onTap(BuildContext context, int index) {
    navigationShell.goBranch(
      index,
      initialLocation:
          index == navigationShell.currentIndex &&
          GoRouterState.of(context).uri.path != Routes.home,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      top: false,
      child: Padding(
        padding: paddingAll(16),
        child: ClipRRect(
          borderRadius: AppRadius.br48,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(
              decoration: BoxDecoration(
                color: isDark
                    ? colorScheme.surface.withValues(alpha: 0.60)
                    : colorScheme.surface.withValues(alpha: 0.70),
                borderRadius: AppRadius.br48,
                border: Border.all(
                  color: colorScheme.onSurface.withValues(alpha: 0.10),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.30 : 0.12),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: MediaQuery.removePadding(
                context: context,
                removeBottom: true,
                child: BottomNavigationBar(
                  currentIndex: navigationShell.currentIndex,
                  type: BottomNavigationBarType.fixed,
                  backgroundColor: Colors.transparent,
                  elevation: 0,

                  selectedItemColor: colorScheme.primary,
                  unselectedItemColor: colorScheme.onSurface.withValues(
                    alpha: 0.55,
                  ),

                  selectedLabelStyle: AppTextStyles.text10Bold.copyWith(
                    color: colorScheme.primary,
                  ),
                  unselectedLabelStyle: AppTextStyles.text10Regular.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.55),
                  ),

                  onTap: (index) => _onTap(context, index),

                  // icon = outline (مش مختار)، activeIcon = fill (المختار)
                  items: [
                    BottomNavigationBarItem(
                      icon: const _NavIcon(
                        path: ImagesPaths.homeOutline,
                        selected: false,
                      ),
                      activeIcon: const _NavIcon(
                        path: ImagesPaths.home,
                        selected: true,
                      ),
                      label: LocaleKeys.layout_home.tr(),
                    ),

                    BottomNavigationBarItem(
                      icon: const _NavIcon(
                        path: ImagesPaths.storeOutline,
                        selected: false,
                      ),
                      activeIcon: const _NavIcon(
                        path: ImagesPaths.store,
                        selected: true,
                      ),
                      label: LocaleKeys.layout_shop.tr(),
                    ),

                    BottomNavigationBarItem(
                      icon: const _CartIcon(selected: false),
                      activeIcon: const _CartIcon(selected: true),
                      label: LocaleKeys.layout_cart.tr(),
                    ),

                    // لسه HugeIcon لحد ما يبقى فيه user.png / user-outline.png
                    BottomNavigationBarItem(
                      icon: HugeIcon(
                        icon: HugeIcons.strokeRoundedUser,
                        strokeWidth: 1.5,
                        size: 18.sp,
                      ),
                      label: LocaleKeys.layout_me.tr(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// أيقونة PNG بتتلوّن بلون الثيم: primary لو مختارة، وباهتة لو لأ.
/// (لو الـ PNGs ملونة أصلاً وعايزها زي ما هي، شيل `color`.)
class _NavIcon extends StatelessWidget {
  const _NavIcon({required this.path, required this.selected});

  final String path;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AppImage.asset(
      path,
      width: selected ? 17 : 16,
      color: selected
          ? colorScheme.primary
          : colorScheme.onSurface.withValues(alpha: 0.55),
    );
  }
}

/// أيقونة السلة + badge بيتابع CartCubit.count.
/// BlocSelector بيعمل rebuild للأيقونة دي بس لما العدد يتغير.
class _CartIcon extends StatelessWidget {
  const _CartIcon({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocSelector<CartCubit, CartState, int>(
      selector: (state) => state.count,
      builder: (context, count) {
        return Badge(
          isLabelVisible: count > 0,
          backgroundColor: colorScheme.primary,
          largeSize: 10.sp,
          label: Text(
            count > 99 ? '99+' : '$count',
            style: AppTextStyles.text10Bold.copyWith(
              color: colorScheme.onPrimary,
              fontSize: 9,
            ),
          ),
          child: _NavIcon(
            path: selected
                ? ImagesPaths.shoppingBag
                : ImagesPaths.shoppingBagOutline,
            selected: selected,
          ),
        );
      },
    );
  }
}
