// =============================================================================
// CUSTOM BUTTON - REUSABLE BUTTON WIDGET
// =============================================================================
// This widget provides a customizable button with responsive design,
// loading states, and various styling options.
//
// KEY FEATURES:
// - Responsive design for different screen sizes
// - Loading state with spinner
// - Customizable colors and dimensions
// - Icon support
// - Border radius customization
// - Disabled state handling
//
// ===== VIVA TIP: EASY CHANGES FOR PANEL =====
// - Default height: Line 36 (change 50.0 to different height)
// - Default border radius: Line 41 (change 25.0 to different radius)
// - Default icon size: Line 45 (change 20.0 to different size)
// - Default font size: Line 49 (change 16.0 to different size)
// - Button colors: Lines 22-23 (change default colors)
// - Add new properties: Add new customization options
// =============================================================================

import 'package:flutter/material.dart';
import '../config/enhanced_theme.dart';
import 'responsive_wrapper.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final double? height;
  final double? borderRadius;
  final IconData? icon;
  final bool isResponsive;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading =
        false, // VIVA TIP: CHANGE THIS - Default loading state (can change to true for auto-loading)
    this.backgroundColor,
    this.textColor,
    this.width,
    this.height,
    this.borderRadius,
    this.icon,
    this.isResponsive = true,
  });

  @override
  Widget build(BuildContext context) {
    // Get responsive dimensions
    final responsiveHeight = isResponsive
        ? (height ?? EnhancedTheme.getResponsiveButtonHeight(context))
        : (height ??
              50.0); // VIVA TIP: CHANGE THIS - Default button height (can change to 40.0, 60.0, etc.)

    final responsiveBorderRadius = isResponsive
        ? (borderRadius ??
              EnhancedTheme.getResponsiveBorderRadius(context, 25.0))
        : (borderRadius ?? 25.0);

    final responsiveIconSize = isResponsive
        ? EnhancedTheme.getResponsiveIconSize(context, 20.0)
        : 20.0;

    final responsiveFontSize = isResponsive
        ? EnhancedTheme.getResponsiveFontSize(context, 16.0)
        : 16.0;

    return SizedBox(
      width: width ?? double.infinity,
      height: responsiveHeight,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              backgroundColor ?? Theme.of(context).colorScheme.primary,
          foregroundColor: textColor ?? Theme.of(context).colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(responsiveBorderRadius),
          ),
          elevation: 2,
          shadowColor:
              (backgroundColor ?? Theme.of(context).colorScheme.primary)
                  .withValues(alpha: 0.3),
          // Ensure minimum touch target size for accessibility
          minimumSize: Size(0, responsiveHeight),
        ),
        child: isLoading
            ? SizedBox(
                width: responsiveIconSize,
                height: responsiveIconSize,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    textColor ?? Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: responsiveIconSize),
                    SizedBox(
                      width: ResponsiveWrapper.getResponsiveSpacing(
                        context,
                        baseSpacing: 8.0,
                      ),
                    ),
                  ],
                  Flexible(
                    child: Text(
                      text,
                      style: TextStyle(
                        fontSize: responsiveFontSize,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
