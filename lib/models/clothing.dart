import 'dart:convert';
import 'dart:typed_data';

class Clothing {
  Clothing({
    required this.id,
    required this.title,
    required this.category,
    required this.size,
    required this.brand,
    required this.price,
    required this.imageUrl,
    this.imageBytes,
    this.color = 'Non précisée',
    this.style = 'Casual',
    this.pattern = 'Uni',
    this.description = '',
    this.gender = 'Homme',
    this.material = '',
    this.season = 'Toutes saisons',
    this.stock = 0,
    this.reference = '',
    this.availableSizes = const [],
    this.popularity = 0,
    this.createdAt,
  });

  final String id;
  final String title;
  final String category;
  final String size;
  final String brand;
  final double price;
  final String imageUrl;
  final Uint8List? imageBytes;
  final String color;
  final String style;
  final String pattern;
  final String description;
  final String gender;
  final String material;
  final String season;
  final int stock;
  final String reference;
  final List<String> availableSizes;
  final int popularity;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'size': size,
    'brand': brand,
    'price': price,
    'imageUrl': imageUrl,
    'color': color,
    'style': style,
    'pattern': pattern,
    'description': description,
    'gender': gender,
    'material': material,
    'season': season,
    'stock': stock,
    'reference': reference,
    'availableSizes': availableSizes,
    'popularity': popularity,
    'createdAt': (createdAt ?? DateTime.now()).toIso8601String(),
  };

  factory Clothing.fromJson(Map<String, dynamic> json) => Clothing(
    id: json['id'] as String,
    title: json['title'] as String,
    category: json['category'] as String,
    size: json['size'] as String,
    brand: json['brand'] as String,
    price: (json['price'] as num).toDouble(),
    imageUrl: json['imageUrl'] as String? ?? '',
    imageBytes: _decodeLocalImage(
      json['localImageBase64'] ?? json['imageBase64'],
    ),
    color: json['color'] as String? ?? 'Non précisée',
    style: json['style'] as String? ?? 'Casual',
    pattern: json['pattern'] as String? ?? 'Uni',
    description: json['description'] as String? ?? '',
    gender: json['gender'] as String? ?? _legacyGender(json),
    material: json['material'] as String? ?? '',
    season: json['season'] as String? ?? 'Toutes saisons',
    stock: json['stock'] as int? ?? 0,
    reference: json['reference'] as String? ?? '',
    availableSizes: (json['availableSizes'] as List<dynamic>? ?? const [])
        .whereType<String>()
        .toList(),
    popularity: json['popularity'] as int? ?? 0,
    createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
  );
}

String _legacyGender(Map<String, dynamic> json) {
  final name = '${json['title'] ?? ''} ${json['category'] ?? ''}'.toLowerCase();
  if (name.contains('robe') ||
      name.contains('dress') ||
      name.contains('jupe') ||
      name.contains('top') ||
      name.contains('blouse') ||
      name.contains('blazer') ||
      name.contains('femme') ||
      name.contains('women') ||
      name.contains('woman')) {
    return 'Femme';
  }
  return 'Homme';
}

Uint8List? _decodeLocalImage(Object? encoded) {
  if (encoded is! String || encoded.isEmpty) return null;
  try {
    return base64Decode(encoded);
  } on FormatException {
    return null;
  }
}
