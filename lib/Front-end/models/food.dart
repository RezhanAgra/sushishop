class Food {
  final String id;
  final String name;
  final double rating;

  /// Price in Rupiah.
  final int price;

  /// Either a bundled asset path or an http(s) URL.
  final String imagePath;
  final String description;

  const Food({
    required this.id,
    required this.name,
    required this.rating,
    required this.price,
    required this.imagePath,
    required this.description,
  });

  factory Food.fromMap(Map<String, dynamic> map) => Food(
        id: map['id'] as String,
        name: map['name'] as String,
        rating: (map['rating'] as num).toDouble(),
        price: (map['price'] as num).toInt(),
        imagePath: map['image_path'] as String,
        description: (map['description'] as String?) ?? '',
      );

  @override
  bool operator ==(Object other) => other is Food && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
