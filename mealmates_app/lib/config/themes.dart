// =============================================================================
// APP THEMES - MATERIAL DESIGN THEME CONFIGURATION
// =============================================================================
// This file defines the complete Material Design theme configuration for the
// MealMates application, including both light and dark themes.
//
// THEME FEATURES:
// - Material 3 design system implementation
// - Comprehensive color scheme definitions
// - Custom component themes (buttons, inputs, cards, etc.)
// - Consistent spacing and typography
// - Accessibility-friendly color contrasts
// - Platform-agnostic design language
//
// USAGE:
// - Light theme: Default theme for most users
// - Dark theme: Alternative theme for low-light environments
// - Theme switching: Controlled by ThemeProvider in main.dart
// =============================================================================

import 'package:flutter/material.dart';
import 'colors.dart';

class AppThemes {
  // =============================================================================
  // LIGHT THEME - DEFAULT APPLICATION THEME
  // =============================================================================
  // The light theme provides a clean, modern appearance with:
  // - Bright backgrounds and surfaces
  // - High contrast text for readability
  // - Vibrant primary colors for interactive elements
  // - Subtle shadows and elevations for depth
  // =============================================================================
  static ThemeData lightTheme = ThemeData(
    // Enable Material 3 design system for modern UI components
    useMaterial3: true,

    // Set brightness to light mode
    brightness: Brightness.light,

    // ===== COLOR SCHEME CONFIGURATION =====
    // Define the primary color palette and semantic colors
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary, // Main brand color for buttons, links
      primaryContainer:
          AppColors.primaryLight, // Lighter variant for containers
      secondary: AppColors.secondary, // Secondary actions and accents
      secondaryContainer: AppColors.secondaryLight, // Lighter secondary variant
      surface: AppColors.surface, // Card and dialog backgrounds
      error: AppColors.error, // Error states and validation
      onPrimary: Colors.white, // Text/icons on primary color
      onSecondary: Colors.white, // Text/icons on secondary color
      onSurface: AppColors.textPrimary, // Primary text on surfaces
      onError: Colors.white, // Text/icons on error color
    ),

