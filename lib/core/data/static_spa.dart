import '../models/spa_model.dart';

/// Static fallback data for Spa Services when Firestore is unavailable/empty
class StaticSpaData {
  static final List<SpaModel> allServices = [
    // Massages
    SpaModel(
      id: 'balinese-massage',
      name: 'Traditional Balinese Massage',
      subtitle: 'Holistic Deep Tissue',
      category: 'Full Body Massage', // Matches new category
      categoryColorHex: '#8B5A2B',
      rating: 4.9,
      reviews: 85,
      imageUrl: 'assets/images/massage.png',
      description:
          'A deep-tissue, holistic treatment. Balinese massage uses a combination of gentle stretches, acupressure, reflexology, and aromatherapy to stimulate the flow of blood, oxygen and "qi" (energy) around your body, and bring a sense of wellbeing, calm and deep relaxation.',
      pricing: [
        SpaPricingModel(duration: '60 Mins', price: 9500, currency: 'USD'),
        SpaPricingModel(duration: '90 Mins', price: 13500, currency: 'USD'),
      ],
      // Legacy fields (optional if mapped in model, but providing for clarity)
      duration: '60 Mins',
      price: 9500,
      priceUnit: 'USD',
    ),
    SpaModel(
      id: 'aromatherapy',
      name: 'Aromatherapy Massage',
      subtitle: 'Relaxing Essential Oils',
      category: 'Full Body Massage',
      categoryColorHex: '#A0522D',
      rating: 4.8,
      reviews: 62,
      imageUrl: 'assets/images/massage.png',
      description:
          'A gentle massage technique that uses essential oils to promote healing and a feeling of well-being and relaxation. The essential oils are extracted from herbs, flowers, and fruits to naturally enhance the benefits of massage.',
      pricing: [
        SpaPricingModel(duration: '60 Mins', price: 8500, currency: 'USD'),
      ],
      duration: '60 Mins',
      price: 8500,
      priceUnit: 'USD',
    ),

    // Facials
    SpaModel(
      id: 'gold-facial',
      name: '24K Gold Facial',
      subtitle: 'Anti-Aging Luxury',
      category: 'Skin By Thendral', // Matches new category
      categoryColorHex: '#DAA520',
      rating: 5.0,
      reviews: 45,
      imageUrl: 'assets/images/facial.png',
      description:
          'An opulent anti-aging treatment using 24K gold leaves to brighten and firm the skin. Gold locks in moisture and keeps the skin firm by maintaining collagen in the skin and inhibiting the breakdown of elastin.',
      pricing: [
        SpaPricingModel(duration: '75 Mins', price: 12500, currency: 'USD'),
      ],
      duration: '75 Mins',
      price: 12500,
      priceUnit: 'USD',
    ),
    SpaModel(
      id: 'deep-cleanse',
      name: 'Deep Cleansing Facial',
      subtitle: 'Purifying Treatment',
      category: 'Skin By Thendral',
      categoryColorHex: '#CD853F',
      rating: 4.7,
      reviews: 38,
      imageUrl: 'assets/images/face.png',
      description:
          'A purifying treatment for congested skin. Includes steaming, extraction, and a detoxifying mask to remove impurities and restore balance to the skin.',
      pricing: [
        SpaPricingModel(duration: '60 Mins', price: 7500, currency: 'USD'),
      ],
      duration: '60 Mins',
      price: 7500,
      priceUnit: 'USD',
    ),

    // Body Treatments
    SpaModel(
      id: 'body-scrub',
      name: 'Coconut & Sea Salt Scrub',
      subtitle: 'Tropical Exfoliation',
      category: 'Thendral Touch Polish', // Matches new category
      categoryColorHex: '#DEB887',
      rating: 4.8,
      reviews: 29,
      imageUrl: 'assets/images/body.png',
      description:
          'Exfoliate and nourish your skin with our tropical scrub. Sea salt sloughs away dead skin cells while coconut oil deeply hydrates, leaving your skin silky smooth and glowing.',
      pricing: [
        SpaPricingModel(duration: '45 Mins', price: 6500, currency: 'USD'),
      ],
      duration: '45 Mins',
      price: 6500,
      priceUnit: 'USD',
    ),

    // Wellness - mapping to new categories roughly, or keeping as example (though category might not match tabs if strict)
    SpaModel(
      id: 'ayurveda-package',
      name: 'Ayurvedic Wellness Package',
      subtitle: 'Ancient Wisdom Journey',
      category: 'Body Wrap', // Closest match or just custom
      categoryColorHex: '#556B2F',
      rating: 4.9,
      reviews: 50,
      imageUrl: 'assets/images/ayurvedic.png',
      description:
          'A comprehensive wellness journey rooted in ancient wisdom. Includes a consultation, Abhyanga oil massage, Shirodhara (oil pouring on forehead), and a herbal steam bath.',
      pricing: [
        SpaPricingModel(duration: '120 Mins', price: 18500, currency: 'USD'),
      ],
      duration: '120 Mins',
      price: 18500,
      priceUnit: 'USD',
    ),
  ];
}
