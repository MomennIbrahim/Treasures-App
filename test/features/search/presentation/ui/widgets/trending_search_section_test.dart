import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:konoz/core/error/app_failure.dart';
import 'package:konoz/core/shared_model.dart/product_item_model.dart';
import 'package:konoz/features/search/data/repo/search_repo.dart';
import 'package:konoz/features/search/presentation/controllers/search/search_cubit.dart';
import 'package:konoz/features/search/presentation/ui/widgets/trending_search_section.dart';

void main() {
  testWidgets('renders trending terms loaded by the search cubit', (
    tester,
  ) async {
    final cubit = SearchCubit(_FakeSearchRepo());
    addTearDown(cubit.close);
    await cubit.loadTrending();

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 800),
        builder: (_, _) => MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: Scaffold(
              body: CustomScrollView(slivers: const [TendingSearchSection()]),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Trending Searches'), findsOneWidget);
    expect(find.text('popular perfume'), findsOneWidget);
  });
}

class _FakeSearchRepo implements SearchRepo {
  @override
  Future<Either<AppFailure, List<ProductItemModel>>> searchProducts(
    String query,
  ) async => const Right([]);

  @override
  Future<Either<AppFailure, List<String>>> getTrending() async =>
      const Right(['popular perfume']);

  @override
  Future<List<String>> getSuggestions(String query) async => const [];

  @override
  Future<void> logSearch(String query) async {}
}
