// ============================================================================
// ENHANCED THEME SYSTEM - PROFESSIONAL GREEN THEME
// ============================================================================
// This file defines the enhanced design system for the MealMates app
// with a professional green theme, modern gradients, and attractive UI elements.
//
// KEY FEATURES:
// - Professional green color palette
// - Modern gradients and shadows
// - Enhanced typography
// - Beautiful card designs
// - Attractive button styles
// - Professional spacing and borders
// ============================================================================

import 'package:flutter/material.dart';

class EnhancedTheme {
  // ===== ENHANCED GREEN COLOR PALETTE =====
  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color lightGreen = Color(0xFF4CAF50);
  static const Color accentGreen = Color(0xFF66BB6A);
  static const Color darkGreen = Color(0xFF1B5E20);
  static const Color softGreen = Color(0xFFE8F5E8);
  static const Color mintGreen = Color(0xFFA5D6A7);
  static const Color forestGreen = Color(0xFF388E3C);
  static const Color emeraldGreen = Color(0xFF00C853);

  // ===== SUPPORTING COLORS =====
  static const Color warmWhite = Color(0xFFFAFAFA);
  static const Color softGray = Color(0xFFF5F5F5);
  static const Color mediumGray = Color(0xFF9E9E9E);
  static const Color darkGray = Color(0xFF424242);
  static const Color successColor = Color(0xFF4CAF50);
  static const Color warningColor = Color(0xFFFF9800);
  static const Color errorColor = Color(0xFFE53935);
  static const Color infoColor = Color(0xFF2196F3);

