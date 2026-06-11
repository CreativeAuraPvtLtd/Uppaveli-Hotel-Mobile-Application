import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SpaPricingModel {
  final String duration;
  final double price;
  final String currency;

  const SpaPricingModel({
    required this.duration,
    required this.price,
    required this.currency,
  });

  factory SpaPricingModel.fromMap(Map<String, dynamic> data) {
    return SpaPricingModel(
      duration: data['duration'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      currency: data['currency'] ?? 'USD',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'duration': duration,
      'price': price,
      'currency': currency,
    };
  }
}

class SpaModel {
  final String id;
  final String name;
  final String subtitle;
  final String category;
  final String categoryColorHex;
  final double rating;
  final int reviews;
  final String imageUrl;
  final String description;
  final List<SpaPricingModel> pricing;

  // Legacy fields kept for compatibility if needed, or derived from pricing
  final String duration;
  final double price;
  final String priceUnit;

  const SpaModel({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.category,
    required this.categoryColorHex,
    required this.rating,
    required this.reviews,
    required this.imageUrl,
    required this.description,
    required this.pricing,
    required this.duration,
    required this.price,
    required this.priceUnit,
  });

  Color get categoryColor {
    try {
      return Color(int.parse(categoryColorHex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFFC9A633); // Default gold
    }
  }

  factory SpaModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SpaModel.fromMap(data, doc.id);
  }

  factory SpaModel.fromMap(Map<String, dynamic> data, String documentId) {
    var pricingList = <SpaPricingModel>[];
    if (data['pricing'] != null) {
      pricingList = List<SpaPricingModel>.from(
        (data['pricing'] as List).map((x) => SpaPricingModel.fromMap(x)),
      );
    }

    // Fallback/Derived values
    final firstPrice = pricingList.isNotEmpty ? pricingList.first : null;

    return SpaModel(
      id: documentId,
      name: data['name'] ?? '',
      subtitle: data['subtitle'] ?? '',
      category: data['category'] ?? 'Wellness',
      categoryColorHex: data['categoryColor'] ?? '#C9A633',
      rating: (data['rating'] ?? 0.0).toDouble(),
      reviews: data['reviews'] ?? 0,
      imageUrl: data['imageUrl'] ?? '',
      description: data['description'] ?? '',
      pricing: pricingList,

      // Legacy mapping
      duration: data['duration'] ?? firstPrice?.duration ?? '',
      price: (data['price'] ?? 0.0).toDouble() > 0
          ? (data['price'] ?? 0.0).toDouble()
          : (firstPrice?.price ?? 0.0),
      priceUnit: data['priceUnit'] ?? firstPrice?.currency ?? 'USD',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'subtitle': subtitle,
      'category': category,
      'categoryColor': categoryColorHex,
      'rating': rating,
      'reviews': reviews,
      'imageUrl': imageUrl,
      'description': description,
      'pricing': pricing.map((x) => x.toMap()).toList(),
      'duration': duration,
      'price': price,
      'priceUnit': priceUnit,
    };
  }
}
