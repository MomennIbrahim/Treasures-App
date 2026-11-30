import 'package:flutter/material.dart';

class AppRichText extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onTap;
  final TextStyle? normalStyle;
  final TextStyle? actionStyle;

  const AppRichText({
    super.key,
    required this.label,
    required this.value,
    this.onTap,
    this.normalStyle,
    this.actionStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: label,
        style: normalStyle,
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: GestureDetector(
              onTap: onTap ?? () {},
              child: Text(value, style: actionStyle),
            ),
          ),
        ],
      ),
    );
  }
}
