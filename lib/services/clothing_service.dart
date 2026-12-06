import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/clothing.dart';

class ClothingService {
  final FirebaseFirestore _db;

  ClothingService({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _clothes =>
      _db.collection('vetements');

  Stream<List<Clothing>> watchAll() {
    return _clothes.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => Clothing.fromMap(doc.id, doc.data()))
          .toList(),
    );
  }

  Future<void> add(Clothing clothing) async {
    await _clothes.add(clothing.toMap());
  }
}
