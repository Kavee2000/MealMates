import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

class ResponsiveWrapper extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;

  const ResponsiveWrapper({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  // Enhanced responsive breakpoints optimized for OnePlus Nord CE 2 and other devices
  static bool isMobile(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

    // Mobile: width < 768px OR height < 600px (for landscape phones)
    return width < 768 || height < 600;
  }

  static bool isTablet(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

    // Tablet: 768px <= width < 1024px AND height >= 600px
    return width >= 768 && width < 1024 && height >= 600;
  }

  static bool isDesktop(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;

    // Desktop: width >= 1024px
    return width >= 1024;
  }

  // OnePlus Nord CE 2 specific optimizations (2400x1080 resolution)
  static bool isOnePlusNordCE2(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

    // OnePlus Nord CE 2 has 2400x1080 resolution in landscape
    // In portrait, it's typically 1080x2400
    return (width == 1080 && height == 2400) ||
        (width == 2400 && height == 1080) ||
        (width >= 1000 && width <= 1200 && height >= 2000 && height <= 2500);
  }

  // Small mobile devices (phones with smaller screens)
  static bool isSmallMobile(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

    return width < 400 || height < 700;
  }

  // Large mobile devices (phablets)
  static bool isLargeMobile(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

    return width >= 400 && width < 768 && height >= 700;
  }

  // Platform-specific responsive helpers
  static bool isWeb(BuildContext context) => kIsWeb;

  static bool isAndroid(BuildContext context) =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static bool isIOS(BuildContext context) =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  // Enhanced responsive utilities with OnePlus Nord CE 2 optimizations
  static double getResponsiveWidth(
    BuildContext context, {
    double? mobile,
    double? tablet,
    double? desktop,
    double? onePlusNordCE2,
  }) {
    if (isOnePlusNordCE2(context)) {
      return onePlusNordCE2 ?? mobile ?? double.infinity;
    }
    if (isDesktop(context)) return desktop ?? tablet ?? mobile ?? 1200;
    if (isTablet(context)) return tablet ?? mobile ?? 800;
    return mobile ?? double.infinity;
  }

  static EdgeInsets getResponsivePadding(
    BuildContext context, {
    EdgeInsets? mobile,
    EdgeInsets? tablet,
    EdgeInsets? desktop,
    EdgeInsets? onePlusNordCE2,
  }) {
    if (isOnePlusNordCE2(context)) {
      return onePlusNordCE2 ?? mobile ?? const EdgeInsets.all(16);
    }
    if (isDesktop(context))
      return desktop ?? tablet ?? mobile ?? const EdgeInsets.all(24);
    if (isTablet(context)) return tablet ?? mobile ?? const EdgeInsets.all(20);
    return mobile ?? const EdgeInsets.all(16);
  }

  static int getResponsiveColumns(
    BuildContext context, {
    int mobile = 1,
    int tablet = 2,
    int desktop = 3,
    int? onePlusNordCE2,
  }) {
    if (isOnePlusNordCE2(context)) {
      return onePlusNordCE2 ?? mobile;
    }
    if (isDesktop(context)) return desktop;
    if (isTablet(context)) return tablet;
    return mobile;
  }

  // Get responsive font size based on screen size and device
  static double getResponsiveFontSize(
    BuildContext context, {
    required double baseFontSize,
    double? mobileMultiplier,
    double? tabletMultiplier,
    double? desktopMultiplier,
    double? onePlusNordCE2Multiplier,
  }) {
    double multiplier = 1.0;

    if (isOnePlusNordCE2(context)) {
      multiplier =
          onePlusNordCE2Multiplier ?? 1.1; // Slightly larger for OnePlus
    } else if (isDesktop(context)) {
      multiplier = desktopMultiplier ?? 1.2;
    } else if (isTablet(context)) {
      multiplier = tabletMultiplier ?? 1.1;
    } else {
      multiplier = mobileMultiplier ?? 1.0;
    }

    return baseFontSize * multiplier;
  }

  // Get responsive spacing based on screen size
  static double getResponsiveSpacing(
    BuildContext context, {
    required double baseSpacing,
    double? mobileMultiplier,
    double? tabletMultiplier,
    double? desktopMultiplier,
    double? onePlusNordCE2Multiplier,
  }) {
    double multiplier = 1.0;

    if (isOnePlusNordCE2(context)) {
      multiplier = onePlusNordCE2Multiplier ?? 1.1;
    } else if (isDesktop(context)) {
      multiplier = desktopMultiplier ?? 1.3;
    } else if (isTablet(context)) {
      multiplier = tabletMultiplier ?? 1.2;
    } else {
      multiplier = mobileMultiplier ?? 1.0;
    }

    return baseSpacing * multiplier;
  }

  // Get responsive icon size
  static double getResponsiveIconSize(
    BuildContext context, {
    required double baseIconSize,
    double? mobileMultiplier,
    double? tabletMultiplier,
    double? desktopMultiplier,
    double? onePlusNordCE2Multiplier,
  }) {
    double multiplier = 1.0;

    if (isOnePlusNordCE2(context)) {
      multiplier = onePlusNordCE2Multiplier ?? 1.1;
    } else if (isDesktop(context)) {
      multiplier = desktopMultiplier ?? 1.2;
    } else if (isTablet(context)) {
      multiplier = tabletMultiplier ?? 1.1;
    } else {
      multiplier = mobileMultiplier ?? 1.0;
    }

    return baseIconSize * multiplier;
  }

  // Get responsive button height
  static double getResponsiveButtonHeight(
    BuildContext context, {
    double? mobile,
    double? tablet,
    double? desktop,
    double? onePlusNordCE2,
  }) {
    if (isOnePlusNordCE2(context)) {
      return onePlusNordCE2 ?? 56.0; // Optimal touch target for OnePlus
    }
    if (isDesktop(context)) return desktop ?? 56.0;
    if (isTablet(context)) return tablet ?? 52.0;
    return mobile ?? 48.0;
  }

  // Get responsive card padding
  static EdgeInsets getResponsiveCardPadding(
    BuildContext context, {
    EdgeInsets? mobile,
    EdgeInsets? tablet,
    EdgeInsets? desktop,
    EdgeInsets? onePlusNordCE2,
  }) {
    if (isOnePlusNordCE2(context)) {
      return onePlusNordCE2 ?? const EdgeInsets.all(16);
    }
    if (isDesktop(context)) return desktop ?? const EdgeInsets.all(24);
    if (isTablet(context)) return tablet ?? const EdgeInsets.all(20);
    return mobile ?? const EdgeInsets.all(12);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Use the enhanced responsive detection
        if (isDesktop(context)) {
          return desktop ?? tablet ?? mobile;
        } else if (isTablet(context)) {
          return tablet ?? mobile;
        } else {
          return mobile;
        }
      },
    );
  }
}

