import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/widgets/no_internet_widget.dart';
import 'package:konoz/features/cart/presentation/controller/cart/cart_cubit.dart';
import 'package:konoz/features/home/presentation/controllers/banners_cubit/banners_cubit.dart';
import 'package:konoz/features/home/presentation/controllers/best_selling/best_selling_cubit.dart';
import 'package:konoz/features/home/presentation/controllers/currently_trending/currently_trending_cubit.dart';
import 'package:konoz/features/home/presentation/controllers/new_arrival/new_arrival_cubit.dart';
import 'package:konoz/features/home/presentation/controllers/packages_cubit.dart';
import 'package:konoz/features/home/presentation/ui/widgets/best_selling_section.dart';
import 'package:konoz/features/home/presentation/ui/widgets/currenttly_trending_section.dart';
import 'package:konoz/features/home/presentation/ui/widgets/new_arrival_section.dart';
import 'package:konoz/features/home/presentation/ui/widgets/home_header.dart';
import 'package:konoz/features/home/presentation/ui/widgets/home_offers_section.dart';
import 'package:konoz/features/home/presentation/ui/widgets/packages_section.dart';
import 'package:konoz/features/profile/presentation/controllers/profile/profile_cubit.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// بيزيد مع كل Pull-to-refresh. تغيّره بيغيّر الـ keys بتاعة السكاشن،
  /// فبتتبني من جديد وكل واحدة بتعمل fetch في initState بتاعها.
  int _refreshTick = 0;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CartCubit>().loadCount();
    });
    super.initState();
  }

  Future<void> _onRefresh() async {
    context.read<CartCubit>().loadCount();
    context.read<ProfileCubit>().getProfile();
    context.read<BannersCubit>().getBanners();
    context.read<BestSellingCubit>().getBestSelling();
    context.read<CurrentlyTrendingCubit>().getCurrentlyTrending();
    context.read<NewArrivalCubit>().getNewArrivals();
    context.read<PackagesCubit>().getPackages();
    setState(() => _refreshTick++);
    await Future<void>.delayed(const Duration(milliseconds: 700));
  }

  @override
  Widget build(BuildContext context) {
    // لما اللغة تتغير الـ keys دي بتتغير، فكل السكاشن بتجيب الداتا من الأول
    // (الـ Accept-Language بيتحدّث في TreasuresApp قبل ما الشاشة دي تتبني).
    final lang = Localizations.localeOf(context).languageCode;
    final tag = '$lang-$_refreshTick';
    final bannersOffline = context.select<BannersCubit, bool>(
      (cubit) => cubit.state.failure?.statusCode == 0,
    );
    final trendingOffline = context.select<CurrentlyTrendingCubit, bool>(
      (cubit) => cubit.state.failure?.statusCode == 0,
    );
    final bestSellingOffline = context.select<BestSellingCubit, bool>(
      (cubit) => cubit.state.failure?.statusCode == 0,
    );
    final newArrivalOffline = context.select<NewArrivalCubit, bool>(
      (cubit) => cubit.state.failure?.statusCode == 0,
    );
    final packagesOffline = context.select<PackagesCubit, bool>(
      (cubit) => cubit.state.failure?.statusCode == 0,
    );
    final isOffline =
        bannersOffline ||
        trendingOffline ||
        bestSellingOffline ||
        newArrivalOffline ||
        packagesOffline;

    return Padding(
      padding: paddingOnly(bottom: 16),
      child: RefreshIndicator(
        onRefresh: _onRefresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: isOffline
              ? [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: NoInternetWidget(onRetry: () => _onRefresh()),
                  ),
                ]
              : [
                  HomeHeader(),
                  HomeOffersSection(key: ValueKey('offers-$tag')),
                  CurrenttlyTrendingSection(key: ValueKey('trending-$tag')),
                  BestSellingSection(key: ValueKey('best-$tag')),
                  NewArrivalSection(key: ValueKey('new-arrival-$tag')),
                  PackagesSection(key: ValueKey('packages-$tag')),
                  const SliverToBoxAdapter(
                    child: SafeArea(top: false, child: SizedBox.shrink()),
                  ),
                ],
        ),
      ),
    );
  }
}
