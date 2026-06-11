import 'package:flutter/material.dart';
import '../core/providers/theme_provider.dart';
import '../core/data/static_rooms.dart';
import '../core/widgets/app_bar_widget.dart';
import 'roomdetP.dart';

class AvailableRoomsPage extends StatelessWidget {
  const AvailableRoomsPage({
    super.key,
    required this.checkIn,
    required this.checkOut,
    required this.guests,
    this.searchQuery,
  });

  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
  final String? searchQuery;

  @override
  Widget build(BuildContext context) {
    // Filter rooms from static data
    final rooms = StaticRoomsData.allRooms.where((room) {
      if (searchQuery != null && searchQuery!.isNotEmpty) {
        final query = searchQuery!.toLowerCase();
        final matchesName = room.name.toLowerCase().contains(query);
        final matchesDesc = room.description.toLowerCase().contains(query);
        if (!matchesName && !matchesDesc) return false;
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBarWithSubtitle(
        title: 'Available Rooms',
        subtitle: '${_fmtRange(checkIn, checkOut)} | $guests Guests',
      ),
      body: rooms.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    const Text(
                      'No rooms found',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: rooms.length,
              itemBuilder: (context, index) {
                return _buildStaticRoomCard(context, rooms[index]);
              },
            ),
    );
  }

  Widget _buildStaticRoomCard(BuildContext context, StaticRoom room) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RoomDetailsPage(
              staticRoom: room,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with badge
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                  child: Image.asset(
                    room.images.isNotEmpty ? room.images.first : 'assets/images/beach.png',
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: double.infinity,
                        height: 180,
                        color: Colors.grey[300],
                        child: const Icon(Icons.image,
                            size: 50, color: Colors.grey),
                      );
                    },
                  ),
                ),
                // Room name badge (top-right)
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      room.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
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
                  Text(
                    room.subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textGray,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Amenities row
                  Row(
                    children: room.amenities.take(3).map((amenity) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle_outline,
                                size: 14, color: AppColors.gold),
                            const SizedBox(width: 4),
                            Text(
                              amenity.split(' ').first, // Just first word
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.textGray),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  // View & Book button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RoomDetailsPage(
                              staticRoom: room,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'View & Book',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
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

  // Format date range for subtitle
  static String _fmtRange(DateTime inDate, DateTime outDate) {
    String md(DateTime d) =>
        '${_mon(d.month)} ${d.day.toString().padLeft(2, '0')}';
    return '${md(inDate)}-${md(outDate)}';
  }

  static String _mon(int m) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[m - 1];
  }
}
