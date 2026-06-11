import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/room_model.dart';
import '../services/room_service.dart';
import '../../pages/roomitem.dart';

/// Service provider for RoomService
final roomServiceProvider = Provider<RoomService>((ref) {
  return RoomService();
});

/// Stream provider for real-time room updates from Firestore
/// Using getRoomsStream() to avoid composite index requirement
/// Filtering for available rooms can be done client-side if needed
final roomListProvider = StreamProvider<List<RoomModel>>((ref) {
  final roomService = ref.watch(roomServiceProvider);
  return roomService.getRoomsStream(); // Changed from getAvailableRoomsStream()
});

/// Stream provider for ALL rooms (including unavailable) - for admin use
final allRoomsProvider = StreamProvider<List<RoomModel>>((ref) {
  final roomService = ref.watch(roomServiceProvider);
  return roomService.getRoomsStream();
});

/// Provider to get a specific room by ID
final roomByIdProvider =
    FutureProvider.family<RoomModel?, String>((ref, roomId) async {
  final roomService = ref.watch(roomServiceProvider);
  return await roomService.getRoomById(roomId);
});

/// Provider to get a specific room by slug
final roomBySlugProvider =
    FutureProvider.family<RoomModel?, String>((ref, slug) async {
  final roomService = ref.watch(roomServiceProvider);
  return await roomService.getRoomBySlug(slug);
});

/// Extension to convert RoomModel to RoomItem for booking flow
extension RoomModelExtension on RoomModel {
  RoomItem toRoomItem() {
    return RoomItem(
      name: name,
      imageAsset: primaryImage,
      sqft: sqft,
      guests: guests,
      bedsLabel: bedType,
      price: price,
      points: (price * 0.05).round(), // 5% points
      refundable: true,
      bookingUrl: bookingUrl,
    );
  }
}
