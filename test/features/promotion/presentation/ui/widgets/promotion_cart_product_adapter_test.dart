import 'package:flutter_test/flutter_test.dart';
import 'package:konoz/features/product_details/data/model/product_details_model.dart'
    as details;
import 'package:konoz/features/promotion/data/model/promotion_model.dart';
import 'package:konoz/features/promotion/presentation/ui/widgets/promotion_cart_product_adapter.dart';

void main() {
  test('maps promotion product sizes for the shared cart button', () {
    final product = PromotionProductModel(
      id: 'product-1',
      name: 'Fragrance',
      nameAr: 'عطر',
      image: 'image.png',
      sizes: const [
        details.ProductSizeModel(
          id: 'size-30',
          value: '30',
          unit: 'ml',
          price: '250',
          discountPrice: '225',
          discountPercentage: '10',
          inStock: '1',
          status: 'last_one',
        ),
      ],
    );

    final cartProduct = promotionCartProduct(product, true);
    final cartSize = promotionCartSize(product.sizes.single);

    expect(cartProduct.id, 'product-1');
    expect(cartProduct.name, 'عطر');
    expect(cartSize.label, '30 ml');
    expect(cartSize.priceAfter, 225);
    expect(cartSize.quantity, 1);
    expect(cartSize.isSellable, isTrue);
  });
}
