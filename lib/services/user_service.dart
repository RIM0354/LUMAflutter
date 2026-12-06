import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';

class UserService {
  final FirebaseFirestore _db;

  UserService({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('Users');

  Future<AppUser?> getUser(String id) async {
    final doc = await _users.doc(id).get();
    final data = doc.data();
    if (data == null) return null;
    return AppUser.fromMap(doc.id, data);
  }

  Future<void> updateUser(AppUser user) async {
    await _users.doc(user.id).update(user.toMap());
  }
}
