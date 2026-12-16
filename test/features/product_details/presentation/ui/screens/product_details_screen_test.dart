import 'package:flutter_test/flutter_test.dart';
import 'package:konoz/features/product_details/presentation/ui/screens/product_details_screen.dart';

void main() {
  group('ProductDetailsArgs.buildHeroTag', () {
    test('returns null when the product ID is empty', () {
      expect(ProductDetailsArgs.buildHeroTag(''), isNull);
      expect(ProductDetailsArgs.buildHeroTag('   '), isNull);
    });

    test('trims valid product IDs before building the tag', () {
      expect(
        ProductDetailsArgs.buildHeroTag(' product-123 '),
        'product-image-product-123',
      );
    });
  });
}
