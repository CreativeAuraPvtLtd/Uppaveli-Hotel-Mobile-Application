import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/user_provider.dart';
import '../core/providers/notification_provider.dart';
import '../core/widgets/notification_dropdown.dart';

import '../core/data/static_rooms.dart';
import '../core/providers/activity_provider.dart';
import '../core/providers/search_provider.dart';
import '../core/models/search_result_model.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'roomsearchP.dart';
import 'spaWellP.dart';
import 'webview_bookingP.dart';
import 'facilityDetailP.dart';
import 'activityDetailP.dart';
import 'allRoomsP.dart';
import 'allActivitiesP.dart';
import 'spaServiceDetailP.dart';
import '../core/widgets/luxury_bottom_nav_bar.dart';
import '../core/widgets/page_routes.dart';
import 'roomdetP.dart';
import 'beverage_menu_page.dart';
import 'spa_menu_page.dart';
import 'dining_menu_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({
    super.key,
    this.initialTabIndex = 0,
  });

  final int initialTabIndex;

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  late int _navIndex;

  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _debounce;
  final FocusNode _searchFocus = FocusNode();
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  DateTime? _lastPressedAt;
  final GlobalKey _notificationKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _navIndex = widget.initialTabIndex;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _searchFocus.dispose();
    _removeOverlay();
    super.dispose();
  }

  void _performSearch(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (query.trim().isNotEmpty) {
        ref.read(searchQueryProvider.notifier).state = query;
        _showOverlay();
      } else {
        _removeOverlay();
      }
    });
  }

  void _showOverlay() {
    _removeOverlay();
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _navigateToResult(SearchResult result) {
    _removeOverlay();
    _searchCtrl.clear();
    _searchFocus.unfocus();

    switch (result.type) {
      case SearchResultType.room:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const RoomSearchPage(),
          ),
        );
        break;
      case SearchResultType.spa:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SpaServiceDetailPage(serviceId: result.id),
          ),
        );
        break;
      case SearchResultType.activity:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ActivityDetailPage(activityId: result.id),
          ),
        );
        break;
    }
  }

  OverlayEntry _createOverlayEntry() {
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    return OverlayEntry(
      builder: (context) => Positioned(
        width: size.width - 40,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: const Offset(0, 60),
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              constraints: const BoxConstraints(maxHeight: 400),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Consumer(
                builder: (context, ref, _) {
                  final searchResults = ref.watch(searchResultsProvider);

                  return searchResults.when(
                    data: (results) {
                      if (results.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'No results found',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.black54),
                          ),
                        );
                      }

                      return ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shrinkWrap: true,
                        itemCount: results.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final result = results[index];
                          return ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: result.imageUrl.isNotEmpty
                                  ? Image.asset(
                                      result.imageUrl,
                                      width: 50,
                                      height: 50,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        width: 50,
                                        height: 50,
                                        color: Colors.grey[300],
                                        child: const Icon(
                                            Icons.image_not_supported),
                                      ),
                                    )
                                  : Container(
                                      width: 50,
                                      height: 50,
                                      color: Colors.grey[300],
                                      child: const Icon(Icons.image),
                                    ),
                            ),
                            title: Text(
                              result.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: Text(
                              '${result.typeLabel} • ${result.subtitle}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            onTap: () => _navigateToResult(result),
                          );
                        },
                      );
                    },
                    loading: () => const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.gold,
                        ),
                      ),
                    ),
                    error: (_, __) => const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Error loading results',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  final List<_FacilityItem> _roomTypes = const [
    _FacilityItem(
      title: 'Swimming Pool',
      icon: Icons.pool,
      facilityId: 'fac-001',
    ),
    _FacilityItem(
      title: 'GYM',
      icon: Icons.fitness_center,
      facilityId: 'fac-002',
    ),
    _FacilityItem(
      title: 'Pool Bar',
      icon: Icons.local_bar,
      facilityId: 'fac-003',
    ),
    _FacilityItem(
      title: 'Spa',
      icon: Icons.spa_outlined,
      onTapKey: _FacilityAction.spa,
    ),
    _FacilityItem(
      title: 'Vehicle Service',
      icon: Icons.directions_car,
      facilityId: 'fac-005',
    ),
  ];

  final List<_ExperienceItem> _fallbackExperiences = const [
    _ExperienceItem(
      title: 'Snorkeling at Pigeon\nIsland',
      tag: 'Snorkeling',
      activityId: 'snorkeling',
      imageUrl: 'assets/images/Popular/snokeling.jpg',
    ),
    _ExperienceItem(
      title: 'Cultural Tour –\nKoneswaram Temple',
      tag: 'Cultural Tour',
      activityId: 'cultural-tour',
      imageUrl: 'assets/images/Popular/cultural.png',
    ),
    _ExperienceItem(
      title: 'Whale Watching',
      tag: 'Adventure',
      activityId: 'whale-watching',
      imageUrl: 'assets/images/Popular/whale.png',
    ),
    _ExperienceItem(
      title: 'Sunset Beach BBQ',
      tag: 'Dining',
      activityId: 'sunset-bbq',
      imageUrl: 'assets/images/Popular/sunsetBeach.png',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final activitiesAsync = ref.watch(activityListProvider);

    final recommendations = StaticRoomsData.allRooms
        .take(5)
        .map((r) => _RecommendationItem(
              title: r.name,
              subtitle: r.subtitle,
              location: 'Uppuveli Beach',
              priceTag: 'View Details',
              imageUrl: r.images.isNotEmpty
                  ? r.images.first
                  : 'assets/images/placeholder.jpg',
              sourceRoom: r,
            ))
        .toList();

    final experiences = activitiesAsync.when(
      data: (activities) {
        if (activities.isEmpty) return _fallbackExperiences;
        return activities
            .take(8)
            .map((a) => _ExperienceItem(
                  title: a.name,
                  tag: a.category,
                  activityId: a.id,
                  imageUrl: a.imageUrl.isNotEmpty
                      ? a.imageUrl
                      : 'assets/images/Popular/snokeling.jpg',
                ))
            .toList();
      },
      loading: () => _fallbackExperiences,
      error: (_, __) => _fallbackExperiences,
    );

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;

        final now = DateTime.now();
        if (_lastPressedAt == null ||
            now.difference(_lastPressedAt!) > const Duration(seconds: 2)) {
          _lastPressedAt = now;
          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Press back again to exit',
                textAlign: TextAlign.center,
              ),
              backgroundColor: Colors.black.withOpacity(0.7),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              margin: const EdgeInsets.symmetric(horizontal: 50, vertical: 20),
              duration: const Duration(seconds: 2),
            ),
          );
        } else {
          await SystemChannels.platform.invokeMethod('SystemNavigator.pop');
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF9F8F3),
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: Stack(
            children: [
              SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                      child: _headerRow(),
                    ),

                    Expanded(
                      child: SingleChildScrollView(
                        child: Stack(
                          children: [
                            Positioned(
                              top: 250,
                              right: -40,
                              child: Opacity(
                                opacity: 0.8,
                                child: Image.asset(
                                  'assets/background1.png',
                                  width: 300,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _searchBar(),
                                  const SizedBox(height: 20),

                                  _checkInCard(),
                                  const SizedBox(height: 24),

                                  _sectionHeader(
                                    title: 'Hotel Facilities',
                                    actionText: 'See All',
                                    onAction: () {
                                      Navigator.push(
                                        context,
                                        SlidePageRoute(
                                            page: const SpaWellnessPage()),
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 12),
                                  _facilityRow(_roomTypes),
                                  const SizedBox(height: 24),

                                  _sectionHeader(
                                    title: 'Our Menus',
                                    actionText: '',
                                    onAction: () {},
                                  ),
                                  const SizedBox(height: 12),
                                  _buildMenuCards(),
                                  const SizedBox(height: 24),

                                  if (recommendations.isNotEmpty) ...[
                                    _sectionHeader(
                                      title: 'Available Rooms',
                                      actionText: 'View All',
                                      onAction: () {
                                        Navigator.push(
                                          context,
                                          SlidePageRoute(
                                            page: const AllRoomsPage(),
                                          ),
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 12),
                                    _recommendationRow(recommendations),
                                    const SizedBox(height: 24),
                                  ],

                                  _sectionHeader(
                                    title: 'Unforgettable Experiences',
                                    actionText: 'Explore',
                                    onAction: () {
                                      Navigator.push(
                                        context,
                                        SlidePageRoute(
                                          page: const AllActivitiesPage(),
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 12),
                                  _experienceGrid(experiences),
                                  const SizedBox(height: 24),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: LuxuryBottomNavBar(
          activeIndex: _navIndex,
        ),
      ),
    );
  }

  Widget _headerRow() {
    final displayName = ref.watch(userDisplayNameProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    return Row(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: AppColors.gold.withOpacity(0.1),
          child: const Icon(Icons.person_outline, color: AppColors.gold),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome!',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                displayName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
            ],
          ),
        ),
        Container(
          key: _notificationKey,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            children: [
              IconButton(
                onPressed: () =>
                    showNotificationDropdown(context, _notificationKey),
                icon: const Icon(Icons.notifications_outlined,
                    color: Colors.black87),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                style: IconButton.styleFrom(
                  padding: const EdgeInsets.all(8),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              if (unreadCount > 0)
                Positioned(
                  top: 4,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      unreadCount > 9 ? '9+' : '$unreadCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _searchBar() {
    return CompositedTransformTarget(
      link: _layerLink,
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 20,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.search, color: AppColors.gold),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _searchCtrl,
                focusNode: _searchFocus,
                autofocus: false,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: 'Search rooms, spa, activities...',
                  hintStyle: TextStyle(color: Colors.black38, fontSize: 14),
                  border: InputBorder.none,
                  isDense: true,
                ),
                onChanged: _performSearch,
              ),
            ),
            if (_searchCtrl.text.isNotEmpty)
              GestureDetector(
                onTap: () {
                  _searchCtrl.clear();
                  _removeOverlay();
                  ref.read(searchQueryProvider.notifier).state = '';
                },
                child: const Icon(Icons.close, size: 18, color: Colors.black45),
              ),
          ],
        ),
      ),
    );
  }

  Widget _checkInCard() {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: _goToBookingEngine,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF2C3E50), Color(0xFF000000)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(14),
                border:
                    Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
              ),
              child: const Icon(Icons.calendar_month_outlined,
                  color: AppColors.gold, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Book Your Stay',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Reserve your room online now',
                    style: TextStyle(
                        fontSize: 12, color: Colors.white70, height: 1.2),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.gold,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Book Now',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _goToBookingEngine() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const WebviewBookingPage(
          url: 'https://live.ipms247.com/booking/book-rooms-uppuvelibeachbydsk',
          title: 'Book Online',
        ),
      ),
    );
  }

  void _handleFacilityTap(_FacilityItem item) {
    if (item.facilityId != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FacilityDetailPage(facilityId: item.facilityId!),
        ),
      );
      return;
    }

    if (item.onTapKey == _FacilityAction.spa) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SpaWellnessPage()),
      );
      return;
    }
  }

  Widget _sectionHeader({
    required String title,
    required String actionText,
    required VoidCallback onAction,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.gold,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _facilityRow(List<_FacilityItem> items) {
    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final item = items[index];
          return _FacilityCard(
            title: item.title,
            icon: item.icon,
            onTap: () => _handleFacilityTap(item),
          );
        },
      ),
    );
  }

  Widget _buildMenuCards() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BeverageMenuPage()),
                ),
                child: Container(
                  height: 160,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF2C3E50), Color(0xFF4CA1AF)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      Positioned(
                        right: -10,
                        bottom: -10,
                        child: Icon(
                          Icons.local_bar,
                          size: 80,
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.wine_bar,
                                  size: 36, color: Colors.white),
                              SizedBox(height: 12),
                              Text(
                                'Beverages',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Spirits & Cocktails',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 12, color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SpaMenuPage()),
                ),
                child: Container(
                  height: 160,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF6D563D), Color(0xFF8B7355)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      Positioned(
                        right: -10,
                        bottom: -10,
                        child: Icon(
                          Icons.spa,
                          size: 80,
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.menu_book,
                                  size: 36, color: Colors.white),
                              SizedBox(height: 12),
                              Text(
                                'Spa Menu',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Treatments & Prices',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 12, color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DiningMenuPage()),
          ),
          child: Container(
            height: 100,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF1A1A2E),
                  Color(0xFF16213E),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  right: 20,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: Icon(
                      Icons.restaurant_menu,
                      size: 80,
                      color: AppColors.gold.withOpacity(0.1),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.gold.withOpacity(0.3),
                          ),
                        ),
                        child: const Icon(
                          Icons.room_service,
                          size: 28,
                          color: AppColors.gold,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'In-Room Dining',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Fine Cuisine & Local Delicacies',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: AppColors.gold.withOpacity(0.7),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _recommendationRow(List<_RecommendationItem> items) {
    return SizedBox(
      height: 260,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) =>
            _RecommendationCard(item: items[index]),
      ),
    );
  }

  Widget _experienceGrid(List<_ExperienceItem> experiences) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: experiences.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.05,
      ),
      itemBuilder: (context, index) =>
          _ExperienceCard(item: experiences[index]),
    );
  }
}

