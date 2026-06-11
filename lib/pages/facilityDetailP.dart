import 'package:flutter/material.dart';
import '../core/providers/theme_provider.dart';
import '../core/widgets/luxury_bottom_nav_bar.dart';
import 'beverage_menu_page.dart';

class FacilityDetailPage extends StatelessWidget {
  final String facilityId;

  const FacilityDetailPage({
    super.key,
    required this.facilityId,
  });

  static final Map<String, Map<String, dynamic>> facilityData = {
    'fac-001': {
      'id': 'fac-001',
      'name': 'Beach front Swimming pool',
      'hours': '7 AM - 9 PM ( Everyday )',
      'imageUrl': 'assets/images/Facilities/pool.png',
      'description':
          'The beachfront swimming pool offers uninterrupted views of the ocean, allowing guests to relax just steps from the shoreline. Surrounded by sea breeze and open skies, it is an ideal spot for a refreshing swim, sunbathing, or enjoying the calm coastal atmosphere throughout the day.',
      'type': 'pool',
      'guidelines': [
        {'icon': '👶', 'text': 'PROPER POOL ATTIRE SHOULD BE WORN ALL TIMES'},
        {'icon': '📏', 'text': 'MAXIMUM DEPTH IS 1.2 METERS'},
        {'icon': '🚿', 'text': 'PLEASE SHOWER BEFORE ENTERING THE POOL'},
        {
          'icon': '👨‍👩‍👧',
          'text': 'CHILDREN MUST BE SUPERVISED AT ALL TIMES'
        },
        {'icon': '🏊', 'text': 'NO DIVING'},
        {'icon': '🏋️', 'text': 'NO LIFEGUARD ON DUTY'},
        {'icon': '🍺', 'text': 'NO GLASS CONTAINERS OR ALCOHOLIC DRINKS'},
      ],
    },
    'fac-002': {
      'id': 'fac-002',
      'name': 'GYM',
      'hours': '24 hrs ( Everyday )',
      'imageUrl': 'assets/images/Facilities/gym.png',
      'description':
          'Our gym is designed to support your fitness and well-being in a calm, comfortable setting. Equipped with essential workout facilities, it offers a convenient space to stay active, energized, and balanced during your stay at Uppuveli Beach by DSK.',
      'type': 'gym',
      'gallery': [
        'assets/images/gym/Gym-02.jpg',
        'assets/images/gym/Gym-05.jpeg',
        'assets/images/gym/Gym-06.jpeg',
        'assets/images/gym/Gym-11.jpeg',
      ],
      'etiquette': [
        {
          'icon': '🏋️',
          'text': 'GYM FACILITIES ARE AVAILABLE EXCLUSIVELY FOR IN-HOUSE GUESTS'
        },
        {
          'icon': '👟',
          'text': 'KINDLY WEAR APPROPRIATE FITNESS ATTIRE AND TRAINING SHOES'
        },
        {
          'icon': '💪',
          'text': 'EXERCISE MINDFULLY AND WITHIN YOUR PERSONAL CAPACITY'
        },
        {
          'icon': '🧘',
          'text':
              'BEGIN EACH SESSION WITH A WARM-UP AND CONCLUDE WITH A COOL-DOWN'
        },
        {'icon': '📋', 'text': 'MAINTAIN HYDRATION THROUGHOUT YOUR WORKOUT'},
        {
          'icon': '⚠️',
          'text':
              'DISCONTINUE EXERCISE IMMEDIATELY IF YOU EXPERIENCE DISCOMFORT OR DIZZINESS'
        },
      ],
    },
    'fac-003': {
      'id': 'fac-003',
      'name': 'Pool Bar',
      'hours': '2 PM - 5 PM ( Everyday )',
      'imageUrl': 'assets/images/Facilities/beachclub.png',
      'description':
          'The Pool Bar offers a relaxed atmosphere where guests can enjoy refreshing beverages, light meals, and stunning ocean views. Perfect for unwinding after a day at the beach or pool.',
      'type': 'dining',
      'menu': {
        'APPERATIEF (50 ML)': [
          {'name': 'Martini Bianco', 'price': 650.00},
          {'name': 'Martini Rosso', 'price': 650.00},
          {'name': 'Martini Dry', 'price': 650.00},
          {'name': 'Ricard', 'price': 1900.00},
          {'name': 'Pernod', 'price': 1900.00},
        ],
        'SHERY & PORT (50 ML)': [
          {'name': 'Cockhurns ruby', 'price': 1150.00},
          {'name': 'Cockhurns tawny', 'price': 1150.00},
        ],
        'WHISKY (25 ML)': [],
        'PREMIUM': [
          {'name': 'Glenliger', 'price': 2800.00},
          {'name': 'Glenfiddish 12y', 'price': 2475.00},
          {'name': 'Aberfeldy', 'price': 2350.00},
          {'name': 'Monkey shoulder', 'price': 2200.00},
          {'name': 'Chivas regais', 'price': 2100.00},
          {'name': 'Markers Mark', 'price': 1790.00},
        ],
      },
    },
    'fac-004': {
      'id': 'fac-004',
      'name': 'Thendral Bliss',
      'hours': '9 AM - 8 PM ( Everyday )',
      'imageUrl': 'assets/images/Facilities/threndalBlissSpa.jpg',
      'description':
          'Thendral Bliss Spa offers a serene sanctuary for relaxation and rejuvenation. Experience traditional Ayurvedic treatments, therapeutic massages, and wellness therapies in a tranquil setting that harmonizes mind, body, and spirit.',
      'type': 'spa',
      'guidelines': [
        {
          'icon': '🧘',
          'text': 'APPOINTMENTS ARE RECOMMENDED FOR ALL TREATMENTS'
        },
        {
          'icon': '⏰',
          'text': 'ARRIVE 15 MINUTES BEFORE YOUR SCHEDULED APPOINTMENT'
        },
        {
          'icon': '🔇',
          'text': 'MAINTAIN SILENCE TO PRESERVE THE PEACEFUL ATMOSPHERE'
        },
        {'icon': '📱', 'text': 'PLEASE KEEP MOBILE DEVICES ON SILENT MODE'},
        {
          'icon': '👕',
          'text': 'COMFORTABLE ATTIRE IS RECOMMENDED FOR TREATMENTS'
        },
        {
          'icon': '💆',
          'text': 'INFORM YOUR THERAPIST OF ANY MEDICAL CONDITIONS OR ALLERGIES'
        },
        {
          'icon': '🌿',
          'text': 'TREATMENTS USE NATURAL AYURVEDIC OILS AND HERBS'
        },
      ],
    },
    'fac-005': {
      'id': 'fac-005',
      'name': 'Vehicle Service',
      'hours': 'Available 24/7',
      'imageUrl': 'assets/van.jpeg',
      'description':
          'Uppuveli Beach by DSK offers comfortable and reliable transport services for all your travel needs. Our air-conditioned vehicles and professional drivers ensure safe and pleasant journeys to destinations across Sri Lanka. Book your transfers directly with us for the best rates and personalized service.',
      'type': 'transport',
      'transportPackages': [
        {'destination': 'Trinco Drop', 'rateUSD': 40},
        {'destination': 'China Bay', 'rateUSD': 40},
        {'destination': 'Thiriyaya', 'rateUSD': 75},
        {'destination': 'Habarana', 'rateUSD': 140},
        {'destination': 'Anuradhapura', 'rateUSD': 160},
        {'destination': 'Polonnaruwa', 'rateUSD': 150},
        {'destination': 'Sigiriya', 'rateUSD': 150},
        {'destination': 'Dambulla', 'rateUSD': 150},
        {'destination': 'Pasikuda', 'rateUSD': 140},
        {'destination': 'Kandalama', 'rateUSD': 150},
        {'destination': 'Batticaloa', 'rateUSD': 150},
        {'destination': 'Wilpattu', 'rateUSD': 170},
        {'destination': 'Kandy', 'rateUSD': 180},
        {'destination': 'Pinnawala', 'rateUSD': 200},
        {'destination': 'Jaffna', 'rateUSD': 200},
        {'destination': 'Airport', 'rateUSD': 250},
        {'destination': 'Negombo', 'rateUSD': 240},
        {'destination': 'Nuwaraeliya', 'rateUSD': 280},
        {'destination': 'Colombo', 'rateUSD': 250},
        {'destination': 'Ella', 'rateUSD': 260},
        {'destination': 'Bandarawela', 'rateUSD': 290},
        {'destination': 'Galle', 'rateUSD': 300},
        {'destination': 'Yala', 'rateUSD': 295},
        {'destination': 'Arugambay', 'rateUSD': 260},
        {'destination': 'Hikkaduwa', 'rateUSD': 300},
        {'destination': 'Mathara', 'rateUSD': 310},
        {'destination': 'Tangalle', 'rateUSD': 370},
      ],
    },
  };

