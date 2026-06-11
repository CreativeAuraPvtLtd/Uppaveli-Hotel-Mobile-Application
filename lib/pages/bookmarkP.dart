import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/theme_provider.dart';
import 'homeP.dart';
import 'activityDetailP.dart';
import 'spaServiceDetailP.dart';
import 'roomsearchP.dart';
import '../core/widgets/luxury_bottom_nav_bar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'loginP.dart';
import '../core/providers/favorites_provider.dart';
import '../core/models/favorites_model.dart';

class BookmarkPage extends ConsumerStatefulWidget {
  const BookmarkPage({super.key});

  @override
  ConsumerState<BookmarkPage> createState() => _BookmarkPageState();
}

class _BookmarkPageState extends ConsumerState<BookmarkPage> {
  bool get isGuest => FirebaseAuth.instance.currentUser == null;

  @override
  void initState() {
    super.initState();
  }

  void _removeBookmark(String itemId) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Bookmark?'),
        content: const Text(
            'Are you sure you want to remove this item from your bookmarks?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await ref.read(favoritesServiceProvider).removeFavorite(itemId);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Removed from bookmarks'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            },
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _clearAllBookmarks() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Bookmarks?'),
        content: const Text('This will remove all your saved items.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await ref.read(favoritesServiceProvider).clearAllFavorites();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('All bookmarks cleared'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            },
            child: const Text('Clear All', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isGuest) {
      return _buildGuestEncouragementScreen();
    }

    final favoritesAsync = ref.watch(favoritesListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'My Favorites',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.charcoal,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.charcoal),
        actions: [
          favoritesAsync.maybeWhen(
            data: (favorites) => favorites.isNotEmpty
                ? IconButton(
                    icon:
                        const Icon(Icons.delete_outline, color: AppColors.gold),
                    tooltip: 'Clear All',
                    onPressed: _clearAllBookmarks,
                  )
                : const SizedBox(),
            orElse: () => const SizedBox(),
          ),
        ],
      ),
      body: favoritesAsync.when(
        data: (favorites) {
          if (favorites.isEmpty) {
            return _buildEmptyState(context);
          }

          final roomFavorites =
              favorites.where((e) => e.type == FavoriteType.room).toList();
          final spaFavorites =
              favorites.where((e) => e.type == FavoriteType.spa).toList();
          final diningFavorites =
              favorites.where((e) => e.type == FavoriteType.dining).toList();
          final activityFavorites =
              favorites.where((e) => e.type == FavoriteType.activity).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (roomFavorites.isNotEmpty)
                  _buildSection(
                      context, 'Rooms', roomFavorites, FavoriteType.room),
                if (spaFavorites.isNotEmpty)
                  _buildSection(context, 'Spa & Wellness', spaFavorites,
                      FavoriteType.spa),
                if (diningFavorites.isNotEmpty)
                  _buildSection(
                      context, 'Dining', diningFavorites, FavoriteType.dining),
                if (activityFavorites.isNotEmpty)
                  _buildSection(context, 'Activities', activityFavorites,
                      FavoriteType.activity),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.gold)),
        error: (err, stack) {
          // If permission denied (common when rules aren't deployed yet), show empty state or helpful message
          if (err.toString().contains('permission-denied') ||
              err.toString().contains('failed-precondition')) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lock_outline, size: 60, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      'Set up Favorites',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 8),
                    // If it's failed-precondition, it's an index. If permission-denied, it's rules.
                    Text(
                      err.toString().contains('failed-precondition')
                          ? 'Database Index Missing (Check Debug Console)'
                          : 'Tap to initialize your favorites list.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
            );
          }
          return Center(child: Text('Error: $err'));
        },
      ),
      bottomNavigationBar: LuxuryBottomNavBar(
        activeIndex: 2,
      ),
    );
  }

  // ==================== SECTION BUILDER ====================
  Widget _buildSection(
    BuildContext context,
    String title,
    List<FavoriteItem> items,
    FavoriteType type,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getCategoryIcon(type),
                  size: 20,
                  color: AppColors.gold,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.charcoal,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${items.length}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.gold,
                  ),
                ),
              ),
            ],
          ),
        ),
        ...items.map((item) => _buildBookmarkCard(context, item, type)),
        const SizedBox(height: 8),
      ],
    );
  }

  IconData _getCategoryIcon(FavoriteType type) {
    switch (type) {
      case FavoriteType.room:
        return Icons.hotel_outlined;
      case FavoriteType.spa:
        return Icons.spa_outlined;
      case FavoriteType.dining:
        return Icons.restaurant_outlined;
      case FavoriteType.activity:
        return Icons.kayaking_outlined;
    }
  }

  // ==================== BOOKMARK CARD ====================
  Widget _buildBookmarkCard(
    BuildContext context,
    FavoriteItem item,
    FavoriteType type,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // Navigate to detail page based on category
            if (type == FavoriteType.room) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const RoomSearchPage(),
                ),
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Search for "${item.name}" to view details'),
                  duration: const Duration(seconds: 3),
                ),
              );
            } else if (type == FavoriteType.spa) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      SpaServiceDetailPage(serviceId: item.id),
                ),
              );
            } else if (type == FavoriteType.dining) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Dining detail page coming soon!')),
              );
            } else if (type == FavoriteType.activity) {
              // Assuming activity IDs are handled similarly or mapped if needed
              // For now, simpler direct navigation or message if ID mismatch is expected
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ActivityDetailPage(activityId: item.id),
                ),
              );
            }
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: item.imageUrl.startsWith('http')
                      ? CachedNetworkImage(
                          imageUrl: item.imageUrl,
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            width: 100,
                            height: 100,
                            color: Colors.grey[200],
                            child: const Center(
                              child: CircularProgressIndicator(
                                  color: AppColors.gold, strokeWidth: 2),
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                              width: 100, height: 100, color: Colors.grey[300]),
                        )
                      : Image.asset(
                          item.imageUrl.isNotEmpty
                              ? item.imageUrl
                              : 'assets/images/placeholder.png',
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                  width: 100,
                                  height: 100,
                                  color: Colors.grey[300]),
                        ),
                ),
                const SizedBox(width: 12),
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.charcoal,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      // Category-specific info
                      if (type == FavoriteType.room)
                        Text(
                          '${item.details['viewType'] ?? 'Room'} | ${item.details['size'] ?? ''}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textGray,
                          ),
                        )
                      else if (type == FavoriteType.spa)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item.details['duration'] ?? ''} min',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textGray,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      const SizedBox(height: 8),
                      // Price
                      Text(
                        type == FavoriteType.room
                            ? 'From USD ${item.price.toStringAsFixed(0)}/night'
                            : 'USD ${item.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.gold,
                        ),
                      ),
                    ],
                  ),
                ),
                // Bookmark icon
                IconButton(
                  icon: const Icon(Icons.favorite, color: Colors.red, size: 24),
                  onPressed: () => _removeBookmark(item.id),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==================== EMPTY STATE ====================
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.favorite_border,
              size: 80,
              color: Color(0xFFE0E0E0),
            ),
            const SizedBox(height: 24),
            const Text(
              'No Bookmarks Yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.charcoal,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Save your favorite rooms, spa services,\nand dining options here',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textGray,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const HomePage(
                      initialTabIndex: 1, // Navigate to Explore tab
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Start Exploring',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuestEncouragementScreen() {
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Transform.scale(
              scale: 1.2,
              child: Image.asset(
                'assets/572780923_17903751510279928_2708741254561909136_n.jpg',
                fit: BoxFit.cover,
              ),
            ),
          ),
          // Dark Overlay
          Positioned.fill(
            child: Container(
              color: Colors.black.withValues(alpha: 0.5),
            ),
          ),
          // Content
          SafeArea(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
              child: Column(
                children: [
                  const Spacer(flex: 2),

                  // Logo
                  Image.asset(
                    'assets/images/logo.png',
                    height: 100,
                    width: 100,
                    fit: BoxFit.contain,
                  ),

                  const SizedBox(height: 24),

                  // Title
                  const Text(
                    'Save Your\nFavorites',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.2,
                      letterSpacing: 0.5,
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Create an account to save your favorite rooms, spa services, and experiences to access them anytime.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.white70,
                      height: 1.5,
                    ),
                  ),

                  const Spacer(flex: 3),

                  // Sign In / Create Account Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginPage(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Sign In / Sign Up',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const LuxuryBottomNavBar(activeIndex: 2),
    );
  }
}
