import 'package:konoz/core/shared_model.dart/product_item_model.dart' as shared;
import 'package:konoz/features/product_details/data/model/product_details_model.dart'
    as details;
import 'package:konoz/features/promotion/data/model/promotion_model.dart';

shared.ProductItemModel promotionCartProduct(
  PromotionProductModel product,
  bool isArabic,
) {
  final sizes = product.sizes.map(promotionCartSize).toList();
  final fromPrice = sizes.isEmpty
      ? 0
      : sizes.map((size) => size.priceAfter).reduce((a, b) => a < b ? a : b);

  return shared.ProductItemModel(
    id: product.id,
    name: product.localizedName(isArabic),
    collectionId: '',
    collection: '',
    description: '',
    rating: 0,
    reviews: 0,
    longevity: '',
    sillage: '',
    image: product.image,
    fromPrice: fromPrice,
    sizes: sizes,
  );
}

shared.ProductSizeModel promotionCartSize(details.ProductSizeModel size) {
  final quantity = _toInt(size.inStock);
  final price = _toInt(size.price, fallback: _toInt(size.discountPrice));
  return shared.ProductSizeModel(
    label: '${size.value} ${size.unit}'.trim(),
    price: price,
    discountPercent: _toInt(size.discountPercentage),
    priceAfter: _toInt(size.discountPrice, fallback: price),
    quantity: quantity,
    status: size.status.isNotEmpty
        ? size.status
        : quantity > 0
        ? 'available'
        : 'out_of_stock',
  );
}

int _toInt(String? value, {int fallback = 0}) =>
    num.tryParse(value ?? '')?.round() ?? fallback;
