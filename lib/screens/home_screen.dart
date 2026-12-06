import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/cart_item.dart';
import '../providers/session_provider.dart';
import '../services/cart_service.dart';
import '../theme/app_theme.dart';
import 'buy_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  static const _pages = [BuyScreen(), CartScreen(), ProfileScreen()];

  late final String? _userId = context.read<SessionProvider>().user?.id;
  late final Stream<List<CartItem>> _cart = _userId == null
      ? Stream.value(const [])
      : CartService().watchCart(_userId);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppTheme.hairline)),
        ),
        child: StreamBuilder<List<CartItem>>(
          stream: _cart,
          builder: (context, snapshot) {
            final count = snapshot.data?.length ?? 0;
            return BottomNavigationBar(
              currentIndex: _index,
              onTap: (i) => setState(() => _index = i),
              items: [
                const BottomNavigationBarItem(
                  icon: Icon(Icons.attach_money),
                  label: 'Acheter',
                ),
                BottomNavigationBarItem(
                  icon: Badge(
                    isLabelVisible: count > 0,
                    backgroundColor: AppTheme.accent,
                    label: Text('$count'),
                    child: const Icon(Icons.shopping_basket),
                  ),
                  label: 'Panier',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.person),
                  label: 'Profil',
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
