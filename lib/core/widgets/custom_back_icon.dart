import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CustomBackIcon extends StatelessWidget {
  final Color? color;
  const CustomBackIcon({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: InkWell(
        onTap: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/home');
          }
        },
        child: CircleAvatar(
          backgroundColor: colorScheme.onSurface.withValues(alpha: .1),
          child: Icon(Icons.arrow_back, color: color ?? colorScheme.onSurface),
        ),
      ),
    );
  }
}
