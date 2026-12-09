import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:konoz/core/router/routes.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_image.dart';
import 'package:konoz/features/package_details/data/model/package_details_model.dart';

/// كارت منتج صغير جوه الباكدج، بيفتح تفاصيل المنتج.
class PackageProductCard extends StatelessWidget {
  final PackageProductModel product;

  const PackageProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: product.id.isEmpty
          ? null
          : () => context.push(
              '${Routes.home}/${Routes.productDetails}',
              // لازم extra: الراوت بيقراه (من غيره هيكرّاش)
              extra: product.id,
            ),
      child: SizedBox(
        width: 110.w,
        height: 150.h,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppImage.cachedNetwork(
                product.image,
                width: double.infinity,
                fit: BoxFit.contain,
                borderRadius: AppRadius.br12,
              ),
            ),
            4.verticalSpace,
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.text12Bold,
            ),
            2.verticalSpace,
            Text(
              product.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.text10Regular,
            ),
          ],
        ),
      ),
    );
  }
}
