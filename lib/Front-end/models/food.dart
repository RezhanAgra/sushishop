class Food {
  final String name;
  final String rating;
  final String price;
  final String imageUrl;

  Food({
    required this.name,
    required this.rating,
    required this.price,
    required this.imageUrl,
  });

  String get getName => name;
  String get getRating => rating;
  String get getPrice => price;
  String get getImageUrl => imageUrl;
}