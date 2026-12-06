import 'package:flutter_test/flutter_test.dart';
import 'package:miaged/models/clothing.dart';

void main() {
  test('Clothing.fromMap lit correctement un document Firestore', () {
    final c = Clothing.fromMap('abc', {
      'titre': 'Jean',
      'categorie': 'Pantalon',
      'taille': 'M',
      'marque': 'Levis',
      'prix': 49,
      'image': 'https://exemple.com/jean.png',
    });
    expect(c.id, 'abc');
    expect(c.title, 'Jean');
    expect(c.price, 49.0);
    expect(c.toMap()['categorie'], 'Pantalon');
  });
}
