import 'package:cloud_firestore/cloud_firestore.dart';

class RestaurantModel {
  final String id;
  final String name;
  final String cuisine;
  final String hours;
  final String priceRange;
  final String imageUrl;
  final String description;
  final List<String> features;
  final Map<String, List<String>> menuHighlights;
  final List<String> gallery;

  const RestaurantModel({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.hours,
    required this.priceRange,
    required this.imageUrl,
    required this.description,
    required this.features,
    required this.menuHighlights,
    required this.gallery,
  });

  factory RestaurantModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RestaurantModel.fromMap(data, doc.id);
  }

  factory RestaurantModel.fromMap(
      Map<String, dynamic> data, String documentId) {
    return RestaurantModel(
      id: documentId,
      name: data['name'] ?? '',
      cuisine: data['cuisine'] ?? '',
      hours: data['hours'] ?? '',
      priceRange: data['priceRange'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      description: data['description'] ?? '',
      features: List<String>.from(data['features'] ?? []),
      menuHighlights: (data['menuHighlights'] as Map<String, dynamic>?)?.map(
            (key, value) => MapEntry(key, List<String>.from(value)),
          ) ??
          {},
      gallery: List<String>.from(data['gallery'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'cuisine': cuisine,
      'hours': hours,
      'priceRange': priceRange,
      'imageUrl': imageUrl,
      'description': description,
      'features': features,
      'menuHighlights': menuHighlights,
      'gallery': gallery,
    };
  }
}
