enum FavoriteType { room, spa, dining, activity }

class FavoriteItem {
  final String id;
  final FavoriteType type;
  final String name;
  final String imageUrl;
  final double price;
  final Map<String, dynamic> details;
  final DateTime addedAt;

  FavoriteItem({
    required this.id,
    required this.type,
    required this.name,
    required this.imageUrl,
    required this.price,
    this.details = const {},
    required this.addedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.name,
      'name': name,
      'imageUrl': imageUrl,
      'price': price,
      'details': details,
      'addedAt': addedAt.toIso8601String(),
    };
  }

  factory FavoriteItem.fromMap(Map<String, dynamic> map) {
    return FavoriteItem(
      id: map['id'] ?? '',
      type: FavoriteType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => FavoriteType.room,
      ),
      name: map['name'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      details: Map<String, dynamic>.from(map['details'] ?? {}),
      addedAt: DateTime.tryParse(map['addedAt'] ?? '') ?? DateTime.now(),
    );
  }
}
