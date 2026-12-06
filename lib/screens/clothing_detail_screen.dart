import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/clothing.dart';
import '../providers/session_provider.dart';
import '../services/cart_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/clothing_image.dart';

class ClothingDetailScreen extends StatelessWidget {
  final Clothing clothing;
  final Object? heroTag;

  const ClothingDetailScreen({super.key, required this.clothing, this.heroTag});

  Future<void> _addToCart(BuildContext context) async {
    final user = context.read<SessionProvider>().user;
    final messenger = ScaffoldMessenger.of(context);
    if (user == null) return;
    try {
      await CartService().add(user.id, clothing);
      messenger.showSnackBar(
        SnackBar(content: Text('« ${clothing.title} » ajouté au panier')),
      );
    } catch (e) {
      debugPrint('Erreur ajout panier : $e');
      messenger.showSnackBar(
        const SnackBar(content: Text("Impossible d'ajouter au panier")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget image = ClothingImage(clothing.imageUrl);
    if (heroTag != null) image = Hero(tag: heroTag!, child: image);

    return Scaffold(
      appBar: AppBar(title: Text(clothing.title.toUpperCase())),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.4, end: 0),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOutCubic,
                child: AspectRatio(aspectRatio: 3 / 4, child: image),
                builder: (context, angle, child) => Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY(angle),
                  child: child,
                ),
              ),
              const SizedBox(height: 24),
              Text(clothing.brand.toUpperCase(), style: AppTheme.labelStyle),
              const SizedBox(height: 6),
              Text(clothing.title, style: AppTheme.titleStyle),
              const SizedBox(height: 10),
              Text(
                formatPrice(clothing.price),
                style: AppTheme.priceStyle.copyWith(fontSize: 18),
              ),
              const Divider(height: 40),
              _InfoRow(label: 'CATÉGORIE', value: clothing.category),
              _InfoRow(label: 'TAILLE', value: clothing.size),
              _InfoRow(label: 'MARQUE', value: clothing.brand),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Retour'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _addToCart(context),
                      child: const Text('Ajouter au panier'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(width: 110, child: Text(label, style: AppTheme.labelStyle)),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: const TextStyle(color: AppTheme.ink),
            ),
          ),
        ],
      ),
    );
  }
}