  @override
  Widget build(BuildContext context) {
    final facility = facilityData[facilityId] ?? facilityData['fac-001']!;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          (facility['name'] as String?) ?? 'Detail',
          style: const TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroImage(facility),

            const SizedBox(height: 16),

            _buildDescriptionCard(facility),

            const SizedBox(height: 12),

            if (facility['type'] == 'pool' ||
                facility['type'] == 'gym' ||
                facility['type'] == 'spa')
              _buildGuidelinesCard(facility, context),

            if (facility['type'] == 'gym') ...[
              const SizedBox(height: 12),
              _buildGallerySection(facility),
            ],

            if (facility['type'] == 'gym') ...[
              const SizedBox(height: 12),
              _buildEtiquetteCard(facility),
            ],

            if (facility['type'] == 'dining') ...[
              const SizedBox(height: 12),
              _buildMenuCard(facility),
              const SizedBox(height: 12),
              _buildViewFullMenuButton(context),
            ],

            if (facility['type'] == 'transport') ...[
              const SizedBox(height: 12),
              _buildTransportPackagesCard(facility),
            ],

            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: const LuxuryBottomNavBar(activeIndex: 1),
    );
  }

  Widget _buildHeroImage(Map facility) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(16),
          ),
          child: Image.asset(
            (facility['imageUrl'] as String?) ?? 'assets/images/placeholder.png',
            width: double.infinity,
            height: 250,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              width: double.infinity,
              height: 250,
              color: Colors.grey[300],
              child: const Icon(Icons.image, size: 50, color: Colors.grey),
            ),
          ),
        ),
        Positioned(
          bottom: 16,
          left: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.gold,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Opening Hours',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  (facility['hours'] as String?) ?? 'Hours N/A',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.pool,
                  color: Colors.white,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionCard(Map facility) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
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
      child: Text(
        facility['description'] as String,
        style: const TextStyle(
          fontSize: 13,
          color: AppColors.textGray,
          height: 1.6,
        ),
      ),
    );
  }

  Widget _buildGuidelinesCard(Map facility, BuildContext context) {
    final guidelines = facility['guidelines'] as List<Map<String, String>>?;
    if (guidelines == null || guidelines.isEmpty) {
      return const SizedBox.shrink();
    }

    String sectionTitle;
    if (facility['type'] == 'pool') {
      sectionTitle = 'Pool Safety & Usage Guidelines';
    } else if (facility['type'] == 'gym') {
      sectionTitle = 'Gym Safety & Usage Guidelines';
    } else if (facility['type'] == 'spa') {
      sectionTitle = 'Spa Guidelines & Etiquette';
    } else {
      sectionTitle = 'Guidelines';
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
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
          Text(
            sectionTitle,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 16),
          ...guidelines.map<Widget>((rule) {
            IconData iconData = Icons.info;
            if (rule['icon'] == '👶') {
              iconData = Icons.child_care;
            } else if (rule['icon'] == '📏') {
              iconData = Icons.straighten;
            } else if (rule['icon'] == '🚿') {
              iconData = Icons.shower;
            } else if (rule['icon'] == '👨‍👩‍👧') {
              iconData = Icons.family_restroom;
            } else if (rule['icon'] == '🏊') {
              iconData = Icons.pool;
            } else if (rule['icon'] == '🏋️') {
              iconData = Icons.fitness_center;
            } else if (rule['icon'] == '🍺') {
              iconData = Icons.local_drink;
            } else if (rule['icon'] == '🧘') {
              iconData = Icons.self_improvement;
            } else if (rule['icon'] == '⏰') {
              iconData = Icons.access_time;
            } else if (rule['icon'] == '🔇') {
              iconData = Icons.volume_off;
            } else if (rule['icon'] == '📱') {
              iconData = Icons.phone_android;
            } else if (rule['icon'] == '👕') {
              iconData = Icons.checkroom;
            } else if (rule['icon'] == '💆') {
              iconData = Icons.spa;
            } else if (rule['icon'] == '🌿') {
              iconData = Icons.eco;
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      iconData,
                      size: 18,
                      color: AppColors.charcoal,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      rule['text'] ?? '',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.charcoal,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildGallerySection(Map facility) {
    final gallery = facility['gallery'] as List<String>?;
    if (gallery == null || gallery.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Gallery',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.33,
            ),
            itemCount: gallery.length,
            itemBuilder: (context, index) {
              return InkWell(
                onTap: () {},
                borderRadius: BorderRadius.circular(12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    gallery[index],
                    fit: BoxFit.cover,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEtiquetteCard(Map facility) {
    final etiquette = facility['etiquette'] as List<Map<String, String>>?;
    if (etiquette == null || etiquette.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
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
            'Fitness Etiquette & Wellness Notes',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 16),
          ...etiquette.map<Widget>((note) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note['icon'] ?? '',
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      note['text'] ?? '',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.charcoal,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMenuCard(Map facility) {
    final menu = facility['menu'] as Map<String, dynamic>?;
    if (menu == null || menu.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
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
            'Menu',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 16),
          ...menu.entries.where((category) {
            final items = category.value as List<dynamic>?;
            return items != null && items.isNotEmpty;
          }).map((category) {
            final items = category.value as List<dynamic>;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.key,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textGray,
                  ),
                ),
                const SizedBox(height: 8),
                ...items.map((item) {
                  final itemMap = item as Map<String, dynamic>;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            itemMap['name'] as String,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.charcoal,
                            ),
                          ),
                        ),
                        Text(
                          'Rs. ${(itemMap['price'] as num).toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.charcoal,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 16),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildViewFullMenuButton(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const BeverageMenuPage()),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.gold,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.menu_book, size: 20),
            SizedBox(width: 10),
            Text(
              'View Full Beverage Menu',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransportPackagesCard(Map facility) {
    final packages = facility['transportPackages'] as List<dynamic>?;
    if (packages == null || packages.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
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
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.directions_car,
                  size: 20,
                  color: AppColors.gold,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Transport Packages',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.charcoal,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Valid: Dec 2025 - Dec 2026',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textGray,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.gold,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            child: const Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'Destination',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Rate (USD)',
                    textAlign: TextAlign.right,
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
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade200),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(8),
                bottomRight: Radius.circular(8),
              ),
            ),
            child: Column(
              children: List.generate(packages.length, (index) {
                final pkg = packages[index] as Map<String, dynamic>;
                final isEven = index % 2 == 0;
                final isLast = index == packages.length - 1;

                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: isEven ? Colors.white : const Color(0xFFF9F9F9),
                    borderRadius: isLast
                        ? const BorderRadius.only(
                            bottomLeft: Radius.circular(8),
                            bottomRight: Radius.circular(8),
                          )
                        : null,
                    border: index < packages.length - 1
                        ? Border(
                            bottom: BorderSide(color: Colors.grey.shade100),
                          )
                        : null,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 16,
                              color: AppColors.gold.withValues(alpha: 0.7),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                pkg['destination'] as String,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.charcoal,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Text(
                          '\$${pkg['rateUSD']}',
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.gold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 18, color: AppColors.gold),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Contact front desk to book your transfer',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.charcoal,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
