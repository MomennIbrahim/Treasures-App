import 'package:flutter_test/flutter_test.dart';
import 'package:konoz/core/shared_model.dart/product_item_model.dart';

void main() {
  test('reads product description from the search response', () {
    final product = ProductItemModel.fromApi({
      'id': 'product-1',
      'description': 'A fragrance description.',
    });

    expect(product.description, 'A fragrance description.');
  });
}
