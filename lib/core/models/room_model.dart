import 'package:cloud_firestore/cloud_firestore.dart';

/// Model class for Room data from Firestore
class RoomModel {
  final String id;
  final String name;
  final String slug;
  final int price;
  final double rating;
  final int reviews;
  final List<String> images; // URLs from Firebase Storage
  final int sqft;
  final int guests;
  final String bedType;
  final String viewType;
  final List<String> features;
  final String description;
  final String location;
  final bool available;
  final String bookingUrl; // External booking link
  final DateTime createdAt;
  final DateTime updatedAt;

  const RoomModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.price,
    required this.rating,
    required this.reviews,
    required this.images,
    required this.sqft,
    required this.guests,
    required this.bedType,
    required this.viewType,
    required this.features,
    required this.description,
    required this.location,
    required this.available,
    required this.bookingUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Get primary image (first in array)
  String get primaryImage => images.isNotEmpty ? images[0] : '';

  /// Create from Firestore document
  factory RoomModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RoomModel(
      id: doc.id,
      name: data['name'] ?? '',
      slug: data['slug'] ?? '',
      price: (data['price'] as num?)?.toInt() ?? 0,
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      reviews: (data['reviews'] as num?)?.toInt() ?? 0,
      images: List<String>.from(data['images'] ?? []),
      sqft: (data['sqft'] as num?)?.toInt() ?? 0,
      guests: (data['guests'] as num?)?.toInt() ?? 2,
      bedType: data['bedType'] ?? '',
      viewType: data['viewType'] ?? '',
      features: List<String>.from(data['features'] ?? []),
      description: data['description'] ?? '',
      location: data['location'] ?? '',
      available: data['available'] ?? true,
      bookingUrl: data['bookingUrl'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'slug': slug,
      'price': price,
      'rating': rating,
      'reviews': reviews,
      'images': images,
      'sqft': sqft,
      'guests': guests,
      'bedType': bedType,
      'viewType': viewType,
      'features': features,
      'description': description,
      'location': location,
      'available': available,
      'bookingUrl': bookingUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Create a copy with updated fields
  RoomModel copyWith({
    String? name,
    String? slug,
    int? price,
    double? rating,
    int? reviews,
    List<String>? images,
    int? sqft,
    int? guests,
    String? bedType,
    String? viewType,
    List<String>? features,
    String? description,
    String? location,
    bool? available,
    String? bookingUrl,
    DateTime? updatedAt,
  }) {
    return RoomModel(
      id: id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      price: price ?? this.price,
      rating: rating ?? this.rating,
      reviews: reviews ?? this.reviews,
      images: images ?? this.images,
      sqft: sqft ?? this.sqft,
      guests: guests ?? this.guests,
      bedType: bedType ?? this.bedType,
      viewType: viewType ?? this.viewType,
      features: features ?? this.features,
      description: description ?? this.description,
      location: location ?? this.location,
      available: available ?? this.available,
      bookingUrl: bookingUrl ?? this.bookingUrl,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  /// Display-friendly price format
  String get priceDisplay {
    final formatted = price.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
    return 'From LKR $formatted/night';
  }

  /// Display-friendly size format
  String get sizeDisplay => '$sqft sq ft';

  // Helper to convert to UI Item
  // This helps bridge the gap between RoomModel and RoomItem used in UI
  // You might need to import RoomItem if it's in a different file or define a method there
}
