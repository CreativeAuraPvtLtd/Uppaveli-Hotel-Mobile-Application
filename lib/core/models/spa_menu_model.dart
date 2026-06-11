/// Model classes for parsing spa_menu_data.json

class SpaMenu {
  final String spaName;
  final List<SpaMenuCategory> categories;
  final String note;
  final SpaMenuContact contact;

  SpaMenu({
    required this.spaName,
    required this.categories,
    required this.note,
    required this.contact,
  });

  factory SpaMenu.fromJson(Map<String, dynamic> json) {
    return SpaMenu(
      spaName: json['spa_name'] as String? ?? '',
      categories: (json['categories'] as List)
          .map((e) => SpaMenuCategory.fromJson(e))
          .toList(),
      note: json['note'] as String? ?? '',
      contact: SpaMenuContact.fromJson(json['contact'] ?? {}),
    );
  }
}

class SpaMenuCategory {
  final int id;
  final String categoryName;
  final List<SpaMenuService> services;

  SpaMenuCategory({
    required this.id,
    required this.categoryName,
    required this.services,
  });

  factory SpaMenuCategory.fromJson(Map<String, dynamic> json) {
    return SpaMenuCategory(
      id: json['id'] as int,
      categoryName: json['category_name'] as String,
      services: (json['services'] as List)
          .map((e) => SpaMenuService.fromJson(e))
          .toList(),
    );
  }
}

class SpaMenuService {
  final String serviceId;
  final String name;
  final String subtitle;
  final String description;
  final List<SpaMenuPricing> pricing;

  SpaMenuService({
    required this.serviceId,
    required this.name,
    required this.subtitle,
    required this.description,
    required this.pricing,
  });

  factory SpaMenuService.fromJson(Map<String, dynamic> json) {
    return SpaMenuService(
      serviceId: json['service_id'] as String,
      name: json['name'] as String,
      subtitle: json['subtitle'] as String? ?? '',
      description: json['description'] as String? ?? '',
      pricing: (json['pricing'] as List)
          .map((e) => SpaMenuPricing.fromJson(e))
          .toList(),
    );
  }
}

class SpaMenuPricing {
  final String duration;
  final double price;
  final String currency;

  SpaMenuPricing({
    required this.duration,
    required this.price,
    required this.currency,
  });

  factory SpaMenuPricing.fromJson(Map<String, dynamic> json) {
    return SpaMenuPricing(
      duration: json['duration'] as String,
      price: (json['price'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'USD',
    );
  }
}

class SpaMenuContact {
  final String website;
  final String instagram;

  SpaMenuContact({
    this.website = '',
    this.instagram = '',
  });

  factory SpaMenuContact.fromJson(Map<String, dynamic> json) {
    return SpaMenuContact(
      website: json['website'] as String? ?? '',
      instagram: json['instagram'] as String? ?? '',
    );
  }
}
