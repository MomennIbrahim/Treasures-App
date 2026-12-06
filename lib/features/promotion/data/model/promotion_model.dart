import 'package:equatable/equatable.dart';
import 'package:konoz/features/product_details/data/model/product_details_model.dart';

num? _toNum(dynamic value) {
  if (value == null) return null;
  return num.tryParse(value.toString());
}

int? _toIntOrNull(dynamic value) {
  if (value == null) return null;
  return int.tryParse(value.toString());
}

class PromotionModel extends Equatable {
  final int id;
  final String name;
  final String nameAr;

  /// percentage | bundle | buy_x_get_y
  final String type;
  final num? percent;
  final num? bundlePrice;
  final int? buyQuantity;
  final int? giftQuantity;

  /// fixed | customer_choice | cheapest
  final String? giftSelection;
  final num? maxGiftPrice;
  final List<PromotionProductModel> buyProducts;
  final List<PromotionProductModel> giftProducts;

  const PromotionModel({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.type,
    this.percent,
    this.bundlePrice,
    this.buyQuantity,
    this.giftQuantity,
    this.giftSelection,
    this.maxGiftPrice,
    this.buyProducts = const [],
    this.giftProducts = const [],
  });

  /// بيانات وهمية للـ Skeletonizer وقت التحميل.
  factory PromotionModel.empty() {
    return PromotionModel(
      id: 0,
      name: 'Promotion name here',
      nameAr: '',
      type: 'percentage',
      percent: 20,
      buyProducts: List.generate(4, (_) => PromotionProductModel.empty()),
      giftProducts: const [],
    );
  }

  bool get isPercentage => type == 'percentage';
  bool get isBundle => type == 'bundle';
  bool get isBuyXGetY => type == 'buy_x_get_y';

  String localizedName(bool isAr) => isAr && nameAr.isNotEmpty ? nameAr : name;

  factory PromotionModel.fromJson(Map<String, dynamic> json) {
    // Support both wrapped ({data: {...}}) and unwrapped responses.
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;

    List<PromotionProductModel> products(dynamic value) {
      return (value is List ? value : const [])
          .whereType<Map>()
          .map(
            (item) => PromotionProductModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    }

    return PromotionModel(
      id: _toIntOrNull(data['id']) ?? 0,
      name: (data['name'] ?? '').toString(),
      nameAr: (data['name_ar'] ?? '').toString(),
      type: (data['type'] ?? '').toString(),
      percent: _toNum(data['percent']),
      bundlePrice: _toNum(data['bundle_price']),
      buyQuantity: _toIntOrNull(data['buy_quantity']),
      giftQuantity: _toIntOrNull(data['gift_quantity']),
      giftSelection: data['gift_selection']?.toString(),
      maxGiftPrice: _toNum(data['max_gift_price']),
      buyProducts: products(data['buy_products']),
      giftProducts: products(data['gift_products']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    nameAr,
    type,
    percent,
    bundlePrice,
    buyQuantity,
    giftQuantity,
    giftSelection,
    maxGiftPrice,
    buyProducts,
    giftProducts,
  ];
}

class PromotionProductModel extends Equatable {
  final String id;
  final String name;
  final String nameAr;
  final String image;
  final List<ProductSizeModel> sizes;

  const PromotionProductModel({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.image,
    required this.sizes,
  });

  String localizedName(bool isAr) => isAr && nameAr.isNotEmpty ? nameAr : name;

  factory PromotionProductModel.empty() {
    return const PromotionProductModel(
      id: '',
      name: 'Product name here',
      nameAr: '',
      image: '',
      sizes: [
        ProductSizeModel(
          id: '',
          value: '100',
          unit: 'ml',
          price: '000',
          discountPrice: '000',
          discountPercentage: '0',
          inStock: '1',
        ),
      ],
    );
  }

  factory PromotionProductModel.fromJson(Map<String, dynamic> json) {
    return PromotionProductModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      nameAr: (json['name_ar'] ?? '').toString(),
      image: (json['image'] ?? '').toString(),
      sizes: (json['sizes'] is List ? json['sizes'] as List : const [])
          .whereType<Map>()
          .map(
            (item) => ProductSizeModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
    );
  }

  @override
  List<Object?> get props => [id, name, nameAr, image, sizes];
}