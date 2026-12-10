import 'package:flutter_test/flutter_test.dart';
import 'package:konoz/features/product_details/data/model/product_details_model.dart';

void main() {
  test('parses similar products from product details response', () {
    final product = ProductDetailsModel.fromJson({
      'data': {
        'id': 'main-product',
        'similar_products': [
          {
            'id': 'similar-product',
            'name': 'Similar fragrance',
            'collection_id': 'unisex',
            'collection': 'Unisex',
            'rating': 4.5,
            'reviews': 2,
            'image': 'https://example.com/image.jpg',
            'from_price': 225,
            'sizes': [
              {
                'label': '30 ml',
                'price': 250,
                'discount_percent': 10,
                'price_after': 225,
                'quantity': 1,
                'status': 'available',
              },
            ],
          },
        ],
      },
    });

    final similar = product.similarProducts.single;
    expect(similar.id, 'similar-product');
    expect(similar.name, 'Similar fragrance');
    expect(similar.image, 'https://example.com/image.jpg');
    expect(similar.sizes.single.label, '30 ml');

    final restored = ProductDetailsModel.fromJson(product.toJson());
    expect(restored.similarProducts.single.id, similar.id);
    expect(restored.similarProducts.single.sizes.single.label, '30 ml');
  });
}
