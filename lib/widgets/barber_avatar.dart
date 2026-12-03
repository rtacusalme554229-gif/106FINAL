import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

class BarberAvatar extends StatelessWidget {
  final String imageUrl;
  final double radius;

  const BarberAvatar({super.key, this.imageUrl = '', this.radius = 28});

  Widget _placeholder() {
    return Center(
      child: Icon(Icons.person_outline, size: radius, color: AppColors.primary),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: AppColors.lightGreen,
        shape: BoxShape.circle,
      ),
      child: imageUrl.trim().isEmpty
          ? _placeholder()
          : Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, error, stackTrace) => _placeholder(),
            ),
    );
  }
}
