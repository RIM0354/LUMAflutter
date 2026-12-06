import 'package:flutter/material.dart';

import '../models/clothing.dart';
import '../services/clothing_service.dart';
import '../widgets/page_route_3d.dart';
import '../widgets/product_card.dart';
import '../widgets/staggered_entry.dart';
import 'clothing_detail_screen.dart';

class BuyScreen extends StatefulWidget {
  const BuyScreen({super.key});

  @override
  State<BuyScreen> createState() => _BuyScreenState();
}

class _BuyScreenState extends State<BuyScreen> {
  late final Stream<List<Clothing>> _clothes = ClothingService().watchAll();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ACHETER')),
      body: StreamBuilder<List<Clothing>>(
        stream: _clothes,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            debugPrint('Erreur de lecture des vêtements : ${snapshot.error}');
            return const Center(
              child: Text('Impossible de charger les vêtements'),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final clothes = snapshot.data!;
          if (clothes.isEmpty) {
            return const Center(child: Text('Aucun vêtement pour le moment'));
          }
          return LayoutBuilder(
            builder: (context, constraints) {
              final columns = (constraints.maxWidth / 280).floor().clamp(2, 5);
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 24,
                  mainAxisExtent:
                      (constraints.maxWidth - 16 * (columns + 1)) /
                          columns *
                          4 /
                          3 +
                      80,
                ),
                itemCount: clothes.length,
                itemBuilder: (context, i) {
                  final clothing = clothes[i];
                  final heroTag = 'clothing-${clothing.id}';
                  return StaggeredEntry(
                    index: i,
                    child: ProductCard(
                      clothing: clothing,
                      heroTag: heroTag,
                      onTap: () => Navigator.of(context).push(
                        PageRoute3D(
                          builder: (_) => ClothingDetailScreen(
                            clothing: clothing,
                            heroTag: heroTag,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
