import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/providers/theme_provider.dart';
import '../core/widgets/luxury_bottom_nav_bar.dart';
import '../core/models/my_booking_model.dart';
import 'roomsearchP.dart';
import 'spawellP.dart';
import 'allActivitiesP.dart';

class BookingDetailPage extends StatelessWidget {
  final String bookingId;
  final MyBookingModel? bookingModel;

  const BookingDetailPage({
    super.key,
    required this.bookingId,
    this.bookingModel,
  });

  String _formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  Map<String, dynamic> _getStatusConfig(String status) {
    switch (status) {
      case 'confirmed':
        return {
          'label': 'Confirmed',
          'color': const Color(0xFF52B788),
          'icon': Icons.check_circle,
        };
      case 'pending':
        return {
          'label': 'Pending',
          'color': const Color(0xFFF4A261),
          'icon': Icons.pending,
        };
      case 'completed':
        return {
          'label': 'Completed',
          'color': const Color(0xFF52B788),
          'icon': Icons.check_circle,
        };
      case 'cancelled':
        return {
          'label': 'Cancelled',
          'color': Colors.red,
          'icon': Icons.cancel,
        };
      default:
        return {
          'label': 'Unknown',
          'color': AppColors.textGray,
          'icon': Icons.help_outline,
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    if (bookingModel == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Booking details not available')),
      );
    }

    final booking = bookingModel!;
    final statusConfig = _getStatusConfig(booking.status);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Booking Details',
          style: TextStyle(
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
        ),
        backgroundColor: AppColors.gold,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusCard(booking, statusConfig),
            const SizedBox(height: 12),
            _buildServiceDetailsCard(booking),
            const SizedBox(height: 12),
            _buildGuestInfoCard(booking),
            const SizedBox(height: 12),
            _buildPriceBreakdownCard(booking),
            const SizedBox(height: 12),
            _buildActionButtons(context, booking),
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: const LuxuryBottomNavBar(activeIndex: 3),
    );
  }

  Widget _buildStatusCard(
      MyBookingModel booking, Map<String, dynamic> statusConfig) {
    final referenceNumber = booking.id;

    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusConfig['color'] as Color,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      statusConfig['icon'] as IconData,
                      size: 14,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      statusConfig['label'] as String,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Text(
                  'ID: $referenceNumber',
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.charcoal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.calendar_today,
                  size: 16, color: AppColors.textGray),
              const SizedBox(width: 6),
              Text(
                'Service Date: ${_formatDate(booking.date)}',
                style: const TextStyle(fontSize: 13, color: AppColors.textGray),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildServiceDetailsCard(MyBookingModel booking) {
    final serviceName = booking.serviceName;
    final serviceImage = booking.imageUrl ?? 'assets/images/beach.png';
    final bookingType = booking.type;

    return Container(
      padding: const EdgeInsets.all(16),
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
          const Text(
            'Service Details',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  serviceImage,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image, color: Colors.grey),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      serviceName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.charcoal,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (bookingType == BookingType.room) ...[
                      Row(
                        children: [
                          const Icon(Icons.calendar_today,
                              size: 14, color: AppColors.textGray),
                          const SizedBox(width: 4),
                          Text(
                            _formatDate(booking.date),
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textGray),
                          ),
                        ],
                      ),
                    ] else ...[
                      Row(
                        children: [
                          const Icon(Icons.access_time,
                              size: 14, color: AppColors.textGray),
                          const SizedBox(width: 4),
                          Text(
                            booking.time,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textGray),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGuestInfoCard(MyBookingModel booking) {
    String guestName = 'N/A';
    String guestEmail = 'N/A';
    String guestPhone = 'N/A';
    String? specialRequests;

    final data = booking.originalData;

    if (booking.type == BookingType.spa) {
      final guestInfo = data['guestInfo'] as Map<String, dynamic>?;
      if (guestInfo != null) {
        guestName =
            '${guestInfo['firstName'] ?? ''} ${guestInfo['lastName'] ?? ''}'
                .trim();
        guestEmail = guestInfo['email'] ?? 'N/A';
        guestPhone = guestInfo['phone'] ?? 'N/A';
      }
      specialRequests = data['specialRequests'] as String?;
    } else if (booking.type == BookingType.activity) {
      final contactInfo = data['contactInfo'] as Map<String, dynamic>?;
      if (contactInfo != null) {
        guestName = contactInfo['name'] ?? 'N/A';
        guestEmail = contactInfo['email'] ?? 'N/A';
        guestPhone = contactInfo['phone'] ?? 'N/A';
      }
      specialRequests = data['specialRequests'] as String?;
    }

    return Container(
      padding: const EdgeInsets.all(16),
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
          const Text(
            'Guest Information',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 12),
          _buildInfoRow(Icons.person, 'Name', guestName),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.email, 'Email', guestEmail),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.phone, 'Phone', guestPhone),
          if (specialRequests != null && specialRequests.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(color: Color(0xFFE0E0E0)),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.note, size: 16, color: AppColors.textGray),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Special Requests',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textGray,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        specialRequests,
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.charcoal),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textGray),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 12, color: AppColors.textGray),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.charcoal),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceBreakdownCard(MyBookingModel booking) {
    final totalPaid = booking.totalAmount;

    return Container(
      padding: const EdgeInsets.all(16),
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
          const Text(
            'Price Breakdown',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFFE0E0E0)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Paid',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.charcoal,
                ),
              ),
              Text(
                'LKR ${totalPaid.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 18,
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


  Widget _buildActionButtons(BuildContext context, MyBookingModel booking) {
    final status = booking.status;

    if (status == 'upcoming' || status == 'confirmed' || status == 'pending') {
      return Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('To modify, please contact our support.'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.gold),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text(
                'Modify Booking',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.gold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please contact support to cancel.'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text(
                'Cancel Booking',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      );
    } else if (status == 'completed' || status == 'cancelled') {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () {
            _navigateToBookAgain(context, booking);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.gold,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: const Text(
            'Book Again',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  void _navigateToBookAgain(BuildContext context, MyBookingModel booking) {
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
