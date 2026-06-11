import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ActivityModel {
  final String id;
  final String name;
  final String category;
  final String categoryColorHex;
  final double rating;
  final int reviews;
  final String duration;
  final String difficulty;
  final double price;
  final String priceUnit;
  final String imageUrl;
  final String description;
  final List<String> included;
  final List<String> toBring;
  final List<String> availableTimes;
  final List<String> gallery;

  const ActivityModel({
    required this.id,
    required this.name,
    required this.category,
    required this.categoryColorHex,
    required this.rating,
    required this.reviews,
    required this.duration,
    required this.difficulty,
    required this.price,
    required this.priceUnit,
    required this.imageUrl,
    required this.description,
    this.included = const [],
    this.toBring = const [],
    this.availableTimes = const [],
    this.gallery = const [],
  });

  Color get categoryColor {
    try {
      return Color(int.parse(categoryColorHex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFFC9A633); // Default gold
    }
  }

  factory ActivityModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ActivityModel.fromMap(data, doc.id);
  }

  factory ActivityModel.fromMap(Map<String, dynamic> data, String documentId) {
    return ActivityModel(
      id: documentId,
      name: data['name'] ?? '',
      category: data['category'] ?? 'Activity',
      categoryColorHex: data['categoryColor'] ?? '#C9A633',
      rating: (data['rating'] ?? 0.0).toDouble(),
      reviews: data['reviews'] ?? 0,
      duration: data['duration'] ?? '',
      difficulty: data['difficulty'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      priceUnit: data['priceUnit'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      description: data['description'] ?? '',
      included: List<String>.from(data['included'] ?? []),
      toBring: List<String>.from(data['toBring'] ?? []),
      availableTimes: List<String>.from(data['availableTimes'] ?? []),
      gallery: List<String>.from(data['gallery'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'categoryColor': categoryColorHex,
      'rating': rating,
      'reviews': reviews,
      'duration': duration,
      'difficulty': difficulty,
      'price': price,
      'priceUnit': priceUnit,
      'imageUrl': imageUrl,
      'description': description,
    };
  }
}
