import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'tm_classifier_stub.dart'
    if (dart.library.js_interop) 'tm_classifier_web.dart';

class ClassifierService {
  static const modelUrl =
      'https://teachablemachine.withgoogle.com/models/sp9maUQXo/';

  static const minProbability = 0.4;
  static const minLead = 0.10;

  static const unknown = 'Inconnue';

  static const _categories = {
    'haut': 'Hauts',
    'pantalon': 'Pantalons',
    'short': 'Shorts',
    'manteau': 'Manteaux',
  };

  Future<String> predictCategory(
    Uint8List imageBytes, {
    String mimeType = 'image/jpeg',
  }) async {
    if (modelUrl.isEmpty) {
      debugPrint('IA : aucun modèle configuré');
      return unknown;
    }
    if (!kIsWeb) {
      debugPrint('IA : classification disponible uniquement sur le web');
      return unknown;
    }
    try {
      final url = modelUrl.endsWith('/') ? modelUrl : '$modelUrl/';
      final dataUrl = 'data:$mimeType;base64,${base64Encode(imageBytes)}';
      final result = await classifyImage(url, dataUrl);
      debugPrint('IA : ${result.summary}');
      final confident =
          result.probability >= minProbability ||
          result.probability - result.secondProbability >= minLead;
      if (!confident) {
        debugPrint('IA : pas assez sûr, catégorie « $unknown »');
        return unknown;
      }
      return _categories[result.label.trim().toLowerCase()] ?? result.label;
    } catch (e) {
      debugPrint('Erreur de classification : $e');
      return unknown;
    }
  }
}
