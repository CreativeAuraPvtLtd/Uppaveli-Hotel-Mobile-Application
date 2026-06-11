import 'package:cloud_firestore/cloud_firestore.dart';

class OnSiteLocationModel {
  final String id;
  final String name;
  final String type; // 'dining', 'facility', 'spa'
  final String description;
  final String? cuisine;
  final String hours;
  final String imageUrl;
  final String? icon; // For material icons key if needed
  final String location;
  final bool isFeatured;

  OnSiteLocationModel({
    required this.id,
    required this.name,
    required this.type,
    required this.description,
    this.cuisine,
    required this.hours,
    required this.imageUrl,
    this.icon,
    required this.location,
    this.isFeatured = false,
  });

  factory OnSiteLocationModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return OnSiteLocationModel(
      id: doc.id,
      name: data['name'] ?? '',
      type: data['type'] ?? 'facility',
      description: data['description'] ?? '',
      cuisine: data['cuisine'],
      hours: data['hours'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      icon: data['icon'],
      location: data['location'] ?? '',
      isFeatured: data['isFeatured'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type,
      'description': description,
      'cuisine': cuisine,
      'hours': hours,
      'imageUrl': imageUrl,
      'icon': icon,
      'location': location,
      'isFeatured': isFeatured,
    };
  }
}
