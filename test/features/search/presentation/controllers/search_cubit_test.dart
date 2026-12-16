import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:konoz/core/error/app_failure.dart';
import 'package:konoz/core/shared_model.dart/product_item_model.dart';
import 'package:konoz/features/search/data/repo/search_repo.dart';
import 'package:konoz/features/search/presentation/controllers/search/search_cubit.dart';

void main() {
  test('a fresh search clears old state and can search again', () async {
    final repo = _FakeSearchRepo();
    final cubit = SearchCubit(repo);
    addTearDown(cubit.close);

    await cubit.loadTrending();
    await cubit.searchNow('first');
    expect(cubit.state.status, SearchStatus.success);
    expect(cubit.state.products, isNotEmpty);

    cubit.onQueryChanged('unfinished');
    cubit.resetSearch();

    expect(cubit.state.status, SearchStatus.initial);
    expect(cubit.state.query, isEmpty);
    expect(cubit.state.products, isEmpty);
    expect(cubit.state.typing, isEmpty);
    expect(cubit.state.suggestions, isEmpty);
    expect(cubit.state.suggestionsLoading, isFalse);
    expect(cubit.state.trending, ['trending']);

    await cubit.searchNow('second');

    expect(cubit.state.status, SearchStatus.success);
    expect(cubit.state.query, 'second');
    expect(repo.searchedQueries, ['first', 'second']);
  });

  test('trending searches can be retried after an empty response', () async {
    final repo = _FakeSearchRepo(emptyFirstTrendingResponse: true);
    final cubit = SearchCubit(repo);
    addTearDown(cubit.close);

    await cubit.loadTrending();
    expect(cubit.state.trending, isEmpty);

    await cubit.loadTrending();

    expect(cubit.state.trending, ['trending']);
    expect(repo.trendingRequests, 2);
  });
}

class _FakeSearchRepo implements SearchRepo {
  final bool emptyFirstTrendingResponse;
  final List<String> searchedQueries = [];
  int trendingRequests = 0;

  _FakeSearchRepo({this.emptyFirstTrendingResponse = false});

  @override
  Future<Either<AppFailure, List<ProductItemModel>>> searchProducts(
    String query,
  ) async {
    searchedQueries.add(query);
    return Right([ProductItemModel.empty()]);
  }

  @override
  Future<Either<AppFailure, List<String>>> getTrending() async {
    trendingRequests++;
    if (emptyFirstTrendingResponse && trendingRequests == 1) {
      return const Right([]);
    }
    return const Right(['trending']);
  }

  @override
  Future<List<String>> getSuggestions(String query) async => const [];

  @override
  Future<void> logSearch(String query) async {}
}
