class Clothing {
  final String id;
  final String title;
  final String category;
  final String size;
  final String brand;
  final double price;
  final String imageUrl;

  const Clothing({
    required this.id,
    required this.title,
    required this.category,
    required this.size,
    required this.brand,
    required this.price,
    required this.imageUrl,
  });

  factory Clothing.fromMap(String id, Map<String, dynamic> data) {
    return Clothing(
      id: id,
      title: data['titre'] as String? ?? '',
      category: data['categorie'] as String? ?? '',
      size: data['taille'] as String? ?? '',
      brand: data['marque'] as String? ?? '',
      price: (data['prix'] as num? ?? 0).toDouble(),
      imageUrl: data['image'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'titre': title,
    'categorie': category,
    'taille': size,
    'marque': brand,
    'prix': price,
    'image': imageUrl,
  };
}
