import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/cart_item.dart';
import '../models/clothing.dart';

class CartService {
  final FirebaseFirestore _db;

  CartService({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _cart(String userId) =>
      _db.collection('Users').doc(userId).collection('cart');

  Stream<List<CartItem>> watchCart(String userId) {
    return _cart(userId).snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => CartItem.fromMap(doc.id, doc.data()))
          .toList(),
    );
  }

  Future<void> add(String userId, Clothing clothing) async {
    await _cart(userId).add({...clothing.toMap(), 'clothingId': clothing.id});
  }

  Future<void> remove(String userId, String cartItemId) async {
    await _cart(userId).doc(cartItemId).delete();
  }
}
