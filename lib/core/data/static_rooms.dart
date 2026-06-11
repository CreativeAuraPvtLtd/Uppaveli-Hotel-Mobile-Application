/// Static room data sourced from https://uppuvelibeach.com/rooms/
/// This replaces Firebase-based room data with hardcoded information
library;

class StaticRoom {
  final String id;
  final String name;
  final String subtitle;
  final String description;
  final List<String> highlights;
  final List<String> amenities;
  final List<String> images;
  final String bookingUrl;
  final double price;

  const StaticRoom({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.description,
    required this.highlights,
    required this.amenities,
    required this.images,
    required this.bookingUrl,
    required this.price,
  });
}

/// All available rooms at Uppuveli Beach by DSK
class StaticRoomsData {
  static const String externalBookingUrl =
      'https://live.ipms247.com/booking/book-rooms-uppuvelibeachbydsk';

  static final List<StaticRoom> allRooms = [
    StaticRoom(
      id: 'beach-bliss',
      name: 'Beach Bliss',
      subtitle: 'Individual Chalets with Private Pool',
      description:
          'Experience unrivalled luxury, privacy and comfort in our spacious Individual Chalets, thoughtfully designed for relaxation and indulgence. Each chalet offers a serene sanctuary just steps from the pristine beach, providing unobstructed views of the shimmering sea from your room and private terrace.\n\nEnjoy ultimate privacy, as our chalets are thoughtfully spaced apart, ensuring a tranquil retreat. The convenience of being near the pool bar and À la carte restaurant allows for a truly relaxing stay. The gentle sea breeze and breathtaking pool views create an effortlessly elegant and relaxing ambience.',
      highlights: [
        '🌊 Private Pool (13\' × 10\')',
        '🛏️ King Size Bed for restful sleep',
        '📺 Flat Screen TV with entertainment options',
        '👗 Wardrobe for convenient storage',
        '🧊 Mini Refrigerator',
        '☕ Coffee & Tea Making Facilities',
        '🚿 Modern Bathroom with Hot Water',
        '🧴 Complimentary Toiletries',
        '🛁 Plush Bathrobes provided',
        '🌿 Private Terrace for serene moments',
      ],
      amenities: [
        'Air conditioner',
        'Complimentary Water',
        'Hair Dryer',
        'Hot Water / Shower',
        'Housekeeping',
        'MiniBar',
        'Private Pool',
        'Safe Box',
        'Smart TV',
        'Tea/Coffee Making',
        'Telephone',
        'Toiletries',
        'Wifi & Internet',
      ],
      images: [
        'assets/rooms/Beach-Bliss-05.jpg',
      ],
      bookingUrl: externalBookingUrl,
      price: 350.0,
    ),
    StaticRoom(
      id: 'breeze-bliss',
      name: 'Breeze Bliss',
      subtitle: 'First Floor Rooms – Elevated Comfort with Coastal Views',
      description:
          'Experience luxury with our spacious and elegantly appointed First Floor Rooms, which offer a perfect blend of comfort and functionality, ideal for families or small groups. Enjoy the stunning panoramic view of the sea, pool, and garden.\n\nMuch like our Garden Bliss accommodations, this spacious room offers an elevated view of Uppuveli Beach, blending elegance with a commanding perspective. Indulge in the peaceful beauty of your surroundings from a vantage point that provides comfort and an inspiring escape.',
      highlights: [
        '🛏️ Choice of King Size Bed or Twin Beds',
        '📺 Flat-Screen TV',
        '👗 Wardrobe for organized storage',
        '🧊 Mini Refrigerator',
        '☕ Coffee & Tea Making Facilities',
        '🚿 Modern Bathroom with Hot Water',
        '🧴 Complimentary Toiletries',
        '🛁 Soft Bathrobes',
        '🌿 Private Terrace to unwind and enjoy the breeze',
      ],
      amenities: [
        'Air conditioner',
        'Complimentary Water',
        'Hair Dryer',
        'Hot Water / Shower',
        'Housekeeping',
        'MiniBar',
        'Safe Box',
        'Smart TV',
        'Tea/Coffee Making',
        'Telephone',
        'Toiletries',
        'Wifi & Internet',
      ],
      images: [
        'assets/rooms/Breeze-Bliss-03-1536x1025.jpg',
      ],
      bookingUrl: externalBookingUrl,
      price: 250.0,
    ),
    StaticRoom(
      id: 'garden-bliss',
      name: 'Garden Bliss',
      subtitle: 'Ground Floor Rooms – Comfort and Convenience at Your Doorstep',
      description:
          'Experience the natural beauty of our Garden Bliss Ground Floor Rooms, which offer spacious interiors with direct access to lush surroundings. Perfect for families or groups seeking comfort and ease, this setting combines luxury with lush greenery. This ground-floor room features a garden and an expansive lawn, creating the perfect setting for a serene escape.\n\nThe private terrace offers an intimate space to unwind and enjoy the beauty of your surroundings, while the spacious and elegantly appointed interior provides a sea view. Immerse yourself in a unique blend of comfort and nature in this exquisite garden retreat.',
      highlights: [
        '🛏️ Choice of King Size Bed or Twin Beds',
        '📺 Flat-Screen TV for in-room entertainment',
        '👗 Wardrobe for convenient storage',
        '🧊 Mini Refrigerator',
        '☕ Coffee & Tea Making Facilities',
        '🚿 Modern Bathroom with Hot Water',
        '🧴 Complimentary Toiletries',
        '🛁 Bathrobes for added comfort',
        '🌿 Private Terrace for outdoor relaxation',
      ],
      amenities: [
        'Air conditioner',
        'Complimentary Water',
        'Hair Dryer',
        'Hot Water / Shower',
        'Housekeeping',
        'MiniBar',
        'Safe Box',
        'Smart TV',
        'Tea/Coffee Making',
        'Telephone',
        'Toiletries',
        'Wifi & Internet',
      ],
      images: [
        'assets/rooms/Garden-Bliss-01-1536x1024.jpg',
      ],
      bookingUrl: externalBookingUrl,
      price: 280.0,
    ),
    StaticRoom(
      id: 'signature-bliss',
      name: 'Signature Bliss',
      subtitle: 'Signature Family Suite',
      description:
          'Enjoy a peaceful and comfortable getaway in our beautifully designed Family Suite, ideal for families seeking relaxation and togetherness. Located upstairs, this suite offers a refreshing view of lush greenery for a calm and cozy retreat.\n\nIdeal for Families who love comfort, nature views, and a relaxing stay with all the essentials for a memorable vacation.',
      highlights: [
        '🛏️ 2 King-Size Beds for Ultimate Comfort',
        '🛋️ Small Living Area for Family Time',
        '📺 Flat-Screen TV for Entertainment',
        '🌿 Upstairs Location with Serene Greenery View',
        '🚿 Modern Bathroom with Hot Water',
        '☕ Coffee & Tea Making Facilities',
      ],
      amenities: [
        'Air conditioner',
        'Complimentary Water',
        'Hair Dryer',
        'Hot Water / Shower',
        'Housekeeping',
        'MiniBar',
        'Safe Box',
        'Smart TV',
        'Tea/Coffee Making',
        'Telephone',
        'Toiletries',
        'Wifi & Internet',
      ],
      images: [
        'assets/rooms/signature-bliss.jpg',
      ],
      bookingUrl: externalBookingUrl,
      price: 400.0,
    ),
    StaticRoom(
      id: 'villa-bliss',
      name: 'Villa Bliss',
      subtitle:
          '3-Bedroom Apartment – Perfect Family Retreat with Private Pool & Garden',
      description:
          'Experience ultimate comfort and privacy in our elegant 3-Bedroom Apartment, designed for families seeking a relaxing and homely getaway. Enjoy the luxury of your own private pool, a fully equipped kitchen, and a peaceful garden surrounded by greenery.\n\nIdeal for Families or groups looking for a serene, private, and cozy stay with all home comforts and resort-style amenities.',
      highlights: [
        '🏊‍♂️ Private Swimming Pool',
        '🍳 Fully Equipped Private Kitchen',
        '🛋️ Spacious Living Area',
        '🌿 Private Garden with Outdoor Seating',
        '🚗 Dedicated Parking Space',
        '🛏️ 3 Comfortable Bedrooms with King Bed Options',
        '🚿 Modern Bathrooms with Hot Water',
        '☕ Coffee & Tea Making Facilities',
        '📺 Flat-Screen TV for Entertainment',
        '🧴 Complimentary Toiletries',
      ],
      amenities: [
        'Air conditioner',
        'Complimentary Water',
        'Hair Dryer',
        'Hot Water / Shower',
        'Housekeeping',
        'MiniBar',
        'Private Pool',
        'Safe Box',
        'Smart TV',
        'Tea/Coffee Making',
        'Telephone',
        'Toiletries',
        'Wifi & Internet',
      ],
      images: [
        'assets/rooms/villla-bliss.jpeg',
      ],
      bookingUrl: externalBookingUrl,
      price: 600.0,
    ),
  ];

  /// Get room by ID
  static StaticRoom? getRoomById(String id) {
    try {
      return allRooms.firstWhere((room) => room.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get all room names
  static List<String> getAllRoomNames() {
    return allRooms.map((room) => room.name).toList();
  }
}
