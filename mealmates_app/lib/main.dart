
// MEALMATES APP - MAIN ENTRY POINT

// This file serves as the main entry point for the MealMates Flutter application.
// It initializes Firebase, sets up the app structure, and configures routing.
//
// KEY COMPONENTS:
// - Firebase initialization
// - Provider setup for state management
// - Route generation for navigation
// - Theme configuration
// - App initialization
//
// ===== VIVA TIP: EASY CHANGES FOR PANEL =====
// - App title: Line 131 (change 'MealMates' to 'FoodShare', 'MealConnect', etc.)
// - Initial route: Line 150 (change '/splash' to '/home', '/login', etc.)
// - Debug banner: Line 152 (change false to true to show debug banner)
// - Theme mode: Line 135-136 (change theme switching behavior)

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'package:mealmates_app/config/routes.dart' as app_routes;
import 'package:mealmates_app/config/themes.dart';
import 'package:mealmates_app/providers/auth_provider.dart';
import 'package:mealmates_app/providers/user_provider.dart';
import 'package:mealmates_app/providers/donation_provider.dart';
import 'package:mealmates_app/providers/matching_provider.dart';
import 'package:mealmates_app/providers/chat_provider.dart';
import 'package:mealmates_app/providers/advertisement_provider.dart';
import 'package:mealmates_app/providers/notification_provider.dart';
import 'package:mealmates_app/providers/theme_provider.dart';
import 'package:mealmates_app/providers/language_provider.dart';
import 'package:mealmates_app/l10n/app_localizations.dart';
import 'package:mealmates_app/services/notification_service.dart';

// Screen imports are now handled in routes.dart

// MAIN FUNCTION - APP INITIALIZATION

// This function is called when the app starts and performs the following:
// 1. Ensures Flutter bindings are initialized
// 2. Initializes Firebase with platform-specific options
// 3. Sets up notification services
// 4. Launches the main app

void main() async {
  // Ensure Flutter bindings are initialized before any Flutter services are used
  WidgetsFlutterBinding.ensureInitialized();

  // Web-specific fixes for mouse tracker issues
  if (kIsWeb) {
    // Disable mouse cursor tracking to prevent assertion errors
    // Web-specific optimizations applied
  }

  // Initialize Firebase with platform-specific configuration
  // This loads the appropriate Firebase settings for Android, iOS, Web, etc.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize notification service for push notifications and local notifications
  // This must be done before running the app to ensure notifications work properly
  await NotificationService().initialize();

  // Launch the main application
  runApp(const MyApp());
}

// MYAPP CLASS - MAIN APPLICATION WIDGET

// This is the root widget of the application that:
// - Sets up the MaterialApp
// - Configures routing
// - Manages theme switching
// - Provides state management through Provider

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // BUILD METHOD - APP STRUCTURE

  // This method builds the main app structure with:
  // - Multiple providers for state management
  // - Theme switching capability
  // - Route generation
  // - Material design configuration

  @override
  Widget build(BuildContext context) {
    // Add Firebase connectivity diagnostic
    firebase_auth.FirebaseAuth.instance.authStateChanges().listen((
      firebase_auth.User? user,
    ) {
      // Auth state monitoring (debug removed)
    });

    return MultiProvider(
      // ===== PROVIDER CONFIGURATION =====
      // Each provider manages a specific aspect of the app's state:
      providers: [
        // Authentication state (login, logout, user session)
        ChangeNotifierProvider(create: (_) => AuthProvider()),

        // User profile and preferences
        ChangeNotifierProvider(create: (_) => UserProvider()),

        // Donation management (create, update, delete donations)
        ChangeNotifierProvider(create: (_) => DonationProvider()),

        // Matching algorithm and match management
        ChangeNotifierProvider(create: (_) => MatchingProvider()),

        // Chat functionality and message handling
        ChangeNotifierProvider(create: (_) => ChatProvider()),

        // Advertisement management
        ChangeNotifierProvider(create: (_) => AdvertisementProvider()),

        // Notification handling and preferences
        ChangeNotifierProvider(create: (_) => NotificationProvider()),

        // Theme switching (light/dark mode)
        ChangeNotifierProvider(create: (_) => ThemeProvider()),

        // Language selection and localization
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],

      // ===== THEME AND LANGUAGE CONSUMER =====
      // Listens to theme and language changes and rebuilds the app accordingly
      child: Consumer2<ThemeProvider, LanguageProvider>(
        builder: (context, themeProvider, languageProvider, child) {
          return MaterialApp(
            title:
                'MealMates', // VIVA TIP: CHANGE THIS - App name (can change to 'FoodShare', 'MealConnect', etc.)
            // ===== THEME CONFIGURATION =====
            theme: AppThemes.lightTheme, // Light theme for light mode
            darkTheme: AppThemes.darkTheme, // Dark theme for dark mode
            themeMode: themeProvider
                .themeMode, // Current theme mode (light/dark/system)
            // ===== LOCALIZATION CONFIGURATION =====
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: LanguageProvider.supportedLocales,
            locale: languageProvider.currentLocale,

            // ===== ROUTING CONFIGURATION =====
            onGenerateRoute:
                app_routes.AppRoutes.generateRoute, // Use dedicated routes.dart
            initialRoute:
                '/splash', // VIVA TIP: CHANGE THIS - First screen (can change to '/home', '/login', etc.)
            // ===== DEBUG CONFIGURATION =====
            debugShowCheckedModeBanner:
                false, // VIVA TIP: CHANGE THIS - Debug banner (change to true to show debug banner)
            // ===== WEB CONFIGURATION =====
            builder: (context, child) {
              // Web-specific fixes for mouse tracker issues
              if (kIsWeb) {
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    // Disable mouse cursor tracking to prevent assertion errors
                    devicePixelRatio: 1.0,
                  ),
                  child: child!,
                );
              }
              return child!;
            },
          );
        },
      ),
    );
  }
}
