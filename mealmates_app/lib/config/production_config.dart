// =============================================================================
// PRODUCTION CONFIGURATION - FINAL BUILD SETTINGS
// =============================================================================
// This file contains the final production configuration for the MealMates app.
// It ensures optimal performance, security, and user experience in production.
//
// KEY FEATURES:
// - Production-optimized settings
// - Security configurations
// - Performance optimizations
// - Error handling for production
// =============================================================================

import 'app_config.dart'; 

class ProductionConfig {
  // ===== PRODUCTION OVERRIDES =====
  // Override development settings for production

  /// Force production mode regardless of build type
  static const bool forceProductionMode = true;

  /// Disable all debug features in production
  static const bool enableDebugFeatures = false;

  /// Enable production error reporting
  static const bool enableProductionErrorReporting = true;

  /// Enable performance monitoring in production
  static const bool enableProductionPerformanceMonitoring = true;

  /// Enable analytics in production
  static const bool enableProductionAnalytics = true;

  // ===== SECURITY CONFIGURATION =====
  // Security settings for production environment

  /// Enable secure storage for sensitive data
  static const bool enableSecureStorage = true;

  /// Enable certificate pinning for API calls
  static const bool enableCertificatePinning = true;

  /// Enable biometric authentication
  static const bool enableBiometricAuth = true;

  /// Session timeout in minutes
  static const int sessionTimeoutMinutes = 30;

  // ===== PERFORMANCE CONFIGURATION =====
  // Performance optimizations for production

  /// Enable image caching
  static const bool enableImageCaching = true;

  /// Enable data compression
  static const bool enableDataCompression = true;

  /// Enable lazy loading
  static const bool enableLazyLoading = true;

  /// Cache size limit in MB
  static const int cacheSizeLimitMB = 100;

  // ===== NETWORK CONFIGURATION =====
  // Network settings for production

  /// API base URL for production
  static const String productionApiUrl = 'https://api.mealmates.com';

  /// CDN URL for assets
  static const String cdnUrl = 'https://cdn.mealmates.com';

  /// Request timeout in seconds
  static const int requestTimeoutSeconds = 30;

  /// Retry attempts for failed requests
  static const int maxRetryAttempts = 3;

  // ===== FEATURE FLAGS =====
  // Feature toggles for production

  /// Enable push notifications
  static const bool enablePushNotifications = true;

  /// Enable location services
  static const bool enableLocationServices = true;

  /// Enable camera features
  static const bool enableCameraFeatures = true;

  /// Enable offline mode
  static const bool enableOfflineMode = true;

  // ===== UI CONFIGURATION =====
  // UI settings for production

  /// Enable animations
  static const bool enableAnimations = true;

  /// Animation duration multiplier (1.0 = normal speed)
  static const double animationSpeedMultiplier = 1.0;

  /// Enable haptic feedback
  static const bool enableHapticFeedback = true;

  /// Enable smooth scrolling
  static const bool enableSmoothScrolling = true;

  // ===== MONITORING CONFIGURATION =====
  // Monitoring and analytics settings

  /// Enable crash reporting
  static const bool enableCrashReporting = true;

  /// Enable performance monitoring
  static const bool enablePerformanceMonitoring = true;

  /// Enable user analytics
  static const bool enableUserAnalytics = true;

  /// Enable app usage tracking
  static const bool enableUsageTracking = true;

  // ===== VALIDATION METHODS =====
  // Methods to validate production configuration

  /// Validate that all required settings are configured
  static bool validateConfiguration() {
    // Check critical settings
    if (productionApiUrl.isEmpty) return false;
    if (requestTimeoutSeconds <= 0) return false;
    if (maxRetryAttempts <= 0) return false;
    if (sessionTimeoutMinutes <= 0) return false;
    if (cacheSizeLimitMB <= 0) return false;

    return true;
  }

  /// Get configuration summary for debugging
  static Map<String, dynamic> getConfigurationSummary() {
    return {
      'productionMode': forceProductionMode,
      'debugFeatures': enableDebugFeatures,
      'errorReporting': enableProductionErrorReporting,
      'performanceMonitoring': enableProductionPerformanceMonitoring,
      'analytics': enableProductionAnalytics,
      'secureStorage': enableSecureStorage,
      'imageCaching': enableImageCaching,
      'pushNotifications': enablePushNotifications,
      'locationServices': enableLocationServices,
      'offlineMode': enableOfflineMode,
      'animations': enableAnimations,
      'crashReporting': enableCrashReporting,
    };
  }
}

// ===== PRODUCTION LOGGER =====
// Enhanced logging for production environment

class ProductionLogger {
  /// Log production events
  static void logEvent(String event, Map<String, dynamic>? data) {
    if (ProductionConfig.enableUserAnalytics) {
      // Log to analytics service
      AppLogger.info('EVENT: $event - Data: $data');
    }
  }

  /// Log user actions
  static void logUserAction(String action, String? userId) {
    if (ProductionConfig.enableUserAnalytics) {
      AppLogger.info('USER_ACTION: $action - User: $userId');
    }
  }

  /// Log performance metrics
  static void logPerformance(String metric, double value, String unit) {
    if (ProductionConfig.enablePerformanceMonitoring) {
      AppLogger.info('PERFORMANCE: $metric = $value $unit');
    }
  }

  /// Log error with context
  static void logError(String error, String? context, dynamic details) {
    if (ProductionConfig.enableCrashReporting) {
      AppLogger.error('ERROR: $error - Context: $context - Details: $details');
    }
  }

  /// Log security events
  static void logSecurityEvent(String event, String? userId) {
    AppLogger.warning('SECURITY: $event - User: $userId');
  }
}
