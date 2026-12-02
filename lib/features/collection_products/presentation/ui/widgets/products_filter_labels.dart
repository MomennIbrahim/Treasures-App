import 'package:easy_localization/easy_localization.dart';
import 'package:konoz/features/collection_products/data/model/products_filter.dart';
import 'package:konoz/generated/locale_keys.g.dart';

/// نصوص الفلتر، مشتركة بين شاشة الفلتر وشيبس الفلاتر الشغالة.
extension ProductSortLabel on ProductSort {
  String get label => switch (this) {
    ProductSort.none => LocaleKeys.filters_sort_default.tr(),
    ProductSort.ratingDesc => LocaleKeys.filters_sort_rating_desc.tr(),
    ProductSort.ratingAsc => LocaleKeys.filters_sort_rating_asc.tr(),
  };
}

String discountFromLabel(int percent) =>
    LocaleKeys.filters_discount_from.tr(args: [percent.toString()]);
