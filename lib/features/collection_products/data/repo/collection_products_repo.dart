import 'package:dartz/dartz.dart';
import 'package:konoz/core/error/app_failure.dart';
import 'package:konoz/core/pagination/paginated.dart';
import 'package:konoz/core/shared_model.dart/product_item_model.dart';
import 'package:konoz/features/collection_products/data/model/products_filter.dart';

abstract class CollectionProductsRepo {
  /// collectionId = null → كل المنتجات (تاب All)
  /// page: رقم الصفحة (يبدأ من 1)
  /// filter: ترتيب + فلتر خصم (بيتبعتوا للسيرفر)
  Future<Either<AppFailure, Paginated<ProductItemModel>>>
  getCollectionProducts({
    String? collectionId,
    int page = 1,
    ProductsFilter filter = ProductsFilter.empty,
  });
}