    // ===== APP BAR THEME =====
    // Configuration for the top application bar
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primary, // Primary color background
      foregroundColor: Colors.white, // White text and icons
      elevation: 2, // Subtle shadow for depth
      centerTitle: true, // Center the title text
      titleTextStyle: TextStyle(
        fontSize: 20, // Large, readable title
        fontWeight: FontWeight.w700, // Bold weight for better hierarchy
        color: Colors.white, // White title text
        letterSpacing: 0.5, // Better letter spacing
      ),
    ),

    // ===== CARD THEME =====
    // Styling for card components throughout the app
    cardTheme: CardThemeData(
      color: AppColors.card, // Card background color
      elevation: 4, // Enhanced shadow for better depth
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          16,
        ), // More rounded corners for modern look
      ),
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ), // Consistent spacing
    ),

    // ===== ELEVATED BUTTON THEME =====
    // Primary action buttons with filled background
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary, // Primary color background
        foregroundColor: Colors.white, // White text and icons
        elevation: 3, // Enhanced shadow
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 14,
        ), // More comfortable touch target
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12), // More rounded corners
        ),
        textStyle: const TextStyle(
          fontSize: 16, // Readable button text
          fontWeight: FontWeight.w700, // Bold weight for better hierarchy
          letterSpacing: 0.5, // Better letter spacing
        ),
      ),
    ),

    // ===== OUTLINED BUTTON THEME =====
    // Secondary action buttons with outlined style
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary, // Primary color text and border
        side: const BorderSide(
          color: AppColors.primary,
          width: 2,
        ), // Thicker border
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 14,
        ), // Consistent with elevated buttons
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12), // More rounded corners
        ),
        textStyle: const TextStyle(
          fontSize: 16, // Readable button text
          fontWeight: FontWeight.w700, // Bold weight for better hierarchy
          letterSpacing: 0.5, // Better letter spacing
        ),
      ),
    ),

    // ===== TEXT BUTTON THEME =====
    // Tertiary action buttons with minimal styling
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary, // Primary color text
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ), // Compact padding
        textStyle: const TextStyle(
          fontSize: 14, // Smaller text for secondary actions
          fontWeight: FontWeight.w500, // Medium weight
        ),
      ),
    ),

    // ===== INPUT DECORATION THEME =====
    // Styling for text input fields and form elements
    inputDecorationTheme: InputDecorationTheme(
      filled: true, // Fill background for better visibility
      fillColor: AppColors.surface, // Surface color background
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8), // Rounded corners
        borderSide: const BorderSide(color: AppColors.border), // Default border
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8), // Rounded corners
        borderSide: const BorderSide(
          color: AppColors.border,
        ), // Normal state border
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8), // Rounded corners
        borderSide: const BorderSide(
          color: AppColors.primary,
          width: 2,
        ), // Focused state with primary color
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8), // Rounded corners
        borderSide: const BorderSide(
          color: AppColors.error,
        ), // Error state border
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8), // Rounded corners
        borderSide: const BorderSide(
          color: AppColors.error,
          width: 2,
        ), // Focused error state
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ), // Comfortable input padding
      labelStyle: const TextStyle(
        color: AppColors.textSecondary,
      ), // Secondary text for labels
      hintStyle: const TextStyle(
        color: AppColors.textHint,
      ), // Muted text for hints
    ),

    // ===== BOTTOM NAVIGATION BAR THEME =====
    // Styling for the bottom navigation bar
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.surface, // Surface color background
      selectedItemColor: AppColors.primary, // Primary color for selected items
      unselectedItemColor:
          AppColors.textSecondary, // Secondary color for unselected items
      type:
          BottomNavigationBarType.fixed, // Fixed layout for consistent spacing
      elevation: 8, // Shadow for depth
    ),

    // ===== FLOATING ACTION BUTTON THEME =====
    // Styling for floating action buttons
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary, // Primary color background
      foregroundColor: Colors.white, // White icon
      elevation: 4, // Prominent shadow
    ),

    // ===== CHIP THEME =====
    // Styling for chip components (tags, filters, etc.)
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.primaryLight.withValues(
        alpha: 0.1,
      ), // Subtle primary color background
      selectedColor: AppColors.primary, // Primary color when selected
      disabledColor: AppColors.textDisabled, // Muted color when disabled
      labelStyle: const TextStyle(
        color: AppColors.textPrimary,
      ), // Primary text color
      secondaryLabelStyle: const TextStyle(
        color: Colors.white,
      ), // Secondary text color
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ), // Comfortable padding
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20), // Pill-shaped design
      ),
    ),

    // ===== SWITCH THEME =====
    // Styling for toggle switches
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.primary; // Primary color when selected
        }
        return AppColors.textDisabled; // Muted color when unselected
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.primaryLight; // Light primary color for track
        }
        return AppColors.border; // Border color for unselected track
      }),
    ),

    // ===== SLIDER THEME =====
    // Styling for slider components
    sliderTheme: SliderThemeData(
      activeTrackColor: AppColors.primary, // Primary color for active track
      inactiveTrackColor: AppColors.border, // Border color for inactive track
      thumbColor: AppColors.primary, // Primary color for thumb
      overlayColor: AppColors.primary.withValues(
        alpha: 0.2,
      ), // Subtle overlay on touch
    ),

    // ===== PROGRESS INDICATOR THEME =====
    // Styling for loading and progress indicators
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary, // Primary color for progress
      linearTrackColor: AppColors.border, // Border color for track
    ),

    // ===== DIVIDER THEME =====
    // Styling for horizontal dividers
    dividerTheme: const DividerThemeData(
      color: AppColors.divider, // Subtle divider color
      thickness: 1, // Thin divider line
      space: 1, // Minimal spacing
    ),

    // ===== LIST TILE THEME =====
    // Styling for list items and tiles
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ), // Consistent padding
      titleTextStyle: TextStyle(
        fontSize: 16, // Readable title text
        fontWeight: FontWeight.w500, // Medium weight
        color: AppColors.textPrimary, // Primary text color
      ),
      subtitleTextStyle: TextStyle(
        fontSize: 14, // Smaller subtitle text
        color: AppColors.textSecondary, // Secondary text color
      ),
    ),

    // ===== DIALOG THEME =====
    // Styling for modal dialogs and alerts
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface, // Surface color background
      elevation: 8, // Prominent shadow for modals
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12), // Rounded corners
      ),
      titleTextStyle: const TextStyle(
        fontSize: 18, // Large dialog title
        fontWeight: FontWeight.w600, // Semi-bold weight
        color: AppColors.textPrimary, // Primary text color
      ),
      contentTextStyle: const TextStyle(
        fontSize: 14, // Readable content text
        color: AppColors.textSecondary, // Secondary text color
      ),
    ),

    // ===== SNACK BAR THEME =====
    // Styling for temporary notification messages
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.textPrimary, // High contrast background
      contentTextStyle: const TextStyle(
        color: Colors.white,
      ), // White text for readability
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8), // Rounded corners
      ),
      behavior: SnackBarBehavior.floating, // Floating appearance
    ),

    // ===== BOTTOM SHEET THEME =====
    // Styling for bottom sheet modals
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface, // Surface color background
      elevation: 8, // Prominent shadow
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16),
        ), // Rounded top corners
      ),
    ),
  );

  // =============================================================================
  // DARK THEME - ALTERNATIVE APPLICATION THEME
  // =============================================================================
  // The dark theme provides a comfortable viewing experience in low-light
  // environments with:
  // - Dark backgrounds and surfaces
  // - High contrast text for readability
  // - Consistent primary colors for interactive elements
  // - Reduced eye strain in dark environments
  // =============================================================================
  static ThemeData darkTheme = ThemeData(
    // Enable Material 3 design system for modern UI components
    useMaterial3: true,

    // Set brightness to dark mode
    brightness: Brightness.dark,

    // ===== COLOR SCHEME CONFIGURATION =====
    // Define the dark color palette with appropriate contrasts
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary, // Same primary color for consistency
      primaryContainer: AppColors.primaryDark, // Darker variant for containers
      secondary: AppColors.secondary, // Same secondary color
      secondaryContainer: AppColors.secondaryDark, // Darker secondary variant
      surface: Color(
        0xFF121212,
      ), // Dark surface color (Material Design standard)
      error: AppColors.error, // Same error color
      onPrimary: Colors.white, // White text/icons on primary color
      onSecondary: Colors.white, // White text/icons on secondary color
      onSurface: Colors.white, // White text on dark surfaces
      onError: Colors.white, // White text/icons on error color
    ),

    // ===== APP BAR THEME =====
    // Dark app bar with consistent styling
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF121212), // Dark surface color
      foregroundColor: Colors.white, // White text and icons
      elevation: 0, // No shadow for flat design
      centerTitle: true, // Center the title text
      titleTextStyle: TextStyle(
        fontSize: 20, // Large, readable title
        fontWeight: FontWeight.w600, // Semi-bold weight
        color: Colors.white, // White title text
      ),
    ),

    // ===== CARD THEME =====
    // Dark cards with subtle contrast
    cardTheme: CardThemeData(
      color: const Color(0xFF1E1E1E), // Slightly lighter than background
      elevation: 2, // Subtle shadow for depth
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12), // Rounded corners
      ),
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ), // Consistent spacing
    ),

    // ===== ELEVATED BUTTON THEME =====
    // Same button styling for consistency across themes
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary, // Same primary color
        foregroundColor: Colors.white, // White text and icons
        elevation: 2, // Subtle shadow
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 12,
        ), // Same padding
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8), // Rounded corners
        ),
        textStyle: const TextStyle(
          fontSize: 16, // Same text size
          fontWeight: FontWeight.w600, // Same weight
        ),
      ),
    ),

    // ===== OUTLINED BUTTON THEME =====
    // Same outlined button styling
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary, // Same primary color
        side: const BorderSide(color: AppColors.primary), // Same border
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 12,
        ), // Same padding
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8), // Rounded corners
        ),
        textStyle: const TextStyle(
          fontSize: 16, // Same text size
          fontWeight: FontWeight.w600, // Same weight
        ),
      ),
    ),

    // ===== TEXT BUTTON THEME =====
    // Same text button styling
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary, // Same primary color
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ), // Same padding
        textStyle: const TextStyle(
          fontSize: 14, // Same text size
          fontWeight: FontWeight.w500, // Same weight
        ),
      ),
    ),

    // ===== INPUT DECORATION THEME =====
    // Dark input fields with appropriate contrasts
    inputDecorationTheme: InputDecorationTheme(
      filled: true, // Fill background for visibility
      fillColor: const Color(0xFF1E1E1E), // Dark surface color
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8), // Rounded corners
        borderSide: const BorderSide(color: Color(0xFF424242)), // Dark border
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8), // Rounded corners
        borderSide: const BorderSide(color: Color(0xFF424242)), // Dark border
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8), // Rounded corners
        borderSide: const BorderSide(
          color: AppColors.primary,
          width: 2,
        ), // Primary color focus
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8), // Rounded corners
        borderSide: const BorderSide(color: AppColors.error), // Error color
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8), // Rounded corners
        borderSide: const BorderSide(
          color: AppColors.error,
          width: 2,
        ), // Error focus
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ), // Same padding
      labelStyle: const TextStyle(
        color: Colors.white70,
      ), // Muted white for labels
      hintStyle: const TextStyle(
        color: Colors.white54,
      ), // More muted white for hints
    ),

    // ===== BOTTOM NAVIGATION BAR THEME =====
    // Dark navigation bar
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color(0xFF121212), // Dark surface color
      selectedItemColor: AppColors.primary, // Primary color for selected items
      unselectedItemColor: Colors.white70, // Muted white for unselected items
      type: BottomNavigationBarType.fixed, // Fixed layout
      elevation: 8, // Shadow for depth
    ),

    // ===== FLOATING ACTION BUTTON THEME =====
    // Same FAB styling for consistency
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary, // Same primary color
      foregroundColor: Colors.white, // White icon
      elevation: 4, // Same shadow
    ),

    // ===== CHIP THEME =====
    // Dark chips with appropriate contrasts
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.primaryDark.withValues(
        alpha: 0.3,
      ), // Dark primary background
      selectedColor: AppColors.primary, // Same primary color when selected
      disabledColor: Colors.white24, // Muted white when disabled
      labelStyle: const TextStyle(color: Colors.white), // White text
      secondaryLabelStyle: const TextStyle(
        color: Colors.white,
      ), // White secondary text
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ), // Same padding
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20), // Same pill shape
      ),
    ),

    // ===== SWITCH THEME =====
    // Dark switches with appropriate contrasts
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.primary; // Same primary color
        }
        return Colors.white70; // Muted white when unselected
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.primaryDark; // Dark primary color for track
        }
        return Colors.white24; // Very muted white for unselected track
      }),
    ),

    // ===== SLIDER THEME =====
    // Dark sliders with appropriate contrasts
    sliderTheme: SliderThemeData(
      activeTrackColor: AppColors.primary, // Same primary color
      inactiveTrackColor: Colors.white24, // Muted white for inactive track
      thumbColor: AppColors.primary, // Same primary color for thumb
      overlayColor: AppColors.primary.withValues(alpha: 0.2), // Same overlay
    ),

    // ===== PROGRESS INDICATOR THEME =====
    // Same progress indicators for consistency
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary, // Same primary color
      linearTrackColor: Colors.white24, // Muted white for track
    ),

    // ===== DIVIDER THEME =====
    // Dark dividers with appropriate contrast
    dividerTheme: const DividerThemeData(
      color: Colors.white24, // Muted white for dividers
      thickness: 1, // Same thickness
      space: 1, // Same spacing
    ),

    // ===== LIST TILE THEME =====
    // Dark list tiles with appropriate contrasts
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ), // Same padding
      titleTextStyle: TextStyle(
        fontSize: 16, // Same text size
        fontWeight: FontWeight.w500, // Same weight
        color: Colors.white, // White text for dark theme
      ),
      subtitleTextStyle: TextStyle(
        fontSize: 14, // Same text size
        color: Colors.white70, // Muted white for subtitles
      ),
    ),

    // ===== DIALOG THEME =====
    // Dark dialogs with appropriate contrasts
    dialogTheme: DialogThemeData(
      backgroundColor: const Color(0xFF1E1E1E), // Dark surface color
      elevation: 8, // Same shadow
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12), // Same rounded corners
      ),
      titleTextStyle: const TextStyle(
        fontSize: 18, // Same text size
        fontWeight: FontWeight.w600, // Same weight
        color: Colors.white, // White text for dark theme
      ),
      contentTextStyle: const TextStyle(
        fontSize: 14, // Same text size
        color: Colors.white70, // Muted white for content
      ),
    ),

    // ===== SNACK BAR THEME =====
    // Dark snack bars with inverted colors for readability
    snackBarTheme: SnackBarThemeData(
      backgroundColor: Colors.white, // White background for contrast
      contentTextStyle: const TextStyle(
        color: Colors.black,
      ), // Black text for readability
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8), // Same rounded corners
      ),
      behavior: SnackBarBehavior.floating, // Same floating behavior
    ),

    // ===== BOTTOM SHEET THEME =====
    // Dark bottom sheets with appropriate contrasts
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Color(0xFF1E1E1E), // Dark surface color
      elevation: 8, // Same shadow
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16),
        ), // Same rounded top corners
      ),
    ),
  );
}
