import 'package:flutter/material.dart';

import '../models/barbershop_model.dart';
import '../utils/app_colors.dart';
import 'shop_image.dart';

class BarbershopCard extends StatelessWidget {
  final BarbershopModel shop;
  final VoidCallback onTap;

  const BarbershopCard({super.key, required this.shop, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // SHOP IMAGE

              SizedBox(
                width: 92,
                height: 108,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: ShopImage(imageUrl: shop.imageUrl, iconSize: 42),
                ),
              ),

              const SizedBox(width: 14),

              // SHOP INFORMATION
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shop.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                        height: 1.3,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          color: AppColors.textSecondary,
                          size: 16,
                        ),

                        const SizedBox(width: 4),

                        Expanded(
                          child: Text(
                            shop.location,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Text(
                      shop.startingPrice > 0
                          ? 'From ₱${shop.startingPrice.toStringAsFixed(2)}'
                          : 'View services & barbers',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 6),

              const Icon(
                Icons.chevron_right,
                color: AppColors.primary,
                size: 23,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
