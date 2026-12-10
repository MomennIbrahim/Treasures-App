import 'package:flutter_test/flutter_test.dart';
import 'package:konoz/features/cart/data/model/cart_model.dart';

void main() {
  test('extracts cart item size when API appends it to the name', () {
    final cart = CartModel.fromApi({
      'data': {
        'items': [
          {
            'id': 77,
            'type': 'product',
            'product_id': '01M7FEM2Z0EKQ6DHFEPN6EEZ8M',
            'name': 'Baccarat Rouge 30 ml',
            'price': 225,
            'quantity': 1,
            'stock': 1,
          },
        ],
      },
    });

    expect(cart.items.single.name, 'Baccarat Rouge');
    expect(cart.items.single.sizeLabel, '30 ml');
  });

  test('parses stamp reward cart items and disallows increasing quantity', () {
    final cart = CartModel.fromApi({
      'data': {
        'items': [
          {
            'id': 90,
            'type': 'product',
            'product_id': 'reward-product',
            'name': 'Free fragrance 50 ml',
            'price': 0,
            'quantity': 1,
            'stock': 5,
            'is_stamp_reward': true,
          },
        ],
      },
    });

    expect(cart.items.single.isStampReward, isTrue);
    expect(cart.items.single.unitPrice, 0);
    expect(cart.items.single.sizeLabel, '50 ml');
    expect(cart.items.single.canIncrease, isFalse);
  });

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
