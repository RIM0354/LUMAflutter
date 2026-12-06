import 'package:flutter/material.dart';

import '../models/clothing.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'clothing_image.dart';
import 'tilt_card.dart';

class ProductCard extends StatelessWidget {
  final Clothing clothing;
  final VoidCallback? onTap;
  final Object? heroTag;

  const ProductCard({
    super.key,
    required this.clothing,
    this.onTap,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    Widget image = ClothingImage(clothing.imageUrl);
    if (heroTag != null) image = Hero(tag: heroTag!, child: image);

    return TiltCard(
      child: Material(
        color: AppTheme.background,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: image),
              Padding(
                padding: const EdgeInsets.fromLTRB(2, 12, 2, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      clothing.brand.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.labelStyle,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      clothing.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppTheme.ink, fontSize: 14),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Taille : ${clothing.size}',
                            style: const TextStyle(
                              color: AppTheme.muted,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Text(
                          formatPrice(clothing.price),
                          style: AppTheme.priceStyle,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
