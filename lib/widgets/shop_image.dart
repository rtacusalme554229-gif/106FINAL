import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

class ShopImage extends StatelessWidget {
  final String imageUrl;
  final double? height;
  final double iconSize;

  const ShopImage({
    super.key,
    required this.imageUrl,
    this.height,
    this.iconSize = 54,
  });

  Widget _placeholder() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.lightGreen, AppColors.surfaceSecondary],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.storefront_outlined,
          color: AppColors.primary,
          size: iconSize,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: imageUrl.trim().isEmpty
          ? _placeholder()
          : Image.network(
              imageUrl.trim(),
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) {
                  return child;
                }

                return _placeholder();
              },
              errorBuilder: (context, error, stackTrace) {
                return _placeholder();
              },
            ),
    );
  }
}
