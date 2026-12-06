import 'package:flutter/material.dart';

import '../models/clothing.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'clothing_image.dart';

class ClothingTile extends StatelessWidget {
  final Clothing clothing;
  final Widget? trailing;

  const ClothingTile({super.key, required this.clothing, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: const BoxDecoration(
          color: AppTheme.surface,
          border: Border.fromBorderSide(BorderSide(color: AppTheme.hairline)),
        ),
        child: Row(
          children: [
            ClothingImage(clothing.imageUrl, width: 72, height: 96),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    clothing.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppTheme.ink, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'TAILLE ${clothing.size.toUpperCase()}',
                    style: AppTheme.labelStyle,
                  ),
                  const SizedBox(height: 8),
                  Text(formatPrice(clothing.price), style: AppTheme.priceStyle),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
