import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

/// Enhanced responsive design utilities optimized for OnePlus Nord CE 2
/// and all other device types with comprehensive breakpoint management
class EnhancedResponsive {
  // ===== DEVICE SPECIFICATIONS =====

  /// OnePlus Nord CE 2 specifications
  static const double onePlusNordCE2Width = 1080.0;
  static const double onePlusNordCE2Height = 2400.0;
  static const double onePlusNordCE2AspectRatio = 0.45; // 1080/2400

  // ===== BREAKPOINTS =====

  /// Extra small devices (phones in portrait)
  static const double xsBreakpoint = 360.0;

  /// Small devices (phones in landscape)
  static const double smBreakpoint = 640.0;

  /// Medium devices (tablets in portrait)
  static const double mdBreakpoint = 768.0;

  /// Large devices (tablets in landscape)
  static const double lgBreakpoint = 1024.0;

  /// Extra large devices (desktops)
  static const double xlBreakpoint = 1280.0;

  /// Ultra large devices (large desktops)
  static const double xxlBreakpoint = 1536.0;

  // ===== DEVICE DETECTION =====

  /// Check if device is OnePlus Nord CE 2
  static bool isOnePlusNordCE2(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;
    final aspectRatio = width / height;

    return (width == onePlusNordCE2Width && height == onePlusNordCE2Height) ||
        (width == onePlusNordCE2Height && height == onePlusNordCE2Width) ||
        (aspectRatio >= 0.4 &&
            aspectRatio <= 0.5 &&
            width >= 1000 &&
            width <= 1200);
  }

  /// Check if device is extra small (phones in portrait)
  static bool isXS(BuildContext context) {
    return MediaQuery.of(context).size.width < xsBreakpoint;
  }

  /// Check if device is small (phones in landscape)
  static bool isSM(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= xsBreakpoint && width < smBreakpoint;
  }

  /// Check if device is medium (tablets in portrait)
  static bool isMD(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= smBreakpoint && width < mdBreakpoint;
  }

  /// Check if device is large (tablets in landscape)
  static bool isLG(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= mdBreakpoint && width < lgBreakpoint;
  }

  /// Check if device is extra large (desktops)
  static bool isXL(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= lgBreakpoint && width < xlBreakpoint;
  }

  /// Check if device is ultra large (large desktops)
  static bool isXXL(BuildContext context) {
    return MediaQuery.of(context).size.width >= xlBreakpoint;
  }

  /// Check if device is mobile (any mobile device)
  static bool isMobile(BuildContext context) {
    return isXS(context) || isSM(context);
  }

  /// Check if device is tablet
  static bool isTablet(BuildContext context) {
    return isMD(context) || isLG(context);
  }

  /// Check if device is desktop
  static bool isDesktop(BuildContext context) {
    return isXL(context) || isXXL(context);
  }

  // ===== RESPONSIVE SIZING =====

  /// Get responsive font size
  static double getFontSize(
    BuildContext context, {
    required double base,
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? xxl,
    double? onePlusNordCE2,
  }) {
    if (isOnePlusNordCE2(context)) {
      return onePlusNordCE2 ?? base * 1.1; // Slightly larger for OnePlus
    }
    if (isXXL(context)) return xxl ?? base * 1.4;
    if (isXL(context)) return xl ?? base * 1.2;
    if (isLG(context)) return lg ?? base * 1.1;
    if (isMD(context)) return md ?? base * 1.05;
    if (isSM(context)) return sm ?? base * 0.95;
    if (isXS(context)) return xs ?? base * 0.9;
    return base;
  }

  /// Get responsive padding
  static EdgeInsets getPadding(
    BuildContext context, {
    required EdgeInsets base,
    EdgeInsets? xs,
    EdgeInsets? sm,
    EdgeInsets? md,
    EdgeInsets? lg,
    EdgeInsets? xl,
    EdgeInsets? xxl,
    EdgeInsets? onePlusNordCE2,
  }) {
    if (isOnePlusNordCE2(context)) {
      return onePlusNordCE2 ?? base;
    }
    if (isXXL(context)) return xxl ?? base * 1.5;
    if (isXL(context)) return xl ?? base * 1.3;
    if (isLG(context)) return lg ?? base * 1.2;
    if (isMD(context)) return md ?? base * 1.1;
    if (isSM(context)) return sm ?? base * 0.9;
    if (isXS(context)) return xs ?? base * 0.8;
    return base;
  }

