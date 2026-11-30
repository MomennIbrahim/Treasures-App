import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_image.dart';
import 'package:konoz/features/perfume_match/data/model/perfume_question_model.dart';

class PerfumeOptionTile extends StatelessWidget {
  const PerfumeOptionTile({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
    this.expanded = false,
  });

  final PerfumeOption option;
  final bool selected;
  final VoidCallback onTap;

  /// Full-width tile (single choice) instead of a compact pill (multi choice).
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(expanded ? 32.r : 24.r);
    final image = option.image;

    return InkWell(
      onTap: onTap,
      borderRadius: radius,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: expanded ? double.infinity : null,
        padding: paddingSymmetric(8, expanded ? 6 : 8),
        decoration: BoxDecoration(
          color: selected
              ? scheme.primary.withValues(alpha: .10)
              : scheme.surface,
          borderRadius: radius,
          border: Border.all(
            color: selected ? scheme.primary : Colors.transparent,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
          children: [
            if (image != null) ...[
              ...[
                AppImage.cachedNetwork(
                  image,
                  width: 24.w,
                  height: 24.w,
                  borderRadius: AppRadius.br48,
                ),
                10.horizontalSpace,
              ],
            ],
            Flexible(
              child: Text(
                option.name,
                style: AppTextStyles.text12Regular.copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            if (selected) ...[
              4.horizontalSpace,
              HugeIcon(
                icon: HugeIcons.strokeRoundedCheckmarkCircle03,
                size: 14.sp,
                color: scheme.primary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
