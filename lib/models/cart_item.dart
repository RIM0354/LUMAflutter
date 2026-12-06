import 'clothing.dart';

class CartItem {
  final String id;
  final Clothing clothing;

  const CartItem({required this.id, required this.clothing});

  factory CartItem.fromMap(String id, Map<String, dynamic> data) {
    return CartItem(
      id: id,
      clothing: Clothing.fromMap(data['clothingId'] as String? ?? '', data),
    );
  }
}