  /// Get responsive margin
  static EdgeInsets getMargin(
    BuildContext context, {
    required EdgeInsets base,
    EdgeInsets? xs,
    EdgeInsets? sm,
    EdgeInsets? md,
    EdgeInsets? lg,
    EdgeInsets? xl,
    EdgeInsets? xxl,
    EdgeInsets? onePlusNordCE2,
  }) {
    return getPadding(
      context,
      base: base,
      xs: xs,
      sm: sm,
      md: md,
      lg: lg,
      xl: xl,
      xxl: xxl,
      onePlusNordCE2: onePlusNordCE2,
    );
  }

  /// Get responsive width
  static double getWidth(
    BuildContext context, {
    required double base,
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? xxl,
    double? onePlusNordCE2,
  }) {
    if (isOnePlusNordCE2(context)) {
      return onePlusNordCE2 ?? base;
    }
    if (isXXL(context)) return xxl ?? base * 1.5;
    if (isXL(context)) return xl ?? base * 1.3;
    if (isLG(context)) return lg ?? base * 1.2;
    if (isMD(context)) return md ?? base * 1.1;
    if (isSM(context)) return sm ?? base * 0.9;
    if (isXS(context)) return xs ?? base * 0.8;
    return base;
  }

  /// Get responsive height
  static double getHeight(
    BuildContext context, {
    required double base,
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? xxl,
    double? onePlusNordCE2,
  }) {
    return getWidth(
      context,
      base: base,
      xs: xs,
      sm: sm,
      md: md,
      lg: lg,
      xl: xl,
      xxl: xxl,
      onePlusNordCE2: onePlusNordCE2,
    );
  }

  // ===== LAYOUT HELPERS =====

  /// Get responsive column count for grids
  static int getColumnCount(BuildContext context) {
    if (isOnePlusNordCE2(context)) return 2; // Optimized for OnePlus
    if (isXXL(context)) return 4;
    if (isXL(context)) return 3;
    if (isLG(context)) return 3;
    if (isMD(context)) return 2;
    if (isSM(context)) return 2;
    if (isXS(context)) return 1;
    return 2;
  }

  /// Get responsive spacing
  static double getSpacing(
    BuildContext context, {
    required double base,
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? xxl,
    double? onePlusNordCE2,
  }) {
    if (isOnePlusNordCE2(context)) {
      return onePlusNordCE2 ?? base * 1.1;
    }
    if (isXXL(context)) return xxl ?? base * 1.5;
    if (isXL(context)) return xl ?? base * 1.3;
    if (isLG(context)) return lg ?? base * 1.2;
    if (isMD(context)) return md ?? base * 1.1;
    if (isSM(context)) return sm ?? base * 0.9;
    if (isXS(context)) return xs ?? base * 0.8;
    return base;
  }

  /// Get responsive border radius
  static double getBorderRadius(
    BuildContext context, {
    required double base,
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? xxl,
    double? onePlusNordCE2,
  }) {
    if (isOnePlusNordCE2(context)) {
      return onePlusNordCE2 ?? base * 1.1;
    }
    if (isXXL(context)) return xxl ?? base * 1.4;
    if (isXL(context)) return xl ?? base * 1.2;
    if (isLG(context)) return lg ?? base * 1.1;
    if (isMD(context)) return md ?? base * 1.05;
    if (isSM(context)) return sm ?? base * 0.95;
    if (isXS(context)) return xs ?? base * 0.9;
    return base;
  }

  // ===== TOUCH TARGETS =====

  /// Get minimum touch target size (44x44 dp minimum)
  static double getMinTouchTarget(BuildContext context) {
    if (isOnePlusNordCE2(context)) return 48.0; // Optimized for OnePlus
    if (isTablet(context)) return 48.0;
    return 44.0;
  }

