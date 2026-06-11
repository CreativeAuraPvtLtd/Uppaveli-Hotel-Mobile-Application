import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/spa_provider.dart';
import '../core/models/spa_model.dart';
import '../core/widgets/premium_service_card.dart';
import '../core/widgets/luxury_bottom_nav_bar.dart';
import 'spaServiceDetailP.dart';
import '../core/data/static_spa.dart';

class SpaWellnessPage extends ConsumerStatefulWidget {
  const SpaWellnessPage({super.key});

  @override
  ConsumerState<SpaWellnessPage> createState() => _SpaWellnessPageState();
}

class _SpaWellnessPageState extends ConsumerState<SpaWellnessPage>
    with TickerProviderStateMixin {
  late final TabController _tabController;
  late final AnimationController _fadeController;

  final List<String> _tabs = [
    'All',
    'Head & Shoulders',
    'Body Wrap',
    'Skin Care',
    'Foot Care',
    'Full Body',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeController.forward();

    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        _fadeController.reset();
        _fadeController.forward();
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'All':
        return Icons.grid_view_rounded;
      case 'Full Body':
        return Icons.accessibility_new_rounded;
      case 'Head & Shoulders':
        return Icons.spa_rounded;
      case 'Body Wrap':
        return Icons.all_inclusive_rounded;
      case 'Polish':
        return Icons.clean_hands_rounded;
      case 'Skin Care':
        return Icons.face_retouching_natural_rounded;
      case 'Foot Care':
        return Icons.directions_walk_rounded;
      default:
        return Icons.spa_rounded;
    }
  }

  List<SpaModel> _getFilteredServices(List<SpaModel> allServices) {
    final tabName = _tabs[_tabController.index];

    if (tabName == 'All') return allServices;

    return allServices.where((s) {
      final category = s.category.toLowerCase();

      if (tabName == 'Full Body' && category.contains('full body')) return true;
      if (tabName == 'Head & Shoulders' &&
          (category.contains('head') ||
              category.contains('neck') ||
              category.contains('shoulder'))) return true;
      if (tabName == 'Body Wrap' && category.contains('wrap')) return true;
      if (tabName == 'Skin Care' &&
          (category.contains('skin') ||
              category.contains('facial') ||
              category.contains('thendral') ||
              category.contains('glow'))) return true;
      if (tabName == 'Foot Care' &&
          (category.contains('foot') ||
              category.contains('feet') ||
              category.contains('calm'))) return true;

      return false;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final spaAsyncValue = ref.watch(spaListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            backgroundColor: AppColors.gold,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.gold,
                      AppColors.gold.withValues(alpha: 0.8),
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Opacity(
                        opacity: 0.1,
                        child: Image.asset(
                          'assets/images/spa-pattern.png',
                          repeat: ImageRepeat.repeat,
                          errorBuilder: (context, error, stackTrace) =>
                              const SizedBox(),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 60,
                      bottom: 70,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Spa & Wellness',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Rejuvenate your mind, body & soul',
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
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.maybePop(context),
            ),
          ),

          SliverPersistentHeader(
            pinned: true,
            delegate: _SliverTabBarDelegate(
              TabBar(
                controller: _tabController,
                isScrollable: true,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                indicatorSize: TabBarIndicatorSize.label,
                indicator: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.gold, AppColors.goldDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.gold.withValues(alpha: 0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                labelColor: Colors.white,
                unselectedLabelColor: AppColors.textGray,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  letterSpacing: 0.3,
                  fontFamily: 'Outfit',
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  fontFamily: 'Outfit',
                ),
                dividerColor: Colors.transparent,
                tabAlignment: TabAlignment.start,
                tabs: _tabs.map((t) {
                  final isSelected = _tabs.indexOf(t) == _tabController.index;
                  return Tab(
                    height: 44,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getCategoryIcon(t),
                            size: 20,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textGray.withValues(alpha: 0.7),
                          ),
                          const SizedBox(width: 8),
                          Text(t),
                        ],
                      ),
                    ),
                  );
                }).toList(),
                onTap: (_) => setState(() {}),
              ),
            ),
          ),

          spaAsyncValue.when(
            data: (services) {
              final effectiveServices =
                  services.isEmpty ? StaticSpaData.allServices : services;
              final filtered = _getFilteredServices(effectiveServices);

              if (filtered.isEmpty) {
                return SliverToBoxAdapter(child: _buildEmptyState());
              }

              return _buildServiceList(filtered);
            },
            loading: () => _buildLoadingSliver(),
            error: (err, stack) {
              final filtered = _getFilteredServices(StaticSpaData.allServices);
              if (filtered.isEmpty) {
                return SliverToBoxAdapter(child: _buildEmptyState());
              }
              return _buildServiceList(filtered);
            },
          ),
        ],
      ),
      bottomNavigationBar: const LuxuryBottomNavBar(activeIndex: 1),
    );
  }

  Widget _buildServiceList(List<SpaModel> services) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final service = services[index];
          final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(
              parent: _fadeController,
              curve: Interval(
                index * 0.1,
                1.0,
                curve: Curves.easeOut,
              ),
            ),
          );

          return Padding(
            padding: EdgeInsets.only(
              top: 20,
              bottom: index == services.length - 1 ? 100 : 0,
            ),
            child: PremiumServiceCard(
              imageUrl: service.imageUrl,
              name: service.name,
              duration: service.duration,
              price: service.price.toStringAsFixed(0),
              priceUnit: service.priceUnit,
              rating: service.rating > 0 ? service.rating : 4.8,
              showPopularBadge: service.rating >= 4.8 || index == 0,
              buttonText: 'View Details',
              animation: animation,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SpaServiceDetailPage(service: service),
                  ),
                );
              },
            ),
          );
        },
        childCount: services.length,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      height: 400,
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.gold.withValues(alpha: 0.1),
                  AppColors.gold.withValues(alpha: 0.05),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.spa_outlined,
              size: 64,
              color: AppColors.gold.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Coming Soon',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'New services in this category\nwill be available shortly',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textGray,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingSliver() {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            height: 280,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: CircularProgressIndicator(
                color: AppColors.gold.withValues(alpha: 0.5),
              ),
            ),
          );
        },
        childCount: 3,
      ),
    );
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverTabBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height + 8;
  @override
  double get maxExtent => _tabBar.preferredSize.height + 8;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      height: maxExtent,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(child: _tabBar),
    );
  }

  @override
  bool shouldRebuild(_SliverTabBarDelegate oldDelegate) {
    return _tabBar != oldDelegate._tabBar;
  }
}
