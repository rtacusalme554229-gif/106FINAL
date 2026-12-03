import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

class AuthBrand extends StatelessWidget {
  final bool light;
  final bool compact;

  const AuthBrand({super.key, this.light = false, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final foreground = light ? Colors.white : AppColors.primary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: compact ? 42 : 54,
          height: compact ? 42 : 54,
          decoration: BoxDecoration(
            color: light
                ? Colors.white.withValues(alpha: 0.15)
                : AppColors.primary,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            Icons.content_cut,
            color: Colors.white,
            size: compact ? 23 : 30,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'trimly.',
          style: TextStyle(
            fontSize: compact ? 30 : 38,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.8,
            color: foreground,
          ),
        ),
      ],
    );
  }
}
