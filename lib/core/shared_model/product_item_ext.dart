import 'package:konoz/core/shared_model.dart/product_item_model.dart';

extension ProductItemCardX on ProductItemModel {
  /// المقاس اللي بيتعرض سعره في البطاقة: الأرخص بعد الخصم (نفس from_price).
  ProductSizeModel? get displaySize {
    if (sizes.isEmpty) return null;
    return sizes.reduce((a, b) => b.priceAfter < a.priceAfter ? b : a);
  }

  /// المقاس اللي هيتضاف للسلة: المقاس المعروض لو متاح،
  /// وإلا أول مقاس متاح، وإلا null (الزرار بيتعطل).
  ProductSizeModel? get cartSize {
    final shown = displaySize;
    if (shown != null && shown.isSellable) return shown;
    return firstAvailableSize;
  }
}