 
import 'package:konoz/core/shared_model.dart/product_item_model.dart';

/// One recommended perfume: the usual product card + the sentence
/// the backend (Gemini or the catalog fallback) wrote about why it fits.
class PerfumeMatchResult {
  const PerfumeMatchResult({required this.product, required this.reason});

  final ProductItemModel product;
  final String reason;

  factory PerfumeMatchResult.fromApi(Map<String, dynamic> json) {
    return PerfumeMatchResult(
      product: ProductItemModel.fromApi(json),
      reason: (json['reason'] ?? '').toString().trim(),
    );
  }
}
