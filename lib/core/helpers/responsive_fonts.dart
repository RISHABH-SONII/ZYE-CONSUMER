import 'package:flutter/material.dart';

class ResponsiveFonts {
  static const String _fontFamily = 'Inter';

  // Responsive font size calculator
  static double getResponsiveFontSize(BuildContext context, double baseSize) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    // Calculate responsive factor based on screen size
    double responsiveFactor = 1.0;

    if (screenWidth < 320) {
      // Small phones
      responsiveFactor = 0.8;
    } else if (screenWidth < 375) {
      // Medium phones
      responsiveFactor = 0.9;
    } else if (screenWidth < 414) {
      // Large phones
      responsiveFactor = 1.0;
    } else if (screenWidth < 768) {
      // Tablets
      responsiveFactor = 1.1;
    } else {
      // Large tablets and desktops
      responsiveFactor = 1.2;
    }

    // Adjust for height as well
    if (screenHeight < 600) {
      responsiveFactor *= 0.9;
    } else if (screenHeight > 800) {
      responsiveFactor *= 1.05;
    }

    return (baseSize * responsiveFactor).clamp(baseSize * 0.7, baseSize * 1.4);
  }

  // Creative font styles with responsive sizes
  static TextStyle displayLarge(BuildContext context) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontSize: getResponsiveFontSize(context, 48),
      fontWeight: FontWeight.w900,
      letterSpacing: -1.5,
      height: 1.1,
      color: const Color(0xFF2D2D2D),
    );
  }

  static TextStyle displayMedium(BuildContext context) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontSize: getResponsiveFontSize(context, 36),
      fontWeight: FontWeight.w800,
      letterSpacing: -1.0,
      height: 1.2,
      color: const Color(0xFF2D2D2D),
    );
  }

  static TextStyle displaySmall(BuildContext context) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontSize: getResponsiveFontSize(context, 28),
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      height: 1.3,
      color: const Color(0xFF2D2D2D),
    );
  }

  static TextStyle headlineLarge(BuildContext context) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontSize: getResponsiveFontSize(context, 24),
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
      height: 1.3,
      color: const Color(0xFF2D2D2D),
    );
  }

  static TextStyle headlineMedium(BuildContext context) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontSize: getResponsiveFontSize(context, 20),
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
      height: 1.4,
      color: const Color(0xFF2D2D2D),
    );
  }

  static TextStyle headlineSmall(BuildContext context) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontSize: getResponsiveFontSize(context, 18),
      fontWeight: FontWeight.w600,
      letterSpacing: -0.1,
      height: 1.4,
      color: const Color(0xFF2D2D2D),
    );
  }

  static TextStyle titleLarge(BuildContext context) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontSize: getResponsiveFontSize(context, 16),
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      height: 1.5,
      color: const Color(0xFF2D2D2D),
    );
  }

  static TextStyle titleMedium(BuildContext context) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontSize: getResponsiveFontSize(context, 14),
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
      height: 1.5,
      color: const Color(0xFF2D2D2D),
    );
  }

  static TextStyle titleSmall(BuildContext context) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontSize: getResponsiveFontSize(context, 12),
      fontWeight: FontWeight.w500,
      letterSpacing: 0.2,
      height: 1.5,
      color: const Color(0xFF2D2D2D),
    );
  }

  static TextStyle bodyLarge(BuildContext context) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontSize: getResponsiveFontSize(context, 16),
      fontWeight: FontWeight.w400,
      letterSpacing: 0.15,
      height: 1.6,
      color: const Color(0xFF2D2D2D),
    );
  }

  static TextStyle bodyMedium(BuildContext context) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontSize: getResponsiveFontSize(context, 14),
      fontWeight: FontWeight.w400,
      letterSpacing: 0.25,
      height: 1.6,
      color: const Color(0xFF2D2D2D),
    );
  }

  static TextStyle bodySmall(BuildContext context) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontSize: getResponsiveFontSize(context, 12),
      fontWeight: FontWeight.w400,
      letterSpacing: 0.4,
      height: 1.6,
      color: const Color(0xFF2D2D2D),
    );
  }

  static TextStyle labelLarge(BuildContext context) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontSize: getResponsiveFontSize(context, 14),
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
      height: 1.4,
      color: const Color(0xFF2D2D2D),
    );
  }

  static TextStyle labelMedium(BuildContext context) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontSize: getResponsiveFontSize(context, 12),
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
      height: 1.4,
      color: const Color(0xFF2D2D2D),
    );
  }

  static TextStyle labelSmall(BuildContext context) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontSize: getResponsiveFontSize(context, 10),
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
      height: 1.4,
      color: const Color(0xFF2D2D2D),
    );
  }

  // Special creative styles
  static TextStyle heroText(BuildContext context) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontSize: getResponsiveFontSize(context, 50),
      fontWeight: FontWeight.w900,
      letterSpacing: -2.0,
      height: 1.0,
      color: const Color(0xFF2D2D2D),
    );
  }

  static TextStyle accentText(BuildContext context) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontSize: getResponsiveFontSize(context, 22),
      fontWeight: FontWeight.w300,
      letterSpacing: 0.5,
      height: 1.4,
      color: const Color(0xFF6A6A6A),
    );
  }

  static TextStyle buttonText(BuildContext context) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontSize: getResponsiveFontSize(context, 16),
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
      height: 1.2,
      color: Colors.white,
    );
  }

  static TextStyle captionText(BuildContext context) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontSize: getResponsiveFontSize(context, 11),
      fontWeight: FontWeight.w400,
      letterSpacing: 0.4,
      height: 1.4,
      color: const Color(0xFF9E9E9E),
    );
  }

  // Color variants
  static TextStyle whiteText(BuildContext context, TextStyle baseStyle) {
    return baseStyle.copyWith(color: Colors.white);
  }

  static TextStyle primaryText(BuildContext context, TextStyle baseStyle) {
    return baseStyle.copyWith(color: const Color(0xFF0993AC));
  }

  static TextStyle secondaryText(BuildContext context, TextStyle baseStyle) {
    return baseStyle.copyWith(color: const Color(0xFF6A6A6A));
  }

  static TextStyle mutedText(BuildContext context, TextStyle baseStyle) {
    return baseStyle.copyWith(color: const Color(0xFF9E9E9E));
  }
}
