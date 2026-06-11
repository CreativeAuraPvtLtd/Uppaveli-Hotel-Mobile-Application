/// Model classes for parsing the In-Room Dining menu JSON data
class DiningMenu {
  final String restaurant;
  final String menuType;
  final String currency;
  final int serviceCharge;
  final String notes;
  final String additionalInfo;
  final List<DiningCategory> categories;

  DiningMenu({
    required this.restaurant,
    required this.menuType,
    required this.currency,
    required this.serviceCharge,
    required this.notes,
    required this.additionalInfo,
    required this.categories,
  });

  factory DiningMenu.fromJson(Map<String, dynamic> json) {
    return DiningMenu(
      restaurant: json['restaurant'] as String? ?? 'Uppuveli',
      menuType: json['menu_type'] as String? ?? 'In-Room Dining Menu',
      currency: json['currency'] as String? ?? 'LKR',
      serviceCharge: json['service_charge'] as int? ?? 10,
      notes: json['notes'] as String? ?? '',
      additionalInfo: json['additional_info'] as String? ?? '',
      categories: (json['categories'] as List<dynamic>?)
              ?.map((e) => DiningCategory.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class DiningCategory {
  final String category;
  final List<DiningItem> items;

  DiningCategory({
    required this.category,
    required this.items,
  });

  factory DiningCategory.fromJson(Map<String, dynamic> json) {
    return DiningCategory(
      category: json['category'] as String? ?? '',
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => DiningItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class DiningItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final String? dietary;

  DiningItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.dietary,
  });

  factory DiningItem.fromJson(Map<String, dynamic> json) {
    return DiningItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      dietary: json['dietary'] as String?,
    );
  }
}
