import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/menu_provider.dart';
import '../core/models/menu_item_model.dart';

class RoomServicePage extends ConsumerWidget {
  const RoomServicePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menuAsync = ref.watch(menuListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: menuAsync.when(
        data: (menuItems) {
          if (menuItems.isEmpty) {
            return _buildEmptyState(context);
          }
          return _RoomServiceContent(allMenuItems: menuItems);
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.gold),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error loading menu: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(menuListProvider),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Room Service Menu',
          style: TextStyle(
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
        ),
        backgroundColor: AppColors.gold,
        elevation: 0,
      ),
      body: const Center(child: Text("No menu items available.")),
    );
  }
}

class _RoomServiceContent extends StatefulWidget {
  final List<MenuItemModel> allMenuItems;

  const _RoomServiceContent({required this.allMenuItems});

  @override
  State<_RoomServiceContent> createState() => _RoomServiceContentState();
}

class _RoomServiceContentState extends State<_RoomServiceContent>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late List<String> _categories;
  late Map<String, List<MenuItemModel>> _groupedMenu;

  @override
  void initState() {
    super.initState();
    _processData();
    _tabController = TabController(length: _categories.length, vsync: this);
  }

  void _processData() {
    // Extract unique categories and group items
    _categories = widget.allMenuItems.map((e) => e.category).toSet().toList();
    _categories.sort(); // Create a consistent order

    _groupedMenu = {};
    for (var cat in _categories) {
      _groupedMenu[cat] =
          widget.allMenuItems.where((e) => e.category == cat).toList();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Room Service Menu',
          style: TextStyle(
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
        ),
        backgroundColor: AppColors.gold,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: _categories.map((cat) => Tab(text: cat)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children:
            _categories.map((category) => _buildMenuGrid(category)).toList(),
      ),
    );
  }

  Widget _buildMenuGrid(String category) {
    // Fetch directly from our grouped map
    final items = _groupedMenu[category] ?? [];

    if (items.isEmpty) {
      return const Center(
        child: Text('No items available',
            style: TextStyle(color: AppColors.textGray)),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) => _buildMenuItemCard(items[index]),
    );
  }

  Widget _buildMenuItemCard(MenuItemModel item) {
    final price = item.price;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
            child: Image.asset(
              item.imageUrl.isNotEmpty
                  ? item.imageUrl
                  : 'assets/images/placeholder.png',
              height: 120,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 120,
                  color: Colors.grey[300],
                  child: const Icon(Icons.image, color: Colors.grey),
                );
              },
            ),
          ),
          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.charcoal,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textGray,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Spacer(),
                  Text(
                    'LKR ${price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.gold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
