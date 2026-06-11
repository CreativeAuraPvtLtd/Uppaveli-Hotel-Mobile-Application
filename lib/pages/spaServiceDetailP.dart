import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers/theme_provider.dart';
import '../core/models/spa_model.dart';
import '../core/providers/spa_provider.dart';
import '../core/providers/favorites_provider.dart';
import '../core/models/favorites_model.dart';
import '../core/providers/auth_provider.dart';
import 'spabookP.dart';
import 'homeP.dart';
import 'loginP.dart';

class SpaServiceDetailPage extends ConsumerWidget {
  final SpaModel? service;
  final String? serviceId;

  const SpaServiceDetailPage({
    super.key,
    this.service,
    this.serviceId,
  }) : assert(service != null || serviceId != null,
            'Either service or serviceId must be provided');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (service != null) {
      return _SpaContent(service: service!);
    }

    // Fetch from provider if only ID is provided
    final spaListAsync = ref.watch(spaListProvider);

    return spaListAsync.when(
      data: (services) {
        try {
          final foundService = services.firstWhere((s) => s.id == serviceId);
          return _SpaContent(service: foundService);
        } catch (_) {
          return Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: const Center(child: Text('Service not found')),
          );
        }
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.gold)),
      ),
      error: (err, stack) => Scaffold(
        body: Center(child: Text('Error: $err')),
      ),
    );
  }
}

class _SpaContent extends ConsumerWidget {
  final SpaModel service;

  const _SpaContent({required this.service});

  void _toggleFavorite(
      BuildContext context, WidgetRef ref, bool isFavorite) async {
    final user = ref.read(authStateProvider).value;

    if (user == null) {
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
        await ref.read(favoritesServiceProvider).removeFavorite(service.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Removed from favorites')),
          );
        }
      } else {
        final favoriteItem = FavoriteItem(
          id: service.id,
          type: FavoriteType.spa,
          name: service.name,
          imageUrl: service.imageUrl,
          price: service.price,
          addedAt: DateTime.now(),
          details: {
            'duration': service.duration.toString(),
            'rating': service.rating,
          },
        );
        await ref.read(favoritesServiceProvider).addFavorite(favoriteItem);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Added to favorites')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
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
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the individual favorite status
    final isFavoriteAsync = ref.watch(isFavoriteProvider(service.id));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              // Fallback if accessed directly - navigate to home properly
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const HomePage(initialTabIndex: 0),
                ),
              );
            }
          },
        ),
        title: Text(
          service.name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: AppColors.gold,
        elevation: 0,
        actions: [
          // Favorite Button
          isFavoriteAsync.when(
            data: (isFav) => IconButton(
              icon: Icon(
                isFav ? Icons.favorite : Icons.favorite_border,
                color: isFav ? Colors.red : Colors.white,
              ),
              onPressed: () => _toggleFavorite(context, ref, isFav),
            ),
            loading: () => const Padding(
              padding: EdgeInsets.all(12.0),
              child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2)),
            ),
            error: (_, __) => const SizedBox(),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero Image with Category Badge
                _buildHeroImage(service),
                const SizedBox(height: 16),

                // Key Info Card
                _buildKeyInfoCard(service),
                const SizedBox(height: 12),

                // Description Card
                _buildDescriptionCard(service),
                const SizedBox(height: 12),

                // Pricing Options Card (New)
                if (service.pricing.isNotEmpty) ...[
                  _buildPricingCard(service),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),

          // Sticky Bottom Bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildBottomBar(context, ref, service),
          ),
        ],
      ),
    );
  }

  // ==================== HERO IMAGE ====================
  Widget _buildHeroImage(SpaModel service) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(16),
          ),
          child: service.imageUrl.startsWith('http')
              ? CachedNetworkImage(
                  imageUrl: service.imageUrl,
                  width: double.infinity,
                  height: 250,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    width: double.infinity,
                    height: 250,
                    color: Colors.grey[200],
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.gold,
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    width: double.infinity,
                    height: 250,
                    color: Colors.grey[300],
                    child:
                        const Icon(Icons.image, size: 50, color: Colors.grey),
                  ),
                )
              : Image.asset(
                  service.imageUrl.isNotEmpty
                      ? service.imageUrl
                      : 'assets/images/beach.png',
                  width: double.infinity,
                  height: 250,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: double.infinity,
                    height: 250,
                    color: Colors.grey[300],
                    child:
                        const Icon(Icons.image, size: 50, color: Colors.grey),
                  ),
                ),
        ),
        // Category Badge
        Positioned(
          top: 16,
          left: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
                color: service.categoryColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 4,
                  )
                ]),
            child: Text(
              service.category,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ==================== KEY INFO CARD ====================
  Widget _buildKeyInfoCard(SpaModel service) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            service.name,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.charcoal,
            ),
          ),
          if (service.subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              service.subtitle,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textGray,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '⭐ ${service.rating}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.charcoal,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '(${service.reviews} reviews)',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textGray,
                ),
              ),
              const Spacer(),
              // Show 'From $X' if multiple prices
              Text(
                service.pricing.length > 1 ? 'From ' : '',
                style: const TextStyle(fontSize: 12, color: AppColors.textGray),
              ),
              Text(
                '${service.priceUnit} ${service.price.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.gold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==================== DESCRIPTION CARD ====================
  Widget _buildDescriptionCard(SpaModel service) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        service.description,
        style: const TextStyle(
          fontSize: 13,
          color: AppColors.textGray,
          height: 1.6,
        ),
      ),
    );
  }

  // ==================== PRICING CARD ====================
  Widget _buildPricingCard(SpaModel service) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pricing Options',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 12),
          ...service.pricing.map((option) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.access_time,
                            size: 16, color: AppColors.gold),
                        const SizedBox(width: 8),
                        Text(
                          option.duration,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.charcoal,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${option.currency} ${option.price.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.gold,
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  // ==================== BOTTOM BAR ====================
  Widget _buildBottomBar(
      BuildContext context, WidgetRef ref, SpaModel service) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Starting from',
                    style: TextStyle(fontSize: 11, color: AppColors.textGray)),
                Text(
                  '${service.priceUnit} ${service.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.gold,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  final user = ref.read(authStateProvider).value;

                  if (user == null) {
                    // Show login required dialog
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Sign In Required'),
                        content: const Text(
                            'Please sign in to book a spa appointment.'),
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
                                MaterialPageRoute(
                                    builder: (context) => const LoginPage()),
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

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SpaBookingPage(service: service),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Book Now',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
