import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/theme_provider.dart';
import '../core/data/static_rooms.dart';
import '../core/providers/favorites_provider.dart';
import '../core/models/favorites_model.dart';
import '../core/providers/auth_provider.dart';
import 'loginP.dart';
import 'webview_bookingP.dart';

class RoomDetailsPage extends ConsumerStatefulWidget {
  const RoomDetailsPage({
    super.key,
    this.staticRoom,
    this.roomId,
  }) : assert(staticRoom != null || roomId != null,
            'Either staticRoom or roomId must be provided');

  final StaticRoom? staticRoom;
  final String? roomId;

  @override
  ConsumerState<RoomDetailsPage> createState() => _RoomDetailsPageState();
}

class _RoomDetailsPageState extends ConsumerState<RoomDetailsPage> {
  late final StaticRoom room;

  @override
  void initState() {
    super.initState();
    // Get room safely: use staticRoom if provided, otherwise lookup by ID
    StaticRoom? foundRoom;
    
    if (widget.staticRoom != null) {
      foundRoom = widget.staticRoom;
    } else if (widget.roomId != null) {
      foundRoom = StaticRoomsData.getRoomById(widget.roomId!);
    }
    
    // Use found room or first available room as fallback
    room = foundRoom ?? (StaticRoomsData.allRooms.isNotEmpty 
        ? StaticRoomsData.allRooms.first 
        : throw StateError('No rooms available'));
  }

  void _handleBookNow() {
    final user = ref.read(authStateProvider).value;

    if (user == null) {
      // Show login required dialog
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Sign In Required'),
          content: const Text('Please sign in to book a room.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                );
              },
              child: const Text('Sign In',
                  style: TextStyle(color: AppColors.gold)),
            ),
          ],
        ),
      );
      return;
    }

    // Navigate to booking engine in webview (same as homepage)
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const WebviewBookingPage(
          url: 'https://live.ipms247.com/booking/book-rooms-uppuvelibeachbydsk',
          title: 'Book Online',
        ),
      ),
    );
  }

  void _toggleFavorite(bool isFavorite) async {
    final user = ref.read(authStateProvider).value;

    if (user == null) {
      // Prompt guest to login
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Sign In Required'),
          content: const Text('Please sign in to save favorites.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                );
              },
              child: const Text('Sign In'),
            ),
          ],
        ),
      );
      return;
    }

    try {
      if (isFavorite) {
        await ref.read(favoritesServiceProvider).removeFavorite(room.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Removed from favorites')),
          );
        }
      } else {
        final favoriteItem = FavoriteItem(
          id: room.id,
          type: FavoriteType.room,
          name: room.name,
          imageUrl: room.images.isNotEmpty ? room.images.first : '',
          price: room.price,
          addedAt: DateTime.now(),
          details: {
            'viewType': room.subtitle,
            'size': room.highlights.firstWhere(
                (h) => h.contains('ft') || h.contains('m²'),
                orElse: () => ''),
          },
        );
        await ref.read(favoritesServiceProvider).addFavorite(favoriteItem);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Added to favorites')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        String msg = 'Error updating favorite';
        if (e.toString().contains('permission-denied')) {
          msg = 'Unable to save favorite. Security rules need update.';
        } else if (e.toString().contains('failed-precondition')) {
          msg = 'Database index missing. Check debug console.';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch the individual favorite status
    final isFavoriteAsync = ref.watch(isFavoriteProvider(room.id));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Image Gallery App Bar
          SliverAppBar(
            expandedHeight: 350,
            pinned: true,
            backgroundColor: AppColors.gold,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child:
                    const Icon(Icons.arrow_back, color: Colors.white, size: 20),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              // Favorite Button
              Container(
                margin: const EdgeInsets.only(right: 16),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: isFavoriteAsync.when(
                  data: (isFav) => IconButton(
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? Colors.red : Colors.white,
                      size: 24,
                    ),
                    onPressed: () => _toggleFavorite(isFav),
                  ),
                  loading: () => const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                  error: (_, __) => IconButton(
                    icon: const Icon(Icons.error_outline, color: Colors.white),
                    onPressed: () {},
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  PageView.builder(
                    itemCount: room.images.length,
                    itemBuilder: (context, index) {
                      return Image.asset(
                        room.images[index],
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],
                            child: const Icon(Icons.hotel,
                                size: 80, color: Colors.grey),
                          );
                        },
                      );
                    },
                  ),
                  // Gradient overlay
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.7),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Room name overlay
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          room.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          room.subtitle,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),

                // Description Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'About This Room',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.charcoal,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        room.description,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.6,
                          color: AppColors.textGray,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Room Highlights
                if (room.highlights.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const Text(
                      'Room Highlights',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.charcoal,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: room.highlights
                          .map((highlight) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      margin: const EdgeInsets.only(top: 8),
                                      decoration: const BoxDecoration(
                                        color: AppColors.gold,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        highlight,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          height: 1.5,
                                          color: AppColors.charcoal,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],

                if (room.amenities.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const Text(
                      'Amenities',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.charcoal,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: GridView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 3.5,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: room.amenities.length,
                      itemBuilder: (context, index) {
                        final amenity = room.amenities[index];
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.gold.withValues(alpha: 0.15),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.02),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _getAmenityIcon(amenity),
                                size: 20,
                                color: AppColors.gold,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  amenity,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.charcoal,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ],
            ),
          ),
        ],
      ),

      // Bottom Book Now Button
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: _handleBookNow,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text(
                    'Book Now',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward, size: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _getAmenityIcon(String amenity) {
    final lower = amenity.toLowerCase();
    if (lower.contains('wifi') || lower.contains('internet')) {
      return Icons.wifi;
    } else if (lower.contains('tv')) {
      return Icons.tv;
    } else if (lower.contains('pool')) {
      return Icons.pool;
    } else if (lower.contains('air') || lower.contains('conditioner')) {
      return Icons.ac_unit;
    } else if (lower.contains('water')) {
      return Icons.water_drop;
    } else if (lower.contains('hair')) {
      return Icons.dry;
    } else if (lower.contains('safe')) {
      return Icons.lock;
    } else if (lower.contains('minibar')) {
      return Icons.restaurant;
    } else if (lower.contains('tea') || lower.contains('coffee')) {
      return Icons.coffee;
    } else if (lower.contains('housekeeping')) {
      return Icons.cleaning_services;
    } else if (lower.contains('telephone')) {
      return Icons.phone;
    } else if (lower.contains('shower')) {
      return Icons.shower;
    } else if (lower.contains('toiletries')) {
      return Icons.soap;
    } else {
      return Icons.check_circle;
    }
  }
}
