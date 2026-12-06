import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/app_user.dart';

class AuthService {
  final FirebaseFirestore _db;

  AuthService({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  Future<AppUser?> login(String login, String password) async {
    if (login.trim().isEmpty || password.isEmpty) {
      debugPrint('Connexion refusée : champs vides');
      return null;
    }
    try {
      final result = await _db
          .collection('Users')
          .where('login', isEqualTo: login.trim().toLowerCase())
          .limit(1)
          .get();

      if (result.docs.isEmpty) {
        debugPrint('Connexion refusée : utilisateur "$login" inconnu');
        return null;
      }
      final doc = result.docs.first;
      final user = AppUser.fromMap(doc.id, doc.data());
      if (user.password != password) {
        debugPrint('Connexion refusée : mot de passe incorrect');
        return null;
      }
      return user;
    } catch (e) {
      debugPrint('Erreur lors de la connexion : $e');
      return null;
    }
  }
}
