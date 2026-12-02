import 'package:equatable/equatable.dart';

enum ProductSort {
  none,
  ratingDesc,
  ratingAsc;

  /// قيمة بارامتر `sort` اللي السيرفر مستنيها (null = الترتيب الافتراضي)
  String? get apiValue => switch (this) {
    ProductSort.none => null,
    ProductSort.ratingDesc => 'rating_desc',
    ProductSort.ratingAsc => 'rating_asc',
  };
}

/// فلتر وترتيب قايمة المنتجات. بيتبعت للسيرفر كـ query params
/// (الفلترة لازم تتم في السيرفر لأن القايمة بصفحات).
class ProductsFilter extends Equatable {
  final ProductSort sort;

  /// أقل نسبة خصم (٪). null = من غير فلتر خصم.
  final int? minDiscount;

  const ProductsFilter({this.sort = ProductSort.none, this.minDiscount});

  static const empty = ProductsFilter();

  bool get isActive => activeCount > 0;

  int get activeCount =>
      (sort != ProductSort.none ? 1 : 0) + (minDiscount != null ? 1 : 0);

  /// بيشيل الترتيب ويسيب فلتر الخصم (لزرار الإغلاق على الشيب)
  ProductsFilter withoutSort() => ProductsFilter(minDiscount: minDiscount);

  /// بيشيل فلتر الخصم ويسيب الترتيب
  ProductsFilter withoutMinDiscount() => ProductsFilter(sort: sort);

  /// بيتضاف على query بتاع GET /products
  Map<String, dynamic> toQuery() => {
    if (sort.apiValue != null) 'sort': sort.apiValue,
    if (minDiscount != null) 'min_discount': minDiscount,
  };

  /// مفتاح للكاش (كولكشن + فلتر)
  String get cacheKey => '${sort.name}-${minDiscount ?? 0}';

  @override
  List<Object?> get props => [sort, minDiscount];
}
