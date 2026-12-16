import 'package:flutter_test/flutter_test.dart';
import 'package:konoz/core/error/app_failure.dart';
import 'package:konoz/features/home/presentation/controllers/banners_cubit/banners_cubit.dart';

void main() {
  test('clears an offline failure after a successful retry', () {
    const offlineFailure = RemoteServerFailure('No internet', 0);
    final failedState = BannersState(
      status: BannersStatus.failure,
      failure: offlineFailure,
    );

    final retriedState = failedState.copyWith(status: BannersStatus.success);

    expect(retriedState.failure, isNull);
  });
}
