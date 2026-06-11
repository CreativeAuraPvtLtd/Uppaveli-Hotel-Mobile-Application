import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/my_bookings_provider.dart';
import '../core/models/my_booking_model.dart';
import '../core/widgets/luxury_bottom_nav_bar.dart';
import 'bookingDetailP.dart';
import 'spawellP.dart';
import 'allActivitiesP.dart';
import 'roomsearchP.dart';

class MyBookingsPage extends ConsumerStatefulWidget {
  const MyBookingsPage({super.key});

  @override
  ConsumerState<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends ConsumerState<MyBookingsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch the unified bookings provider
    // Watch the unified bookings provider
    final allBookings = ref.watch(allBookingsProvider);

    // Check for errors in underlying providers
    final spaAsync = ref.watch(spaBookingsProvider);
    final activityAsync = ref.watch(activityBookingsProvider);

    final hasError = spaAsync.hasError || activityAsync.hasError;
    final errorMsg =
        spaAsync.error?.toString() ?? activityAsync.error?.toString();

    final isLoading = spaAsync.isLoading || activityAsync.isLoading;

    if (hasError) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title:
              const Text('My Bookings', style: TextStyle(color: Colors.white)),
          backgroundColor: AppColors.gold,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                const Text(
                  'Configuration Required',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'An upgrade is required to view your bookings.\n\nError: ${errorMsg?.contains("failed-precondition") == true ? "Database Index Missing" : "Unknown Error"}\n\nTechnical Details: $errorMsg',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Filter bookings
    final upcoming = allBookings.where((b) {
      final now = DateTime.now();
      // Keep if status is confirmed/pending and date is future OR status is pending
      return (b.status == 'confirmed' || b.status == 'pending') &&
          b.date.isAfter(now.subtract(const Duration(hours: 12)));
    }).toList();

    // Sort upcoming by nearest date ascending (so soonest is first)
    upcoming.sort((a, b) => a.date.compareTo(b.date));

    final past = allBookings.where((b) {
      final now = DateTime.now();
      return b.status == 'completed' ||
          ((b.status == 'confirmed') &&
              b.date.isBefore(now.subtract(const Duration(hours: 12))));
    }).toList();

    final cancelled =
        allBookings.where((b) => b.status == 'cancelled').toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'My Bookings',
          style: TextStyle(
              color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
        ),
        backgroundColor: AppColors.gold,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white.withOpacity(0.7),
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          tabs: const [
            Tab(text: 'Upcoming'),
            Tab(text: 'Past'),
            Tab(text: 'Cancelled'),
          ],
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.gold))
          : TabBarView(
              controller: _tabController,
              children: [
                _buildBookingList(upcoming, 'No upcoming bookings'),
                _buildBookingList(past, 'No past bookings'),
                _buildBookingList(cancelled, 'No cancelled bookings'),
              ],
            ),
      bottomNavigationBar: const LuxuryBottomNavBar(activeIndex: 3), // Profile
    );
  }

  Widget _buildBookingList(List<MyBookingModel> bookings, String emptyMessage) {
    if (bookings.isEmpty) {
      return _buildEmptyState(emptyMessage);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        return _buildBookingCard(booking);
      },
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_today_outlined,
              size: 64, color: AppColors.gold.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.textGray,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Go back to profile/home
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.gold,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('Back to Profile'),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(MyBookingModel booking) {
    final statusConfig = _getStatusConfig(booking.status);
    final isUpcoming =
        booking.status == 'confirmed' || booking.status == 'pending';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookingDetailPage(
              bookingId: booking.id,
              bookingModel: booking, // Passing the model directly
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header Image & Status
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(16)),
                  child: _buildBookingImage(booking.imageUrl),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusConfig['color'],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusConfig['icon'],
                            size: 14, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(
                          statusConfig['label'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _getTypeLabel(booking.type),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          booking.serviceName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.charcoal,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'USD ${booking.totalAmount.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.gold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildInfoBadge(
                        Icons.calendar_today,
                        DateFormat('MMM d, yyyy').format(booking.date),
                      ),
                      const SizedBox(width: 12),
                      _buildInfoBadge(
                        Icons.access_time,
                        booking.time,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Action Buttons
                  if (booking.status == 'cancelled' ||
                      booking.status == 'completed')
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => _handleBookAgain(booking),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.gold),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text('Book Again',
                            style: TextStyle(color: AppColors.gold)),
                      ),
                    )
                  else if (isUpcoming)
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BookingDetailPage(
                                bookingId: booking.id,
                                bookingModel: booking,
                              ),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.grey[300]!),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text('View Details',
                            style: TextStyle(color: AppColors.textGray)),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoBadge(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.textGray),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textGray,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildBookingImage(String? imageUrl) {
    final url = imageUrl ?? 'assets/images/beach.png';

    // Check if it's a network URL (Firebase Storage or other)
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return CachedNetworkImage(
        imageUrl: url,
        height: 120,
        width: double.infinity,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          height: 120,
          color: Colors.grey[200],
          child: const Center(
            child: CircularProgressIndicator(
              color: AppColors.gold,
              strokeWidth: 2,
            ),
          ),
        ),
        errorWidget: (context, url, error) => Container(
          height: 120,
          color: Colors.grey[300],
          child: const Icon(Icons.image, size: 40, color: Colors.grey),
        ),
      );
    }

    // Local asset image
    return Image.asset(
      url,
      height: 120,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        height: 120,
        color: Colors.grey[300],
        child: const Icon(Icons.image, size: 40, color: Colors.grey),
      ),
    );
  }

  String _getTypeLabel(BookingType type) {
    switch (type) {
      case BookingType.room:
        return 'Room Stay';
      case BookingType.spa:
        return 'Spa';
      case BookingType.activity:
        return 'Activity';
      case BookingType.dining:
        return 'Dining';
    }
  }

  Map<String, dynamic> _getStatusConfig(String status) {
    switch (status) {
      case 'confirmed':
        return {
          'label': 'Confirmed',
          'color': const Color(0xFF52B788), // Green
          'icon': Icons.check_circle,
        };
      case 'pending':
        return {
          'label': 'Pending',
          'color': const Color(0xFFF4A261), // Orange
          'icon': Icons.pending,
        };
      case 'completed':
        return {
          'label': 'Completed',
          'color': Colors.blue,
          'icon': Icons.task_alt,
        };
      case 'cancelled':
        return {
          'label': 'Cancelled',
          'color': Colors.red,
          'icon': Icons.cancel,
        };
      default:
        return {
          'label': status.toUpperCase(),
          'color': AppColors.textGray,
          'icon': Icons.help_outline,
        };
    }
  }

  void _handleBookAgain(MyBookingModel booking) {
    if (booking.type == BookingType.spa) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const SpaWellnessPage()),
      );
    } else if (booking.type == BookingType.activity) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AllActivitiesPage()),
      );
    } else if (booking.type == BookingType.room) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const RoomSearchPage()),
      );
    }
  }
}
