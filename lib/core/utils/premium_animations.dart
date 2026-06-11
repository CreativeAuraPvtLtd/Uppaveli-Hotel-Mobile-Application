import 'package:flutter/material.dart';

/// Premium animation constants and curves
class PremiumAnimations {
  // Animation curves
  static const smoothCurve = Curves.easeInOutCubic;
  static const bounceCurve = Curves.easeOutBack;
  static const snapCurve = Curves.easeOutExpo;
  static const elasticCurve = Curves.elasticOut;

  // Durations
  static const quickDuration = Duration(milliseconds: 200);
  static const normalDuration = Duration(milliseconds: 300);
  static const slowDuration = Duration(milliseconds: 500);
  static const verySlowDuration = Duration(milliseconds: 800);

  // Scale animations
  static const buttonPressScale = 0.95;
  static const cardHoverScale = 1.02;

  // Opacity animations
  static const fadeInOpacity = 1.0;
  static const fadeOutOpacity = 0.0;
}

/// Premium shadow system
class PremiumShadows {
  static List<BoxShadow> get soft => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 20,
          offset: const Offset(0, 10),
        ),
      ];

  static List<BoxShadow> get medium => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.1),
          blurRadius: 40,
          offset: const Offset(0, 20),
        ),
      ];

  static List<BoxShadow> get strong => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.15),
          blurRadius: 60,
          offset: const Offset(0, 30),
        ),
      ];

  static List<BoxShadow> get glow => [
        BoxShadow(
          color: const Color(0xFFC9A633).withValues(alpha: 0.3),
          blurRadius: 30,
          offset: const Offset(0, 10),
        ),
      ];
}

/// Premium gradients
class PremiumGradients {
  static const beachGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF4A90A4),
      Color(0xFF87CEEB),
    ],
  );

  static const sunsetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFF6B6B),
      Color(0xFFFFD93D),
    ],
  );

  static const luxuryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFD4AF37),
      Color(0xFFFFE5B4),
    ],
  );

  static const goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFC9A633),
      Color(0xFFE5C158),
    ],
  );

  static LinearGradient darkOverlay({double opacity = 0.7}) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          Colors.black.withValues(alpha: opacity),
        ],
      );

  static LinearGradient lightOverlay({double opacity = 0.3}) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: opacity),
          Colors.transparent,
        ],
      );
}
