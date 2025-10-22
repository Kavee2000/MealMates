// ============================================================================
// RESPONSIVE IMAGE WIDGET - OPTIMIZED FOR ALL SCREEN SIZES
// ============================================================================
// This widget provides responsive image display that adapts to different
// screen sizes and devices, with special optimizations for OnePlus Nord CE 2.
//
// KEY FEATURES:
// - Responsive sizing based on screen dimensions
// - Optimized loading states and error handling
// - Memory-efficient image caching
// - OnePlus Nord CE 2 specific optimizations
// - Support for different aspect ratios
// - Placeholder and error state handling
// ============================================================================

import 'package:flutter/material.dart';
import '../config/enhanced_theme.dart';
import 'responsive_wrapper.dart';

class ResponsiveImageWidget extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? placeholder;
  final Widget? errorWidget;
  final bool isResponsive;
  final double? aspectRatio;
  final Color? backgroundColor;

  const ResponsiveImageWidget({
    super.key,
    this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholder,
    this.errorWidget,
    this.isResponsive = true,
    this.aspectRatio,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    // Get responsive dimensions
    final responsiveWidth = isResponsive
        ? (width ?? _getResponsiveWidth(context))
        : width;

    final responsiveHeight = isResponsive
        ? (height ?? _getResponsiveHeight(context))
        : height;

    final responsiveBorderRadius = isResponsive
        ? (borderRadius ??
              BorderRadius.circular(
                EnhancedTheme.getResponsiveBorderRadius(context, 12.0),
              ))
        : borderRadius;

    // If no image URL provided, show placeholder
    if (imageUrl == null || imageUrl!.isEmpty) {
      return _buildPlaceholder(
        context,
        responsiveWidth,
        responsiveHeight,
        responsiveBorderRadius,
      );
    }

    return Container(
      width: responsiveWidth,
      height: responsiveHeight,
      decoration: BoxDecoration(
        borderRadius: responsiveBorderRadius,
        color: backgroundColor ?? Colors.grey[100],
      ),
      child: ClipRRect(
        borderRadius: responsiveBorderRadius ?? BorderRadius.zero,
        child: Image.network(
          imageUrl!,
          width: responsiveWidth,
          height: responsiveHeight,
          fit: fit,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;

            return _buildLoadingWidget(
              context,
              loadingProgress,
              responsiveWidth,
              responsiveHeight,
              responsiveBorderRadius,
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return _buildErrorWidget(
              context,
              responsiveWidth,
              responsiveHeight,
              responsiveBorderRadius,
            );
          },
        ),
      ),
    );
  }

  double? _getResponsiveWidth(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // OnePlus Nord CE 2 specific width
    if (ResponsiveWrapper.isOnePlusNordCE2(context)) {
      return screenWidth * 0.9; // 90% of screen width
    }

    // Desktop width
    if (ResponsiveWrapper.isDesktop(context)) {
      return 300.0;
    }

    // Tablet width
    if (ResponsiveWrapper.isTablet(context)) {
      return 250.0;
    }

    // Mobile width
    return screenWidth * 0.8; // 80% of screen width
  }

  double? _getResponsiveHeight(BuildContext context) {
    // OnePlus Nord CE 2 specific height
    if (ResponsiveWrapper.isOnePlusNordCE2(context)) {
      return 200.0; // Optimal height for OnePlus Nord CE 2
    }

    // Desktop height
    if (ResponsiveWrapper.isDesktop(context)) {
      return 250.0;
    }

    // Tablet height
    if (ResponsiveWrapper.isTablet(context)) {
      return 220.0;
    }

    // Mobile height
    return 180.0;
  }

  Widget _buildPlaceholder(
    BuildContext context,
    double? width,
    double? height,
    BorderRadius? borderRadius,
  ) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.grey[100],
        borderRadius: borderRadius,
      ),
      child: placeholder ?? _buildDefaultPlaceholder(context),
    );
  }

  Widget _buildDefaultPlaceholder(BuildContext context) {
    final iconSize = EnhancedTheme.getResponsiveIconSize(context, 48.0);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image, size: iconSize, color: Colors.grey[400]),
          const SizedBox(height: 8),
          Text(
            'No Image',
            style: EnhancedTheme.getResponsiveBodyMedium(
              context,
            ).copyWith(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingWidget(
    BuildContext context,
    ImageChunkEvent loadingProgress,
    double? width,
    double? height,
    BorderRadius? borderRadius,
  ) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.grey[100],
        borderRadius: borderRadius,
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                  : null,
              valueColor: AlwaysStoppedAnimation<Color>(
                EnhancedTheme.primaryGreen,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Loading...',
              style: EnhancedTheme.getResponsiveBodySmall(
                context,
              ).copyWith(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget(
    BuildContext context,
    double? width,
    double? height,
    BorderRadius? borderRadius,
  ) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.grey[100],
        borderRadius: borderRadius,
      ),
      child: errorWidget ?? _buildDefaultErrorWidget(context),
    );
  }

  Widget _buildDefaultErrorWidget(BuildContext context) {
    final iconSize = EnhancedTheme.getResponsiveIconSize(context, 48.0);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: iconSize, color: Colors.grey[400]),
          const SizedBox(height: 8),
          Text(
            'Failed to load',
            style: EnhancedTheme.getResponsiveBodySmall(
              context,
            ).copyWith(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}

// ===== RESPONSIVE CIRCULAR IMAGE WIDGET =====
class ResponsiveCircularImageWidget extends StatelessWidget {
  final String? imageUrl;
  final double? radius;
  final Widget? placeholder;
  final Widget? errorWidget;
  final bool isResponsive;
  final Color? backgroundColor;

  const ResponsiveCircularImageWidget({
    super.key,
    this.imageUrl,
    this.radius,
    this.placeholder,
    this.errorWidget,
    this.isResponsive = true,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final responsiveRadius = isResponsive
        ? (radius ?? _getResponsiveRadius(context))
        : (radius ?? 28.0);

    return CircleAvatar(
      radius: responsiveRadius,
      backgroundColor: backgroundColor ?? Colors.grey[200],
      child: imageUrl != null && imageUrl!.isNotEmpty
          ? ClipOval(
              child: Image.network(
                imageUrl!,
                width: responsiveRadius * 2,
                height: responsiveRadius * 2,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return _buildLoadingWidget(context, responsiveRadius);
                },
                errorBuilder: (context, error, stackTrace) {
                  return _buildErrorWidget(context, responsiveRadius);
                },
              ),
            )
          : _buildPlaceholder(context, responsiveRadius),
    );
  }

  double _getResponsiveRadius(BuildContext context) {
    // OnePlus Nord CE 2 specific radius
    if (ResponsiveWrapper.isOnePlusNordCE2(context)) {
      return 30.0;
    }

    // Desktop radius
    if (ResponsiveWrapper.isDesktop(context)) {
      return 35.0;
    }

    // Tablet radius
    if (ResponsiveWrapper.isTablet(context)) {
      return 32.0;
    }

    // Mobile radius
    return 28.0;
  }

  Widget _buildPlaceholder(BuildContext context, double radius) {
    return placeholder ??
        Icon(Icons.person, size: radius, color: Colors.grey[400]);
  }

  Widget _buildLoadingWidget(BuildContext context, double radius) {
    return SizedBox(
      width: radius * 2,
      height: radius * 2,
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(EnhancedTheme.primaryGreen),
      ),
    );
  }

  Widget _buildErrorWidget(BuildContext context, double radius) {
    return errorWidget ??
        Icon(Icons.error_outline, size: radius, color: Colors.grey[400]);
  }
}
