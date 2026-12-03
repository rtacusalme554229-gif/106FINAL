import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

class ServiceImage extends StatelessWidget {
  final String imageUrl;
  final double size;

  const ServiceImage({super.key, this.imageUrl = '', this.size = 56});

  Widget _placeholder() {
    return Center(
      child: Icon(
        Icons.content_cut,
        color: AppColors.primary,
        size: size * 0.45,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(12),
      ),
      child: imageUrl.trim().isEmpty
          ? _placeholder()
          : Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return _placeholder();
              },
            ),
    );
  }
}