enum _FacilityAction { spa }

class _FacilityItem {
  final String title;
  final IconData icon;
  final _FacilityAction? onTapKey;
  final String? facilityId;

  const _FacilityItem({
    required this.title,
    required this.icon,
    this.onTapKey,
    this.facilityId,
  });
}

class _RecommendationItem {
  final String title;
  final String subtitle;
  final String location;
  final String priceTag;
  final String imageUrl;

  final StaticRoom? sourceRoom;

  const _RecommendationItem({
    required this.title,
    required this.subtitle,
    required this.location,
    required this.priceTag,
    required this.imageUrl,
    this.sourceRoom,
  });
}

class _ExperienceItem {
  final String title;
  final String tag;
  final String activityId;
  final String imageUrl;
  const _ExperienceItem({
    required this.title,
    required this.tag,
    required this.activityId,
    required this.imageUrl,
  });
}

class _FacilityCard extends StatelessWidget {
  const _FacilityCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        width: 92,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.gold,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({required this.item});

  final _RecommendationItem item;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        if (item.sourceRoom != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RoomDetailsPage(
                staticRoom: item.sourceRoom,
              ),
            ),
          );
        }
      },
      child: Container(
        width: 260,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(16)),
                  child: Image.asset(
                    item.imageUrl,
                    width: double.infinity,
                    height: 150,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 150,
                        color: const Color(0xFFF5F5F5),
                        child: const Icon(Icons.image_not_supported_outlined,
                            color: Color(0xFFE0E0E0)),
                      );
                    },
                  ),
                ),
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      item.priceTag,
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.subtitle,
                      style: const TextStyle(
                          fontSize: 12, color: Colors.black54, height: 1.2),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 15, color: AppColors.gold),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.location,
                            style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.gold,
                                fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExperienceCard extends StatelessWidget {
  const _ExperienceCard({required this.item});
  final _ExperienceItem item;

  @override
  Widget build(BuildContext context) {
    final imageUrl = item.imageUrl;
    final title = item.title;
    final tag = item.tag;
    final activityId = item.activityId;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ActivityDetailPage(activityId: activityId),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Builder(
                builder: (context) {
                  if (imageUrl.startsWith('http://') ||
                      imageUrl.startsWith('https://')) {
                    return Image.network(
                      imageUrl,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: Colors.grey[900],
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.gold,
                              strokeWidth: 2,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.black,
                          child: const Center(
                            child:
                                Icon(Icons.image, color: Colors.grey, size: 40),
                          ),
                        );
                      },
                    );
                  }

                  try {
                    return Image.asset(
                      imageUrl,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.black,
                          child: const Center(
                            child:
                                Icon(Icons.image, color: Colors.grey, size: 40),
                          ),
                        );
                      },
                    );
                  } catch (_) {
                    return Container(
                      color: Colors.black,
                      child: const Center(
                        child: Icon(Icons.image, color: Colors.grey, size: 40),
                      ),
                    );
                  }
                },
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  tag,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.gold,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
