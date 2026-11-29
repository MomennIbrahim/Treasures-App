import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
    final radius = BorderRadius.circular(expanded ? 16.r : 24.r);
    final image = option.image;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: expanded ? double.infinity : null,
          padding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: expanded ? 16.h : 10.h,
          ),
          decoration: BoxDecoration(
            color: selected
                ? scheme.primary.withValues(alpha: .10)
                : scheme.surface,
            borderRadius: radius,
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
            children: [
              if (image != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: Image.network(
                    image,
                    width: 36.w,
                    height: 36.w,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        SizedBox(width: 36.w, height: 36.w),
                  ),
                ),
                SizedBox(width: 10.w),
              ],
              Flexible(
                child: Text(
                  option.name,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              if (selected) ...[
                SizedBox(width: 8.w),
                Icon(Icons.check_circle, size: 18.sp, color: scheme.primary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
