import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:konoz/core/di/dependency_injection.dart';
import 'package:konoz/features/auth/presentation/ui/widgets/auth_gate.dart';
import 'package:konoz/features/cart/presentation/ui/screens/cart_screen.dart';
import 'package:konoz/features/checkout/presentation/controllers/checkout/checkout_cubit.dart';
import 'package:konoz/features/checkout/presentation/ui/screens/checkout_screen.dart';
import 'package:konoz/features/collection_products/presentation/controllers/collection_products/collection_products_cubit.dart';
import 'package:konoz/features/collection_products/presentation/ui/screens/collection_products_screen.dart';
import 'package:konoz/features/collections/presentation/controllers/collections/collections_cubit.dart';
import 'package:konoz/features/community/presentation/ui/community_screen.dart';
import 'package:konoz/features/faq/presentation/controllers/faq_cubit.dart';
import 'package:konoz/features/faq/presentation/ui/faq_screen.dart';
import 'package:konoz/features/home/presentation/controllers/banners_cubit/banners_cubit.dart';
import 'package:konoz/features/home/presentation/controllers/best_selling/best_selling_cubit.dart';
import 'package:konoz/features/home/presentation/controllers/currently_trending/currently_trending_cubit.dart';
import 'package:konoz/features/home/presentation/controllers/new_arrival/new_arrival_cubit.dart';
import 'package:konoz/features/home/presentation/controllers/packages_cubit.dart';
import 'package:konoz/features/home/presentation/ui/screens/home_screen.dart';
import 'package:konoz/features/layout/presentation/ui/screens/layout_screen.dart';
import 'package:konoz/features/onboarding/presentation/ui/screens/onboarding_screen.dart';
import 'package:konoz/features/onboarding/presentation/ui/widgets/onboarding_storage.dart';
import 'package:konoz/features/order_details/presentation/controllers/order_details/order_details_cubit.dart';
import 'package:konoz/features/order_details/presentation/ui/screens/order_details_screen.dart';
import 'package:konoz/features/orders/presentation/controllers/orders/orders_cubit.dart';
import 'package:konoz/features/orders/presentation/ui/screens/orders_screen.dart';
import 'package:konoz/features/package_details/presentation/controller/package_details_cubit.dart';
import 'package:konoz/features/package_details/presentation/ui/screens/package_details_screen.dart';
import 'package:konoz/features/perfume_match/presentation/controllers/perfume_match_cubit.dart';
import 'package:konoz/features/perfume_match/presentation/ui/screens/perfume_match_screen.dart';
import 'package:konoz/features/personal_data/presentation/controllers/addresses/addresses_cubit.dart';
import 'package:konoz/features/personal_data/presentation/ui/screens/personal_data_screen.dart';
import 'package:konoz/features/personal_data/presentation/ui/widgets/address_picker_screen.dart';
import 'package:konoz/features/product_details/presentation/controllers/product_details/product_details_cubit.dart';
import 'package:konoz/features/product_details/presentation/ui/screens/product_details_screen.dart';
import 'package:konoz/features/profile/presentation/ui/screens/profile_screen.dart';
import 'package:konoz/features/promotion/presentation/controller/promotion_details_cubit.dart';
import 'package:konoz/features/promotion/presentation/ui/screen/promotion_details_screen.dart';
import 'package:konoz/features/search/presentation/controllers/search/search_cubit.dart';
import 'package:konoz/features/search/presentation/ui/screens/search_products_screen.dart';
import 'package:konoz/features/search/presentation/ui/screens/search_screen.dart';
import 'package:konoz/features/settings/presentation/controllers/logout/logout_cubit.dart';
import 'package:konoz/features/settings/presentation/ui/screens/settings_screen.dart';
import 'package:konoz/features/spin/presentation/controllers/spin/spin_cubit.dart';
import 'package:konoz/features/spin/presentation/ui/screens/spin_screen.dart';
import 'package:konoz/features/stamp_rewards/presentation/controllers/stamp_rewards_cubit.dart';
import 'package:konoz/features/stamp_rewards/presentation/ui/screens/stamp_rewards_screen.dart';

import '../../../../../core/router/routes.dart';