  // ===== GRADIENTS =====
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryGreen, lightGreen],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentGreen, emeraldGreen],
  );

  static const LinearGradient softGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [softGreen, warmWhite],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Colors.white, softGreen],
  );

  // ===== ENHANCED SHADOWS =====
  static List<BoxShadow> get softShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.05),
      blurRadius: 10,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> get mediumShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.08),
      blurRadius: 15,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get strongShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.12),
      blurRadius: 20,
      offset: const Offset(0, 6),
    ),
  ];

  static List<BoxShadow> get greenShadow => [
    BoxShadow(
      color: primaryGreen.withValues(alpha: 0.2),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  // ===== ENHANCED TYPOGRAPHY =====
  static const TextStyle heading1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: darkGray,
    letterSpacing: -0.5,
  );

  static const TextStyle heading2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: darkGray,
    letterSpacing: -0.3,
  );

  static const TextStyle heading3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: darkGray,
    letterSpacing: -0.2,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: darkGray,
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: darkGray,
    height: 1.4,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: mediumGray,
    height: 1.3,
  );

  static const TextStyle buttonText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    letterSpacing: 0.5,
  );

  // ===== ENHANCED CARD STYLES =====
  static BoxDecoration get cardDecoration => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    boxShadow: softShadow,
    border: Border.all(color: softGreen.withValues(alpha: 0.3), width: 1),
  );

  static BoxDecoration get elevatedCardDecoration => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    boxShadow: mediumShadow,
    border: Border.all(color: softGreen.withValues(alpha: 0.2), width: 1),
  );

  static BoxDecoration get gradientCardDecoration => BoxDecoration(
    gradient: cardGradient,
    borderRadius: BorderRadius.circular(16),
    boxShadow: softShadow,
  );

  // ===== ENHANCED BUTTON STYLES =====
  static ButtonStyle get primaryButtonStyle => ElevatedButton.styleFrom(
    backgroundColor: primaryGreen,
    foregroundColor: Colors.white,
    elevation: 0,
    shadowColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
    textStyle: buttonText,
  );

  static ButtonStyle get gradientButtonStyle => ElevatedButton.styleFrom(
    backgroundColor: Colors.transparent,
    foregroundColor: Colors.white,
    elevation: 0,
    shadowColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
    textStyle: buttonText,
  );

  static ButtonStyle get outlineButtonStyle => OutlinedButton.styleFrom(
    foregroundColor: primaryGreen,
    side: const BorderSide(color: primaryGreen, width: 2),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
    textStyle: buttonText.copyWith(color: primaryGreen),
  );

  static ButtonStyle get softButtonStyle => ElevatedButton.styleFrom(
    backgroundColor: softGreen,
    foregroundColor: primaryGreen,
    elevation: 0,
    shadowColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
    textStyle: buttonText.copyWith(color: primaryGreen),
  );

  // ===== ENHANCED INPUT FIELD STYLES =====
  static InputDecoration get inputDecoration => InputDecoration(
    filled: true,
    fillColor: softGreen.withValues(alpha: 0.3),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: softGreen.withValues(alpha: 0.5), width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: primaryGreen, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: errorColor, width: 1),
    ),
    contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
  );

  // ===== ENHANCED SPACING =====
  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 16.0;
  static const double spacingL = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;

  // ===== ENHANCED BORDER RADIUS =====
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 20.0;
  static const double radiusXXL = 24.0;

  // ===== ENHANCED ANIMATIONS =====
  static const Duration fastAnimation = Duration(milliseconds: 200);
  static const Duration normalAnimation = Duration(milliseconds: 300);
  static const Duration slowAnimation = Duration(milliseconds: 500);

  // ===== ENHANCED ICON STYLES =====
  static Widget getIconContainer(IconData icon, {Color? color, double? size}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: (color ?? primaryGreen).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: (color ?? primaryGreen).withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Icon(icon, color: color ?? primaryGreen, size: size ?? 24),
    );
  }

  // ===== ENHANCED DIVIDER =====
  static Widget getDivider() {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(vertical: spacingM),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            softGreen.withValues(alpha: 0.5),
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  // ===== ENHANCED LOADING INDICATOR =====
  static Widget getLoadingIndicator({Color? color}) {
    return CircularProgressIndicator(
      valueColor: AlwaysStoppedAnimation<Color>(color ?? primaryGreen),
      strokeWidth: 3,
    );
  }

  // ===== ENHANCED CHIP STYLE =====
  static BoxDecoration get chipDecoration => BoxDecoration(
    color: softGreen.withValues(alpha: 0.3),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: softGreen.withValues(alpha: 0.5), width: 1),
  );

  // ===== ENHANCED BADGE STYLE =====
  static BoxDecoration get badgeDecoration => BoxDecoration(
    color: primaryGreen,
    borderRadius: BorderRadius.circular(12),
    boxShadow: greenShadow,
  );

  // ===== RESPONSIVE TYPOGRAPHY =====
  // Responsive text styles that adapt to screen size and device
  static TextStyle getResponsiveHeading1(BuildContext context) {
    final baseSize = 32.0;
    final responsiveSize = getResponsiveFontSize(context, baseSize);
    return heading1.copyWith(fontSize: responsiveSize);
  }

  static TextStyle getResponsiveHeading2(BuildContext context) {
    final baseSize = 24.0;
    final responsiveSize = getResponsiveFontSize(context, baseSize);
    return heading2.copyWith(fontSize: responsiveSize);
  }

  static TextStyle getResponsiveHeading3(BuildContext context) {
    final baseSize = 20.0;
    final responsiveSize = getResponsiveFontSize(context, baseSize);
    return heading3.copyWith(fontSize: responsiveSize);
  }

  static TextStyle getResponsiveBodyLarge(BuildContext context) {
    final baseSize = 16.0;
    final responsiveSize = getResponsiveFontSize(context, baseSize);
    return bodyLarge.copyWith(fontSize: responsiveSize);
  }

  static TextStyle getResponsiveBodyMedium(BuildContext context) {
    final baseSize = 14.0;
    final responsiveSize = getResponsiveFontSize(context, baseSize);
    return bodyMedium.copyWith(fontSize: responsiveSize);
  }

  static TextStyle getResponsiveBodySmall(BuildContext context) {
    final baseSize = 12.0;
    final responsiveSize = getResponsiveFontSize(context, baseSize);
    return bodySmall.copyWith(fontSize: responsiveSize);
  }

  static TextStyle getResponsiveButtonText(BuildContext context) {
    final baseSize = 16.0;
    final responsiveSize = getResponsiveFontSize(context, baseSize);
    return buttonText.copyWith(fontSize: responsiveSize);
  }

  // Helper method to calculate responsive font size
  static double getResponsiveFontSize(BuildContext context, double baseSize) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final screenHeight = mediaQuery.size.height;
    final textScaler = mediaQuery.textScaler;

    // OnePlus Nord CE 2 specific adjustments
    if ((screenWidth == 1080 && screenHeight == 2400) ||
        (screenWidth == 2400 && screenHeight == 1080) ||
        (screenWidth >= 1000 &&
            screenWidth <= 1200 &&
            screenHeight >= 2000 &&
            screenHeight <= 2500)) {
      return (baseSize * 1.1 * textScaler.scale(1.0)).clamp(12.0, 48.0);
    }

    // Desktop adjustments
    if (screenWidth >= 1024) {
      return (baseSize * 1.2 * textScaler.scale(1.0)).clamp(12.0, 48.0);
    }

    // Tablet adjustments
    if (screenWidth >= 768 && screenHeight >= 600) {
      return (baseSize * 1.1 * textScaler.scale(1.0)).clamp(12.0, 48.0);
    }

    // Mobile adjustments
    return (baseSize * textScaler.scale(1.0)).clamp(12.0, 48.0);
  }

  // ===== RESPONSIVE SPACING =====
  // Responsive spacing that adapts to screen size
  static double getResponsiveSpacing(BuildContext context, double baseSpacing) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // OnePlus Nord CE 2 specific adjustments
    if ((screenWidth == 1080 && screenHeight == 2400) ||
        (screenWidth == 2400 && screenHeight == 1080) ||
        (screenWidth >= 1000 &&
            screenWidth <= 1200 &&
            screenHeight >= 2000 &&
            screenHeight <= 2500)) {
      return baseSpacing * 1.1;
    }

    // Desktop adjustments
    if (screenWidth >= 1024) {
      return baseSpacing * 1.3;
    }

    // Tablet adjustments
    if (screenWidth >= 768 && screenHeight >= 600) {
      return baseSpacing * 1.2;
    }

    // Mobile adjustments
    return baseSpacing;
  }

  // ===== RESPONSIVE ICON SIZES =====
  static double getResponsiveIconSize(BuildContext context, double baseSize) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // OnePlus Nord CE 2 specific adjustments
    if ((screenWidth == 1080 && screenHeight == 2400) ||
        (screenWidth == 2400 && screenHeight == 1080) ||
        (screenWidth >= 1000 &&
            screenWidth <= 1200 &&
            screenHeight >= 2000 &&
            screenHeight <= 2500)) {
      return baseSize * 1.1;
    }

    // Desktop adjustments
    if (screenWidth >= 1024) {
      return baseSize * 1.2;
    }

    // Tablet adjustments
    if (screenWidth >= 768 && screenHeight >= 600) {
      return baseSize * 1.1;
    }

    // Mobile adjustments
    return baseSize;
  }

  // ===== RESPONSIVE BUTTON HEIGHTS =====
  static double getResponsiveButtonHeight(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // OnePlus Nord CE 2 specific adjustments
    if ((screenWidth == 1080 && screenHeight == 2400) ||
        (screenWidth == 2400 && screenHeight == 1080) ||
        (screenWidth >= 1000 &&
            screenWidth <= 1200 &&
            screenHeight >= 2000 &&
            screenHeight <= 2500)) {
      return 56.0; // Optimal touch target for OnePlus
    }

    // Desktop adjustments
    if (screenWidth >= 1024) {
      return 56.0;
    }

    // Tablet adjustments
    if (screenWidth >= 768 && screenHeight >= 600) {
      return 52.0;
    }

    // Mobile adjustments
    return 48.0;
  }

  // ===== RESPONSIVE CARD PADDING =====
  static EdgeInsets getResponsiveCardPadding(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // OnePlus Nord CE 2 specific adjustments
    if ((screenWidth == 1080 && screenHeight == 2400) ||
        (screenWidth == 2400 && screenHeight == 1080) ||
        (screenWidth >= 1000 &&
            screenWidth <= 1200 &&
            screenHeight >= 2000 &&
            screenHeight <= 2500)) {
      return const EdgeInsets.all(18);
    }

    // Desktop adjustments
    if (screenWidth >= 1024) {
      return const EdgeInsets.all(24);
    }

    // Tablet adjustments
    if (screenWidth >= 768 && screenHeight >= 600) {
      return const EdgeInsets.all(20);
    }

    // Mobile adjustments
    return const EdgeInsets.all(12);
  }

  // ===== RESPONSIVE BORDER RADIUS =====
  static double getResponsiveBorderRadius(
    BuildContext context,
    double baseRadius,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // OnePlus Nord CE 2 specific adjustments
    if ((screenWidth == 1080 && screenHeight == 2400) ||
        (screenWidth == 2400 && screenHeight == 1080) ||
        (screenWidth >= 1000 &&
            screenWidth <= 1200 &&
            screenHeight >= 2000 &&
            screenHeight <= 2500)) {
      return baseRadius * 1.1;
    }

    // Desktop adjustments
    if (screenWidth >= 1024) {
      return baseRadius * 1.2;
    }

    // Tablet adjustments
    if (screenWidth >= 768 && screenHeight >= 600) {
      return baseRadius * 1.1;
    }

    // Mobile adjustments
    return baseRadius;
  }
}
