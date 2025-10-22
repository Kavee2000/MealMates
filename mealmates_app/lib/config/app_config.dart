// =============================================================================
// APP CONFIGURATION - PRODUCTION SETTINGS
// =============================================================================
// This file contains configuration settings for different environments
// (development, staging, production) to ensure proper app behavior.
//
// KEY FEATURES:
// - Environment-specific settings
// - Debug mode configuration
// - Performance optimizations
// - Error handling settings
// =============================================================================

import 'package:flutter/foundation.dart';

class AppConfig {
  // ===== DEBUG CONFIGURATION =====
  // Controls debug features and logging

  /// Whether the app is running in debug mode
  static const bool isDebugMode =
      bool.fromEnvironment('dart.vm.product') == false;

  /// Whether to show debug logs in console (disabled in production)
  static const bool showDebugLogs = false;

  /// Whether to show debug UI elements
  static const bool showDebugUI = isDebugMode;

  // ===== PERFORMANCE CONFIGURATION =====
  // Settings for optimal app performance

  /// Timeout for role loading operations (milliseconds)
  static const int roleLoadingTimeoutMs = 5000;

  /// Timeout for authentication operations (milliseconds)
  static const int authTimeoutMs = 10000;

  /// Timeout for network operations (milliseconds)
  static const int networkTimeoutMs = 15000;

  /// Maximum retry attempts for failed operations
  static const int maxRetryAttempts = 3;

  // ===== NAVIGATION CONFIGURATION =====
  // Settings for navigation and routing

  /// Default splash screen duration (seconds)
  static const int splashDurationSeconds = 2;

  /// Animation duration for screen transitions (milliseconds)
  static const int animationDurationMs = 300;

  // ===== FIREBASE CONFIGURATION =====
  // Settings for Firebase operations

  /// Whether to enable Firebase analytics
  static const bool enableAnalytics = !isDebugMode;

  /// Whether to enable crashlytics
  static const bool enableCrashlytics = !isDebugMode;

  /// Whether to enable performance monitoring
  static const bool enablePerformanceMonitoring = !isDebugMode;

  // ===== UI CONFIGURATION =====
  // Settings for user interface

  /// Whether to show loading indicators
  static const bool showLoadingIndicators = true;

  /// Whether to enable haptic feedback
  static const bool enableHapticFeedback = true;

  /// Whether to enable smooth scrolling
  static const bool enableSmoothScrolling = true;

  // ===== ERROR HANDLING CONFIGURATION =====
  // Settings for error handling and recovery

  /// Whether to show detailed error messages
  static const bool showDetailedErrors = isDebugMode;

  /// Whether to enable error reporting
  static const bool enableErrorReporting = !isDebugMode;

  /// Whether to show error dialogs
  static const bool showErrorDialogs = true;

  // ===== DEVELOPMENT TOOLS =====
  // Tools and utilities for development

  /// Whether to enable developer menu
  static const bool enableDeveloperMenu = isDebugMode;

  /// Whether to show performance overlay
  static const bool showPerformanceOverlay = false;

  /// Whether to enable inspector
  static const bool enableInspector = isDebugMode;
}

// ===== LOGGING UTILITIES =====
// Centralized logging for consistent debug output

class AppLogger {
  /// Log debug messages (only in debug mode)
  static void debug(String message) {
    // Production-ready: No debug output in release builds
    if (kDebugMode) {
      debugPrint('DEBUG: $message');
    }
  }

  /// Log info messages
  static void info(String message) {
    // Production-ready: No debug output in release builds
    if (kDebugMode) {
      debugPrint('INFO: $message');
    }
  }

  /// Log warning messages
  static void warning(String message) {
    // Production-ready: Only log warnings in debug mode
    if (kDebugMode) {
      debugPrint('WARNING: $message');
    }
  }

  /// Log error messages
  static void error(String message, [dynamic error, StackTrace? stackTrace]) {
    // Production-ready: Only log errors in debug mode
    if (kDebugMode) {
      debugPrint('ERROR: $message');
      if (error != null) {
        debugPrint('Error details: $error');
      }
      if (stackTrace != null) {
        debugPrint('Stack trace: $stackTrace');
      }
    }
  }
}