  /// Get responsive button height
  static double getButtonHeight(BuildContext context) {
    if (isOnePlusNordCE2(context)) return 56.0;
    if (isTablet(context)) return 56.0;
    if (isMobile(context)) return 48.0;
    return 44.0;
  }

  /// Get responsive icon size
  static double getIconSize(
    BuildContext context, {
    required double base,
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? xxl,
    double? onePlusNordCE2,
  }) {
    if (isOnePlusNordCE2(context)) {
      return onePlusNordCE2 ?? base * 1.1;
    }
    if (isXXL(context)) return xxl ?? base * 1.4;
    if (isXL(context)) return xl ?? base * 1.2;
    if (isLG(context)) return lg ?? base * 1.1;
    if (isMD(context)) return md ?? base * 1.05;
    if (isSM(context)) return sm ?? base * 0.95;
    if (isXS(context)) return xs ?? base * 0.9;
    return base;
  }

  // ===== ORIENTATION HELPERS =====

  /// Check if device is in landscape mode
  static bool isLandscape(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }

  /// Check if device is in portrait mode
  static bool isPortrait(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.portrait;
  }

  /// Get responsive value based on orientation
  static T getOrientationValue<T>(
    BuildContext context, {
    required T portrait,
    required T landscape,
  }) {
    return isLandscape(context) ? landscape : portrait;
  }

  // ===== PLATFORM HELPERS =====

  /// Check if running on web
  static bool isWeb() => kIsWeb;

  /// Check if running on Android
  static bool isAndroid() =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Check if running on iOS
  static bool isIOS() => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  /// Check if running on desktop platform
  static bool isDesktopPlatform() =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.macOS ||
          defaultTargetPlatform == TargetPlatform.linux);

  // ===== SAFE AREA HELPERS =====

  /// Get safe area padding
  static EdgeInsets getSafeAreaPadding(BuildContext context) {
    return MediaQuery.of(context).padding;
  }

  /// Get safe area insets
  static EdgeInsets getSafeAreaInsets(BuildContext context) {
    return MediaQuery.of(context).viewInsets;
  }

  /// Check if keyboard is visible
  static bool isKeyboardVisible(BuildContext context) {
    return MediaQuery.of(context).viewInsets.bottom > 0;
  }

  // ===== ONE PLUS NORD CE 2 SPECIFIC =====

  /// Get OnePlus Nord CE 2 optimized spacing
  static double getOnePlusSpacing(BuildContext context, double base) {
    if (isOnePlusNordCE2(context)) {
      return base * 1.1; // Slightly larger spacing for better touch experience
    }
    return base;
  }

  /// Get OnePlus Nord CE 2 optimized font size
  static double getOnePlusFontSize(BuildContext context, double base) {
    if (isOnePlusNordCE2(context)) {
      return base * 1.05; // Slightly larger font for better readability
    }
    return base;
  }

  /// Get OnePlus Nord CE 2 optimized padding
  static EdgeInsets getOnePlusPadding(BuildContext context, EdgeInsets base) {
    if (isOnePlusNordCE2(context)) {
      return EdgeInsets.only(
        left: base.left * 1.1,
        top: base.top * 1.1,
        right: base.right * 1.1,
        bottom: base.bottom * 1.1,
      );
    }
    return base;
  }
}

/// Extension methods for easy responsive access
extension ResponsiveExtension on BuildContext {
  /// Quick access to responsive utilities
  EnhancedResponsive get responsive => EnhancedResponsive();

  /// Quick device type checks
  bool get isOnePlusNordCE2 => EnhancedResponsive.isOnePlusNordCE2(this);
  bool get isMobile => EnhancedResponsive.isMobile(this);
  bool get isTablet => EnhancedResponsive.isTablet(this);
  bool get isDesktop => EnhancedResponsive.isDesktop(this);
  bool get isLandscape => EnhancedResponsive.isLandscape(this);
  bool get isPortrait => EnhancedResponsive.isPortrait(this);
}
