import 'package:flutter_test/flutter_test.dart';
import 'package:konoz/features/cart/data/model/cart_model.dart';

void main() {
  test('parses similar products from the cart response', () {
    final cart = CartModel.fromApi({
      'data': {
        'items': [],
        'item_count': 0,
        'similar_products': [
          {
            'id': 'recommended-product',
            'name': 'Recommended fragrance',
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

    expect(cart.similarProducts.single.id, 'recommended-product');
    expect(cart.similarProducts.single.sizes.single.label, '30 ml');
  });
}
