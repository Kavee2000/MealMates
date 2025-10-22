// =============================================================================
// APP COLORS - DESIGN SYSTEM COLOR PALETTE
// =============================================================================
// This file defines the complete color palette for the MealMates application.
// The colors are organized by semantic meaning and usage patterns to ensure
// consistency across the entire application.
//
// COLOR ORGANIZATION:
// - Primary Colors: Main brand colors and primary actions
// - Secondary Colors: Supporting actions and secondary elements
// - Accent Colors: Highlighting and attention-grabbing elements
// - Semantic Colors: Success, warning, error states
// - Neutral Colors: Backgrounds, surfaces, and containers
// - Text Colors: Typography hierarchy and readability
// - Border Colors: Dividers and boundaries
// - Status Colors: Application state indicators
// - Gradient Colors: Multi-color visual effects
//
// DESIGN PRINCIPLES:
// - Accessibility: High contrast ratios for readability
// - Consistency: Unified color usage across components
// - Semantic: Colors convey meaning (green=success, red=error)
// - Brand Identity: Primary colors reflect app personality
// =============================================================================

import 'package:flutter/material.dart';

class AppColors {
  // ===== PRIMARY COLORS =====
  // Main brand colors used for primary actions, buttons, and key UI elements
  // These colors represent the core identity of the MealMates app

  /// Main brand color - used for primary buttons, links, and key UI elements
  static const Color primary = Color(
    0xFF2E7D32,
  ); // Material Design Green 800 - More professional

  /// Darker variant of primary - used for hover states and pressed buttons
  static const Color primaryDark = Color(
    0xFF1B5E20,
  ); // Material Design Green 900 - Darker for contrast

  /// Lighter variant of primary - used for backgrounds and subtle accents
  static const Color primaryLight = Color(
    0xFF4CAF50,
  ); // Material Design Green 500 - Brighter for backgrounds

  // ===== SECONDARY COLORS =====
  // Supporting colors for secondary actions, links, and complementary elements
  // These provide visual hierarchy and variety without competing with primary colors

  /// Secondary brand color - used for secondary actions and supporting elements
  static const Color secondary = Color(
    0xFF1976D2,
  ); // Material Design Blue 700 - More professional

  /// Darker variant of secondary - used for hover states and emphasis
  static const Color secondaryDark = Color(
    0xFF0D47A1,
  ); // Material Design Blue 900 - Darker for contrast

  /// Lighter variant of secondary - used for backgrounds and subtle accents
  static const Color secondaryLight = Color(
    0xFF2196F3,
  ); // Material Design Blue 500 - Brighter for backgrounds

  // ===== ACCENT COLORS =====
  // Highlighting colors for special attention, notifications, and emphasis
  // These colors draw attention without being overwhelming

  /// Accent color - used for highlights, notifications, and special elements
  static const Color accent = Color(0xFFFF9800); // Material Design Orange 500

  /// Darker variant of accent - used for hover states and emphasis
  static const Color accentDark = Color(
    0xFFF57C00,
  ); // Material Design Orange 700

  /// Lighter variant of accent - used for backgrounds and subtle highlights
  static const Color accentLight = Color(
    0xFFFFB74D,
  ); // Material Design Orange 300

  // ===== SEMANTIC COLORS =====
  // Colors that convey specific meanings and states to users
  // These colors help users understand the status and importance of information

  // Success Colors - Positive outcomes and completed actions
  /// Success color - used for successful actions, confirmations, and positive feedback
  static const Color success = Color(0xFF4CAF50); // Same as primary green

  /// Light success color - used for success backgrounds and subtle indicators
  static const Color successLight = Color(0xFF81C784); // Same as primaryLight

  // Warning Colors - Caution and attention required
  /// Warning color - used for warnings, pending actions, and attention-grabbing elements
  static const Color warning = Color(0xFFFF9800); // Same as accent orange

  /// Light warning color - used for warning backgrounds and subtle indicators
  static const Color warningLight = Color(0xFFFFB74D); // Same as accentLight

  // Error Colors - Problems and failed actions
  /// Error color - used for errors, failures, and critical issues
  static const Color error = Color(0xFFF44336); // Material Design Red 500

  /// Light error color - used for error backgrounds and subtle indicators
  static const Color errorLight = Color(0xFFE57373); // Material Design Red 300

  // ===== NEUTRAL COLORS =====
  // Background and surface colors that provide structure and hierarchy
  // These colors create the foundation for content and components

  /// Main app background color - the base color behind all content
  static const Color background = Color(
    0xFFF8F9FA,
  ); // Slightly warmer light gray

  /// Surface color - used for cards, dialogs, and elevated components
  static const Color surface = Color(0xFFFFFFFF); // Pure white

