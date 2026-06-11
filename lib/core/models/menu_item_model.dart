import 'package:cloud_firestore/cloud_firestore.dart';

class MenuItemModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final String currency;
  final String category;
  final String type; // 'beverage', 'food'
  final String imageUrl;
  final String? volume;
  final bool isAvailable;

  const MenuItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.currency,
    required this.category,
    required this.type,
    required this.imageUrl,
    this.volume,
    this.isAvailable = true,
  });

  factory MenuItemModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MenuItemModel.fromMap(data, doc.id);
  }

  factory MenuItemModel.fromMap(Map<String, dynamic> data, String documentId) {
    return MenuItemModel(
      id: documentId,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      currency: data['currency'] ?? 'LKR',
      category: data['category'] ?? 'General',
      type: data['type'] ?? 'beverage',
      imageUrl: data['imageUrl'] ?? '',
      volume: data['volume'],
      isAvailable: data['isAvailable'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'currency': currency,
      'category': category,
      'type': type,
      'imageUrl': imageUrl,
      'volume': volume,
      'isAvailable': isAvailable,
    };
  }
}
