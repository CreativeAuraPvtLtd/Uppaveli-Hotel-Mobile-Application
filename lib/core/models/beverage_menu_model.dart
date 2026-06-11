class BeverageMenu {
  final List<BeverageCategory> categories;
  final String note;

  BeverageMenu({
    required this.categories,
    required this.note,
  });

  factory BeverageMenu.fromJson(Map<String, dynamic> json) {
    return BeverageMenu(
      categories: (json['categories'] as List)
          .map((e) => BeverageCategory.fromJson(e))
          .toList(),
      note: json['note'] as String? ?? '',
    );
  }
}

class BeverageCategory {
  final int id;
  final String title;
  final String? servingSize;
  final List<BeverageItem>? items;
  final List<BeverageSubcategory>? subcategories;

  BeverageCategory({
    required this.id,
    required this.title,
    this.servingSize,
    this.items,
    this.subcategories,
  });

  factory BeverageCategory.fromJson(Map<String, dynamic> json) {
    return BeverageCategory(
      id: json['id'] as int,
      title: json['title'] as String,
      servingSize: json['serving_size'] as String?,
      items: json['items'] != null
          ? (json['items'] as List)
              .map((e) => BeverageItem.fromJson(e))
              .toList()
          : null,
      subcategories: json['subcategories'] != null
          ? (json['subcategories'] as List)
              .map((e) => BeverageSubcategory.fromJson(e))
              .toList()
          : null,
    );
  }
}

class BeverageSubcategory {
  final String name;
  final List<BeverageItem> items;

  BeverageSubcategory({
    required this.name,
    required this.items,
  });

  factory BeverageSubcategory.fromJson(Map<String, dynamic> json) {
    return BeverageSubcategory(
      name: json['name'] as String,
      items:
          (json['items'] as List).map((e) => BeverageItem.fromJson(e)).toList(),
    );
  }
}

class BeverageItem {
  final String name;
  final double price;
  final String? ingredients;

  BeverageItem({
    required this.name,
    required this.price,
    this.ingredients,
  });

  factory BeverageItem.fromJson(Map<String, dynamic> json) {
    return BeverageItem(
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      ingredients: json['ingredients'] as String?,
    );
  }
}
