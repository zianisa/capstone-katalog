class ProductItem {
  final int id;
  final String title;
  final double price;
  final String category;
  final String image;
  final String description;
  final String seller;
  final double rating;
  final int sold;
  final String badge;
  bool isFavorite;
  String note;

  ProductItem({
    required this.id,
    required this.title,
    required this.price,
    required this.category,
    required this.image,
    required this.description,
    this.seller = 'Katalog API',
    this.rating = 4.8,
    this.sold = 0,
    this.badge = '',
    this.isFavorite = false,
    this.note = '',
  });

  factory ProductItem.fromApiJson(Map<String, dynamic> json) {
    final rawPrice = (json['price'] as num?)?.toDouble() ?? 10.0;
    final idrPrice = (rawPrice * 15000).roundToDouble();
    final ratingMap = json['rating'] as Map<String, dynamic>?;
    final rate = (ratingMap?['rate'] as num?)?.toDouble() ?? 4.7;
    final count = (ratingMap?['count'] as num?)?.toInt() ?? 50;
    final rawCategory = (json['category'] ?? 'Lainnya').toString();

    return ProductItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] ?? 'Produk Katalog').toString(),
      price: idrPrice,
      category: formatApiCategory(rawCategory),
      image: (json['image'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      seller: 'FakeStore API',
      rating: rate,
      sold: count,
      badge: rate >= 4.5 ? 'Populer' : 'API',
    );
  }

  static String formatApiCategory(String raw) {
    switch (raw.toLowerCase().trim()) {
      case "men's clothing":
        return 'Pakaian Pria';
      case "women's clothing":
        return 'Pakaian Wanita';
      case 'jewelery':
        return 'Perhiasan';
      case 'electronics':
        return 'Elektronik';
      default:
        return raw.isEmpty ? 'Lainnya' : raw;
    }
  }
}
