import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/cart_item.dart';
import '../providers/session_provider.dart';
import '../services/cart_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/clothing_tile.dart';
import '../widgets/staggered_entry.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _cartService = CartService();
  late final String? _userId = context.read<SessionProvider>().user?.id;

  late final Stream<List<CartItem>>? _cart = _userId == null
      ? null
      : _cartService.watchCart(_userId);

  Future<void> _remove(CartItem item) async {
    try {
      await _cartService.remove(_userId!, item.id);
    } catch (e) {
      debugPrint('Erreur suppression panier : $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PANIER')),
      body: _cart == null
          ? const Center(child: Text('Non connecté'))
          : StreamBuilder<List<CartItem>>(
              stream: _cart,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  debugPrint('Erreur de lecture du panier : ${snapshot.error}');
                  return const Center(
                    child: Text('Impossible de charger le panier'),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final items = snapshot.data!;
                final total = items.fold<double>(
                  0,
                  (sum, item) => sum + item.clothing.price,
                );

                return Column(
                  children: [
                    Expanded(
                      child: items.isEmpty
                          ? const Center(child: Text('Votre panier est vide'))
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              itemCount: items.length,
                              itemBuilder: (context, i) => StaggeredEntry(
                                index: i,
                                child: ClothingTile(
                                  clothing: items[i].clothing,
                                  trailing: IconButton(
                                    icon: const Icon(Icons.close),
                                    color: AppTheme.ink,
                                    iconSize: 26,
                                    padding: const EdgeInsets.all(12),
                                    tooltip: 'Retirer',
                                    onPressed: () => _remove(items[i]),
                                  ),
                                ),
                              ),
                            ),
                    ),
                    _TotalBar(total: total),
                  ],
                );
              },
            ),
    );
  }
}

class _TotalBar extends StatelessWidget {
  final double total;

  const _TotalBar({required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(top: BorderSide(color: AppTheme.hairline)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'TOTAL',
            style: TextStyle(
              color: AppTheme.ink,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 3,
            ),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(end: total),
            duration: const Duration(milliseconds: 400),
            builder: (context, value, _) => Text(
              formatPrice(value),
              style: AppTheme.priceStyle.copyWith(fontSize: 18),
            ),
          ),
        ],
      ),
    );
  }
}
