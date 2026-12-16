import 'package:flutter_test/flutter_test.dart';
import 'package:konoz/core/constance/app_keys.dart';
import 'package:konoz/core/theme/app_text_style.dart';

void main() {
  final originalLanguage = AppConstance.currentLanguage;

  tearDown(() {
    AppConstance.currentLanguage = originalLanguage;
  });

  test('uses Roboto for English', () {
    AppConstance.currentLanguage = 'en';

    expect(AppTextStyles.fontFamily, 'Roboto');
  });

  test('uses Cairo for Arabic', () {
    AppConstance.currentLanguage = 'ar';

    expect(AppTextStyles.fontFamily, 'Cairo');
  });
}