  /// Card background color - used for individual content containers
  static const Color card = Color(0xFFFFFFFF); // Same as surface

  // ===== TEXT COLORS =====
  // Typography colors that ensure readability and hierarchy
  // These colors create clear contrast and visual structure

  /// Primary text color - used for main headings and important text
  static const Color textPrimary = Color(
    0xFF1A1A1A,
  ); // Darker for better contrast

  /// Secondary text color - used for subtitles and less important text
  static const Color textSecondary = Color(0xFF6B7280); // Better contrast gray

  /// Hint text color - used for placeholder text and subtle information
  static const Color textHint = Color(0xFF9CA3AF); // Better contrast light gray

  /// Disabled text color - used for inactive or unavailable text
  static const Color textDisabled = Color(
    0xFFBDBDBD,
  ); // Same as hint, indicates disabled state

  // ===== BORDER COLORS =====
  // Colors for boundaries, dividers, and visual separation
  // These colors create structure without being distracting

  /// Standard border color - used for input fields, cards, and component boundaries
  static const Color border = Color(0xFFE5E7EB); // Better contrast border

  /// Light border color - used for subtle separators and gentle boundaries
  static const Color borderLight = Color(
    0xFFF3F4F6,
  ); // Better contrast light border

  // ===== DIVIDER COLORS =====
  // Colors for horizontal and vertical separators

  /// Divider color - used for separating content sections and list items
  static const Color divider = Color(
    0xFFE0E0E0,
  ); // Same as border for consistency

  // ===== OVERLAY COLORS =====
  // Semi-transparent colors for overlays, modals, and dimming effects
  // These colors create depth and focus without blocking content

  /// Standard overlay color - used for modal backgrounds and dimming effects
  static const Color overlay = Color(0x80000000); // 50% transparent black

  /// Light overlay color - used for subtle dimming and focus effects
  static const Color overlayLight = Color(0x40000000); // 25% transparent black

  // ===== RATING COLORS =====
  // Colors for rating systems, stars, and evaluation displays

  /// Rating color - used for filled stars and positive ratings
  static const Color rating = Color(0xFFFFD700); // Gold color for ratings

  /// Empty rating color - used for unfilled stars and neutral ratings
  static const Color ratingEmpty = Color(
    0xFFE0E0E0,
  ); // Light gray for empty ratings

  // ===== STATUS COLORS =====
  // Colors that indicate the current state or status of items
  // These colors help users quickly understand the condition of content

  /// Available status - used for items that are ready for use or pickup
  static const Color statusAvailable = Color(0xFF4CAF50); // Green for available

  /// Reserved status - used for items that are temporarily held or pending
  static const Color statusReserved = Color(0xFFFF9800); // Orange for reserved

  /// Completed status - used for finished transactions or fulfilled requests
  static const Color statusCompleted = Color(0xFF2196F3); // Blue for completed

  /// Expired status - used for items that are no longer valid or available
  static const Color statusExpired = Color(0xFFF44336); // Red for expired

  // ===== ROLE-SPECIFIC COLORS =====
  // Colors that distinguish between different user roles in the app

  /// Donor color - used to identify donor-specific elements and actions
  static const Color donor = Color(0xFF4CAF50); // Green for donors (giving)

  /// Recipient color - used to identify recipient-specific elements and actions
  static const Color recipient = Color(
    0xFF2196F3,
  ); // Blue for recipients (receiving)

  // ===== GRADIENT COLORS =====
  // Pre-defined gradients for visual effects and enhanced aesthetics
  // These gradients provide depth and visual interest to key elements

  /// Primary gradient - used for hero sections, important buttons, and key UI elements
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryDark], // From light to dark green
    begin: Alignment.topLeft, // Top-left starting point
    end: Alignment.bottomRight, // Bottom-right ending point
  );

  /// Secondary gradient - used for secondary elements and supporting UI components
  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [secondary, secondaryDark], // From light to dark blue
    begin: Alignment.topLeft, // Top-left starting point
    end: Alignment.bottomRight, // Bottom-right ending point
  );

  /// Accent gradient - used for highlights, notifications, and special elements
  static const LinearGradient accentGradient = LinearGradient(
    colors: [accent, accentDark], // From light to dark orange
    begin: Alignment.topLeft, // Top-left starting point
    end: Alignment.bottomRight, // Bottom-right ending point
  );

  // ===== LEGACY COLOR REFERENCES =====
  // These properties are maintained for backward compatibility
  // They reference the same colors as the primary and secondary constants

  /// Legacy reference to primary color for backward compatibility
  static Color? primaryColor = primary;

  /// Legacy reference to secondary color for backward compatibility
  static Color? secondaryColor = secondary;
}