class AppRouter {
  /// Set this in `main()` BEFORE the first access to [router]:
  ///   AppRouter.onboardingSeen = await OnboardingStorage.isSeen();
  /// `router` is a lazy static, so it reads the value on first use.
  static bool onboardingSeen = true;

  static final GoRouter router = GoRouter(
    redirect: (context, state) => null,
    initialLocation: onboardingSeen ? Routes.home : Routes.onboarding,
    routes: [
      GoRoute(
        path: Routes.onboarding,
        builder: (context, state) => OnboardingScreen(
          onFinished: () async {
            await OnboardingStorage.markSeen();
            if (context.mounted) {
              // Routes.auth is commented out below (AuthGate handles login
              // inside the screens), so finish on the home screen.
              context.go(Routes.home);
            }
          },
        ),
      ),
      GoRoute(
        path: '/products/:id',
        pageBuilder: (context, state) => AppPageTransition.fade(
          state: state,
          child: BlocProvider(
            create: (_) => getIt.get<ProductDetailsCubit>(),
            child: ProductDetailsScreen(productId: state.pathParameters['id']!),
          ),
        ),
      ),
      GoRoute(
        path: '/packages/:id',
        pageBuilder: (context, state) => AppPageTransition.fade(
          state: state,
          child: BlocProvider(
            create: (_) => getIt<PackageDetailsCubit>(),
            child: PackageDetailsScreen(packageId: state.pathParameters['id']!),
          ),
        ),
      ),
      GoRoute(
        path: Routes.spin,
        pageBuilder: (context, state) {
          return AppPageTransition.fade(
            state: state,
            child: BlocProvider(
              create: (context) => getIt.get<SpinCubit>(),
              child: SpinWheelScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: Routes.perfumeMatch,
        builder: (context, state) => BlocProvider(
          create: (context) => getIt.get<PerfumeMatchCubit>()..loadQuestions(),
          child: PerfumeMatchScreen(),
        ),
      ),
      // Auth Routes
      // GoRoute(
      //   path: Routes.auth,
      //   pageBuilder: (context, state) {
      //     return AppPageTransition.fade(
      //       state: state,
      //       child: MultiBlocProvider(
      //         providers: [
      //           BlocProvider(create: (_) => getIt.get<SendOtpCubit>()),
      //           BlocProvider(create: (_) => getIt.get<GoogleSignInCubit>()),
      //         ],
      //         child: AuthScreen(),
      //       ),
      //     );
      //   },
      // ),
      // GoRoute(
      //   path: Routes.otp,
      //   pageBuilder: (context, state) {
      //     final phone = state.extra as String;
      //     return AppPageTransition.fade(
      //       state: state,
      //       child: BlocProvider(
      //         create: (context) => getIt.get<VerifyOtpCubit>(),
      //         child: OtpScreen(phone: phone),
      //       ),
      //     );
      //   },
      // ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MultiBlocProvider(
            providers: [
              BlocProvider(create: (context) => getIt.get<SpinCubit>()),
              BlocProvider(create: (_) => getIt<SearchCubit>()..loadTrending()),
            ],
            child: LayoutScreen(navigationShell: navigationShell),
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (context, state) => MultiBlocProvider(
                  providers: [
                    BlocProvider.value(value: getIt.get<BannersCubit>()),
                    BlocProvider.value(value: getIt.get<BestSellingCubit>()),
                    BlocProvider.value(
                      value: getIt.get<CurrentlyTrendingCubit>(),
                    ),
                    BlocProvider.value(value: getIt.get<PackagesCubit>()),
                    BlocProvider.value(value: getIt.get<NewArrivalCubit>()),
                  ],
                  child: HomeScreen(),
                ),

                routes: [
                  GoRoute(
                    path: Routes.promotionDetails,
                    pageBuilder: (context, state) => AppPageTransition.fade(
                      state: state,
                      child: BlocProvider(
                        create: (context) => getIt.get<PromotionDetailsCubit>(),
                        child: PromotionDetailsScreen(
                          promotionId: int.parse(state.extra as String),
                        ),
                      ),
                    ),
                  ),
                  GoRoute(
                    path: Routes.productDetails,
                    pageBuilder: (context, state) {
                      final extra = state.extra;
                      final productId = extra is ProductDetailsArgs
                          ? extra.productId
                          : extra as String;
                      final heroImage = extra is ProductDetailsArgs
                          ? extra.heroImage
                          : null;
                      final heroTag = extra is ProductDetailsArgs
                          ? extra.heroTag
                          : null;
                      return AppPageTransition.fade(
                        state: state,
                        child: BlocProvider(
                          create: (context) => getIt.get<ProductDetailsCubit>(),
                          child: ProductDetailsScreen(
                            productId: productId,
                            heroImage: heroImage,
                            heroTag: heroTag,
                          ),
                        ),
                      );
                    },
                  ),
                  // GoRoute(
                  //   path: Routes.offerProducts,
                  //   pageBuilder: (context, state) {
                  //     final products =
                  //         state.extra as List<ProductItemModel>? ?? const [];
                  //     return AppPageTransition.fade(
                  //       state: state,
                  //       child: OfferProductsScreen(products: products),
                  //     );
                  //   },
                  // ),
                  GoRoute(
                    path: Routes.packageDetails,
                    pageBuilder: (context, state) => AppPageTransition.fade(
                      state: state,
                      child: BlocProvider(
                        create: (context) => getIt<PackageDetailsCubit>(),
                        child: PackageDetailsScreen(
                          packageId: state.extra as String,
                        ),
                      ),
                    ),
                  ),
                  GoRoute(
                    path: Routes.search,
                    pageBuilder: (context, state) {
                      final extra = state.extra;
                      return AppPageTransition.fade(
                        state: state,
                        child: SearchScreen(
                          initialQuery: extra is String ? extra : null,
                        ),
                      );
                    },
                    routes: [
                      GoRoute(
                        path: Routes.searchResult,
                        pageBuilder: (context, state) => AppPageTransition.fade(
                          state: state,
                          child: const SearchProductsScreen(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          // ───────── تاب المتجر: كل المنتجات + الكولكشنز كتابات جواه ─────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.collections,
                builder: (context, state) => MultiBlocProvider(
                  providers: [
                    BlocProvider(
                      create: (_) => getIt.get<CollectionProductsCubit>(),
                    ),
                    // نفس الـ instance المشترك عشان التابات
                    BlocProvider.value(value: getIt.get<CollectionsCubit>()),
                  ],
                  // '' = All
                  child: const CollectionProductsScreen(collectionId: ''),
                ),
                routes: [
                  GoRoute(
                    path: Routes.productDetails,
                    pageBuilder: (context, state) {
                      final extra = state.extra;
                      final productId = extra is ProductDetailsArgs
                          ? extra.productId
                          : extra as String;
                      final heroImage = extra is ProductDetailsArgs
                          ? extra.heroImage
                          : null;
                      final heroTag = extra is ProductDetailsArgs
                          ? extra.heroTag
                          : null;
                      return AppPageTransition.fade(
                        state: state,
                        child: BlocProvider(
                          create: (context) => getIt.get<ProductDetailsCubit>(),
                          child: ProductDetailsScreen(
                            productId: productId,
                            heroImage: heroImage,
                            heroTag: heroTag,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              // لسه شغال لو في مكان بيفتح كولكشن معيّن (push + extra = id)
              GoRoute(
                path: Routes.collectionProducts,
                pageBuilder: (context, state) {
                  final collectionId = state.extra as String;
                  return AppPageTransition.fade(
                    state: state,
                    child: MultiBlocProvider(
                      providers: [
                        BlocProvider(
                          create: (_) => getIt.get<CollectionProductsCubit>(),
                        ),
                        // نفس الـ instance المشترك عشان التابات
                        BlocProvider.value(
                          value: getIt.get<CollectionsCubit>(),
                        ),
                      ],
                      child: CollectionProductsScreen(
                        collectionId: collectionId,
                      ),
                    ),
                  );
                },
                routes: [
                  GoRoute(
                    path: Routes.productDetails,
                    pageBuilder: (context, state) {
                      final extra = state.extra;
                      final productId = extra is ProductDetailsArgs
                          ? extra.productId
                          : extra as String;
                      final heroImage = extra is ProductDetailsArgs
                          ? extra.heroImage
                          : null;
                      final heroTag = extra is ProductDetailsArgs
                          ? extra.heroTag
                          : null;
                      return AppPageTransition.fade(
                        state: state,
                        child: BlocProvider(
                          create: (context) => getIt.get<ProductDetailsCubit>(),
                          child: ProductDetailsScreen(
                            productId: productId,
                            heroImage: heroImage,
                            heroTag: heroTag,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),

          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.cart,
                builder: (context, state) =>
                    AuthGate(child: const CartScreen()),
              ),
            ],
          ),

          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.profile,
                pageBuilder: (context, state) => AppPageTransition.fade(
                  state: state,
                  child: BlocProvider(
                    create: (_) => getIt<LogoutCubit>(),
                    child: const ProfileScreen(),
                  ),
                ),
                routes: [
                  GoRoute(
                    path: Routes.orders,
                    pageBuilder: (context, state) {
                      return AppPageTransition.fade(
                        state: state,
                        child: BlocProvider(
                          create: (_) => getIt<OrdersCubit>()..getOrders(),
                          child: const OrdersScreen(),
                        ),
                      );
                    },
                  ),
                  GoRoute(
                    path: Routes.stampRewards,
                    pageBuilder: (context, state) => AppPageTransition.fade(
                      state: state,
                      child: AuthGate(
                        child: MultiBlocProvider(
                          providers: [
                            BlocProvider(
                              create: (_) =>
                                  getIt<StampRewardsCubit>()..loadCard(),
                            ),
                            BlocProvider.value(
                              value: getIt<CollectionsCubit>(),
                            ),
                          ],
                          child: const StampRewardsScreen(),
                        ),
                      ),
                    ),
                  ),
                  GoRoute(
                    path: Routes.personalData,
                    pageBuilder: (context, state) {
                      return AppPageTransition.fade(
                        state: state,
                        child: PersonalDataScreen(),
                      );
                    },
                  ),
                  // GoRoute(
                  //   path: Routes.favorites,
                  //   pageBuilder: (context, state) {
                  //     return AppPageTransition.fade(
                  //       state: state,
                  //       child: FavoriteScreen(),
                  //     );
                  //   },
                  // ),
                  GoRoute(
                    path: Routes.settings,
                    pageBuilder: (context, state) {
                      return AppPageTransition.fade(
                        state: state,
                        child: const SettingsScreen(),
                      );
                    },
                  ),
                  GoRoute(
                    path: Routes.community,
                    pageBuilder: (context, state) {
                      return AppPageTransition.fade(
                        state: state,
                        child: CommunityScreen(),
                      );
                    },
                  ),
                  GoRoute(
                    path: Routes.faq,
                    pageBuilder: (context, state) {
                      return AppPageTransition.fade(
                        state: state,
                        child: BlocProvider(
                          create: (context) => getIt.get<FaqCubit>(),
                          child: FaqScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),

      GoRoute(
        path: Routes.checkout,
        pageBuilder: (context, state) {
          return AppPageTransition.fade(
            state: state,
            child: BlocProvider(
              create: (context) => getIt.get<CheckoutCubit>()..load(),
              child: CheckoutScreen(),
            ),
          );
        },
      ),

      GoRoute(
        path: Routes.addressPicker,
        pageBuilder: (context, state) {
          return AppPageTransition.fade(
            state: state,
            child: BlocProvider(
              create: (context) => getIt.get<AddressesCubit>(),
              child: AddressPickerScreen(),
            ),
          );
        },
      ),

      GoRoute(
        path: Routes.orderDetails,
        pageBuilder: (context, state) => AppPageTransition.fade(
          state: state,
          child: BlocProvider(
            create: (_) => getIt<OrderDetailsCubit>()..load(state.extra as int),
            child: const OrderDetailsScreen(),
          ),
        ),
      ),
    ],
  );
}

class AppPageTransition {
  static CustomTransitionPage<T> fade<T>({
    required GoRouterState state,
    required Widget child,
  }) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }
}
