import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/menu_service.dart';
import '../models/menu_item_model.dart';

final menuServiceProvider = Provider<MenuService>((ref) {
  return MenuService();
});

final menuListProvider = StreamProvider<List<MenuItemModel>>((ref) {
  final service = ref.watch(menuServiceProvider);
  return service.getMenuItemsStream();
});

final menuCategoriesProvider = Provider<List<String>>((ref) {
  final menuAsync = ref.watch(menuListProvider);
  return menuAsync.when(
    data: (items) {
      // Extract unique categories and sort them
      final categories = items.map((item) => item.category).toSet().toList();
      categories.sort();
      return categories;
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// Helper to filter items by category (if needed by UI within the same list)
final menuItemsByCategoryProvider =
    Provider.family<List<MenuItemModel>, String>((ref, category) {
  final menuAsync = ref.watch(menuListProvider);
  return menuAsync.when(
    data: (items) => items.where((item) => item.category == category).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});
