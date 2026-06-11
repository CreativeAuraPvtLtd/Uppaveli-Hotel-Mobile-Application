import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/theme_provider.dart';
import '../core/data/static_rooms.dart';
import '../core/providers/activity_provider.dart';
import '../core/providers/spa_provider.dart';
import '../core/providers/restaurant_provider.dart';
import '../core/widgets/service_card_widget.dart';
import '../core/widgets/page_routes.dart';
import 'roomdetP.dart';
import 'activityDetailP.dart';
import 'spaServiceDetailP.dart';
import 'restaurantDetailP.dart';

class GlobalSearchPage extends ConsumerStatefulWidget {
  const GlobalSearchPage({super.key});

  @override
  ConsumerState<GlobalSearchPage> createState() => _GlobalSearchPageState();
}

class _GlobalSearchPageState extends ConsumerState<GlobalSearchPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {
      _query = value.trim().toLowerCase();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TextField(
                        controller: _searchCtrl,
                        focusNode: _focusNode,
                        onChanged: _onSearchChanged,
                        decoration: const InputDecoration(
                          hintText: 'Search rooms, dining, spa...',
                          border: InputBorder.none,
                          icon: Icon(Icons.search, color: AppColors.gold),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: _query.isEmpty
                  ? _buildEmptyState()
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildRoomResults(),
                          _buildDiningResults(),
                          _buildSpaResults(),
                          _buildActivityResults(),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.manage_search, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'Explore Uppuveli',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[400],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Type to search across all our services',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: AppColors.gold,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.charcoal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomResults() {
    final rooms = StaticRoomsData.allRooms;
    final matches = rooms
        .where((r) =>
            r.name.toLowerCase().contains(_query) ||
            r.description.toLowerCase().contains(_query))
        .toList();

    if (matches.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Rooms'),
        ...matches.map((room) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    SlidePageRoute(
                      page: RoomDetailsPage(
                        staticRoom: room,
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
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
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          room.images.first,
                          width: 80,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 80,
                            height: 60,
                            color: Colors.grey[200],
                            child: const Icon(Icons.hotel, color: Colors.grey),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              room.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.charcoal,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              room.subtitle,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios,
                          size: 16, color: AppColors.gold),
                    ],
                  ),
                ),
              ),
            )),
      ],
    );
  }

  Widget _buildDiningResults() {
    final diningAsync = ref.watch(restaurantListProvider);
    return diningAsync.when(
      data: (restaurants) {
        final matches = restaurants
            .where((r) =>
                r.name.toLowerCase().contains(_query) ||
                r.description.toLowerCase().contains(_query))
            .toList();

        if (matches.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Dining'),
            ...matches.map((rest) => GestureDetector(
                  onTap: () {
                    Navigator.push(
                        context,
                        SlidePageRoute(
                            page: RestaurantDetailPage(restaurantId: rest.id)));
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 2))
                      ],
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: CachedNetworkImage(
                              imageUrl: rest.imageUrl,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                  color: Colors.grey[200],
                                  width: 60,
                                  height: 60),
                              errorWidget: (_, __, ___) => Container(
                                  color: Colors.grey[200],
                                  width: 60,
                                  height: 60,
                                  child: const Icon(Icons.restaurant))),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(rest.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16)),
                              const SizedBox(height: 4),
                              Text(rest.cuisine,
                                  style: const TextStyle(
                                      color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios,
                            size: 14, color: Colors.grey),
                      ],
                    ),
                  ),
                )),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (e, s) {
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildSpaResults() {
    final spaAsync = ref.watch(spaListProvider);
    return spaAsync.when(
      data: (services) {
        final matches = services
            .where((s) =>
                s.name.toLowerCase().contains(_query) ||
                s.description.toLowerCase().contains(_query))
            .toList();

        if (matches.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Spa & Wellness'),
            ...matches.map((service) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ServiceCardWidget(
                    name: service.name,
                    imageUrl: service.imageUrl,
                    price: service.price.toInt().toString(),
                    priceUnit: service.priceUnit,
                    duration: service.duration,
                    onTap: () {
                      Navigator.push(
                          context,
                          SlidePageRoute(
                              page:
                                  SpaServiceDetailPage(serviceId: service.id)));
                    },
                  ),
                )),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (e, s) {
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildActivityResults() {
    final activityAsync = ref.watch(activityListProvider);
    return activityAsync.when(
      data: (activities) {
        final matches = activities
            .where((a) =>
                a.name.toLowerCase().contains(_query) ||
                a.description.toLowerCase().contains(_query))
            .toList();

        if (matches.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Experiences'),
            ...matches.map((activity) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ServiceCardWidget(
                    name: activity.name,
                    imageUrl: activity.imageUrl,
                    price: activity.price.toInt().toString(),
                    priceUnit: activity.priceUnit,
                    duration: activity.duration,
                    onTap: () {
                      Navigator.push(
                          context,
                          SlidePageRoute(
                              page:
                                  ActivityDetailPage(activityId: activity.id)));
                    },
                  ),
                )),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (e, s) {
        return const SizedBox.shrink();
      },
    );
  }
}
