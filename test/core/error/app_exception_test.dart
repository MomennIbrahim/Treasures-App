import 'package:flutter_test/flutter_test.dart';
import 'package:konoz/core/error/app_exception.dart';
import 'package:konoz/generated/locale_keys.g.dart';

void main() {
  test('only an explicit no-internet exception is classified as offline', () {
    expect(const ConnectionException().isNoInternet, isTrue);
    expect(
      const ConnectionException(LocaleKeys.errors_errors_timeout).isNoInternet,
      isFalse,
    );
  });
}