class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double? maxWidth;
  final EdgeInsets? padding;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth ?? _getMaxWidth(context),
        ),
        child: Padding(padding: padding ?? _getPadding(context), child: child),
      ),
    );
  }

  double _getMaxWidth(BuildContext context) {
    return ResponsiveWrapper.getResponsiveWidth(
      context,
      mobile: double.infinity,
      tablet: 800,
      desktop: 1200,
      onePlusNordCE2: double.infinity, // Full width for OnePlus Nord CE 2
    );
  }

  EdgeInsets _getPadding(BuildContext context) {
    return ResponsiveWrapper.getResponsivePadding(
      context,
      mobile: const EdgeInsets.all(16),
      tablet: const EdgeInsets.all(24),
      desktop: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      onePlusNordCE2: const EdgeInsets.all(
        18,
      ), // Slightly larger padding for OnePlus
    );
  }
}

class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final int mobileColumns;
  final int tabletColumns;
  final int desktopColumns;
  final double spacing;
  final double runSpacing;

  const ResponsiveGrid({
    super.key,
    required this.children,
    this.mobileColumns = 1,
    this.tabletColumns = 2,
    this.desktopColumns = 3,
    this.spacing = 16,
    this.runSpacing = 16,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        int columns = _getColumns(context);
        return Wrap(
          spacing: spacing,
          runSpacing: runSpacing,
          children: children.map((child) {
            return SizedBox(
              width:
                  (constraints.maxWidth - (spacing * (columns - 1))) / columns,
              child: child,
            );
          }).toList(),
        );
      },
    );
  }

  int _getColumns(BuildContext context) {
    return ResponsiveWrapper.getResponsiveColumns(
      context,
      mobile: mobileColumns,
      tablet: tabletColumns,
      desktop: desktopColumns,
      onePlusNordCE2: mobileColumns, // Use mobile columns for OnePlus Nord CE 2
    );
  }
}
