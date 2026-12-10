import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:konoz/core/constance/images_paths.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/router/routes.dart';
import 'package:konoz/core/widgets/app_search_bar.dart';
import 'package:konoz/core/widgets/app_toast.dart';
import 'package:konoz/features/layout/presentation/ui/widgets/app_bottom_nav_bar.dart';
import 'package:konoz/features/spin/presentation/controllers/spin/spin_cubit.dart';
import 'package:konoz/generated/locale_keys.g.dart';
import 'package:lottie/lottie.dart';

class LayoutScreen extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const LayoutScreen({super.key, required this.navigationShell});

  @override
  State<LayoutScreen> createState() => _LayoutScreenState();
}

class _LayoutScreenState extends State<LayoutScreen> {
  static const _exitWindow = Duration(seconds: 2);
  DateTime? _lastBackPress;

  @override
  void initState() {
    context.read<SpinCubit>().getWheel();
    super.initState();
  }

  /// بيتنده بس لما مفيش أي صفحة تتقفل (الـ nested navigators بتتقفل الأول).
  void _onBack(bool didPop, Object? result) {
    if (didPop) return;

    final now = DateTime.now();
    final last = _lastBackPress;

    if (last != null && now.difference(last) <= _exitWindow) {
      SystemNavigator.pop();
      return;
    }

    _lastBackPress = now;
    AppToast.show(
      context,
      message: LocaleKeys.layout_press_back_again_to_exit.tr(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final currentPath = GoRouterState.of(context).uri.path;

    final isOrdersScreen = currentPath.contains(Routes.orders);
    final isProductDetailsScreen = currentPath.contains(Routes.productDetails);
    final isProfileScreen = currentPath == Routes.profile;
    final isPersonalDataScreen = currentPath.contains(Routes.personalData);
    final isSettingsScreen = currentPath.contains(Routes.settings);
    final isSearchScreen = currentPath.contains(Routes.search);
    final isCommunityScreen = currentPath.contains(Routes.community);
    final isFaqScreen = currentPath.contains(Routes.faq);
    final isPackageDetails = currentPath.contains(Routes.packageDetails);
    final isStampRewards = currentPath.contains(Routes.stampRewards);

    final hideSearchBar =
        isOrdersScreen ||
        isSettingsScreen ||
        isSearchScreen ||
        isProfileScreen ||
        isProductDetailsScreen ||
        isCommunityScreen ||
        isFaqScreen ||
        isPersonalDataScreen ||
        isStampRewards ||
        isPackageDetails;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: _onBack,
      child: SafeArea(
        top: false,
        bottom: false,
        child: Scaffold(
          floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
          floatingActionButtonAnimator: FloatingActionButtonAnimator.scaling,
          floatingActionButton: Padding(
            padding: paddingOnly(bottom: 50),
            child: FloatingActionButton(
              elevation: 0.0,
              focusColor: Colors.transparent,
              splashColor: Colors.transparent,
              foregroundColor: Colors.transparent,
              backgroundColor: colorScheme.onSecondary.withAlpha(150),
              tooltip: LocaleKeys.layout_let_koko_choose.tr(),
              onPressed: () => context.push(Routes.perfumeMatch),
              clipBehavior: Clip.antiAliasWithSaveLayer,
              shape: const CircleBorder(),
              child: Lottie.asset(ImagesPaths.aiLottie),
            ),
          ),
          appBar: hideSearchBar
              ? null
              : AppSearchBar(
                  showBackIcon:
                      currentPath == Routes.collectionProducts ||
                      currentPath.contains(Routes.favorites) ||
                      currentPath.contains(Routes.offerProducts) ||
                      currentPath.contains(Routes.promotionDetails),
                ),
          extendBody: true,
          body: widget.navigationShell,
          bottomNavigationBar: AppBottomNavBar(
            navigationShell: widget.navigationShell,
          ),
        ),
      ),
    );
  }
}
