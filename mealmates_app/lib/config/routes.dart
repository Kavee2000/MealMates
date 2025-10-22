// ============================================================================
// APP ROUTES - NAVIGATION CONFIGURATION
// ============================================================================
// This file defines all the routes and navigation structure for the MealMates app.
// It handles screen transitions, route parameters, and navigation logic.
//
// KEY FEATURES:
// - Centralized route management
// - Named route definitions
// - Route parameter handling
// - Screen instantiation
// - Navigation flow control
//
// ROUTE STRUCTURE:
// - Authentication routes (login, signup, forgot password)
// - Dashboard routes (donor, recipient)
// - Feature routes (donations, chat, profile, etc.)
// - Utility routes (settings, help, about)
//
// ===== VIVA TIP: EASY CHANGES FOR PANEL =====
// - Route names: Lines 69-130 (change '/home' to '/dashboard', '/login' to '/signin', etc.)
// - Screen titles: Change in individual screen files
// - Navigation order: Reorder routes in the switch statement
// - Add new routes: Add new cases in generateRoute method
// ============================================================================

import 'package:flutter/material.dart';
import '../screens/splash_screen_new.dart';
import '../screens/onboarding/onboarding_screen_new.dart';
import '../screens/onboarding/role_selection_screen_new.dart';
import '../screens/auth/login_screen_new.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/home/donor_dashboard.dart';
import '../screens/home/recipient_dashboard.dart';
import '../screens/donation/create_donation_screen.dart';
import '../screens/donation/donation_details_screen.dart';
import '../screens/donation/my_donations_screen.dart';
import '../screens/matching/matches_screen.dart';
import '../screens/matching/match_details_screen.dart';
import '../screens/chat/chat_list_screen.dart';
import '../screens/chat/chat_room_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/profile/settings_screen.dart';
import '../screens/profile/help_screen.dart';
import '../screens/advertisement/create_advertisement_screen.dart';
import '../screens/advertisement/advertisement_list_screen.dart';
import '../screens/advertisement/advertisement_details_screen.dart';
import '../screens/feedback/feedback_screen.dart';
import '../screens/delivery/delivery_options_screen.dart';
import '../screens/profile/notification_settings_screen.dart';
import '../screens/donation/find_food_screen.dart';
import '../screens/requests/my_requests_screen.dart';
import '../screens/welcome/welcome_screen.dart';
import '../screens/auth/auth_screen.dart';
import '../screens/profile/about_screen.dart';
import '../screens/profile/impact_screen.dart';
import '../screens/notifications/notification_list_screen.dart';
import '../screens/chat/chat_screen.dart';
import '../screens/profile/user_profile_view_screen.dart';
import '../screens/maps/donations_map_screen.dart';
import '../screens/maps/map_picker_screen.dart';
import '../screens/logo_generator_screen.dart';

/// Centralized route management for the MealMates app
///
/// This class defines all route names and handles navigation
/// between different screens in the application.
class AppRoutes {
  // ===== AUTHENTICATION ROUTES =====
  // Routes for user authentication and onboarding

  static const String splash =
      '/splash'; // VIVA TIP: CHANGE THIS - App launch screen (can change to '/welcome')
  static const String onboarding =
      '/onboarding'; // VIVA TIP: CHANGE THIS - App introduction (can change to '/intro')
  static const String roleSelection =
      '/role'; // VIVA TIP: CHANGE THIS - User role selection (can change to '/select-role')
  static const String login =
      '/login'; // VIVA TIP: CHANGE THIS - User login (can change to '/signin')
  static const String signup =
      '/signup'; // VIVA TIP: CHANGE THIS - User registration (can change to '/register')
  static const String forgotPassword =
      '/forgot-password'; // VIVA TIP: CHANGE THIS - Password reset (can change to '/reset')

  // ===== DASHBOARD ROUTES =====
  // Main dashboard screens for different user types

  static const String home =
      '/home'; // VIVA TIP: CHANGE THIS - General home screen (can change to '/dashboard')
  static const String donorDashboard =
      '/donor'; // VIVA TIP: CHANGE THIS - Donor main dashboard (can change to '/donor-home')
  static const String recipientDashboard =
      '/recipient'; // VIVA TIP: CHANGE THIS - Recipient main dashboard (can change to '/recipient-home')
  static const String donorDashboardAlt =
      '/donor-dashboard'; // VIVA TIP: CHANGE THIS - Alternative donor dashboard route (can change to '/donor-main')
  static const String recipientDashboardAlt =
      '/recipient-dashboard'; // VIVA TIP: CHANGE THIS - Alternative recipient dashboard route (can change to '/recipient-main')

  // ===== DONATION ROUTES =====
  // Routes for donation management

  static const String createDonation =
      '/create-donation'; // Create new donation
  static const String donationDetails =
      '/donation-details'; // View donation details
  static const String myDonations = '/my-donations';
  static const String matches = '/matches';
  static const String matchDetails = '/match-details';
  static const String chatList = '/chat-list';
  static const String chatRoom = '/chat-room';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String settings = '/settings';
  static const String help = '/help';
  static const String createAdvertisement = '/create-advertisement';
  static const String advertisementList = '/advertisement-list';
  static const String advertisementDetails = '/advertisement-details';
  static const String feedback = '/feedback';
  static const String deliveryOptions = '/delivery-options';
  static const String notificationSettings = '/notification-settings';
  static const String findFood = '/find-food';
  static const String myRequests = '/my-requests';
  static const String welcome = '/welcome';
  static const String auth = '/auth';
  static const String about = '/about';
  static const String impact = '/impact';
  static const String notificationList = '/notification-list';
  static const String chat = '/chat';
  static const String userProfileView = '/user-profile-view';

  // ===== MAP ROUTES =====
  // Routes for Google Maps integration

  static const String donationsMap = '/donations-map';
  static const String mapPicker = '/map-picker';

  // ===== UTILITY ROUTES =====
  // Routes for utility screens

  static const String logoGenerator = '/logo-generator';

  // Route generator
  static Route<dynamic> generateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case splash:
        return MaterialPageRoute(
          builder: (_) => const ProfessionalSplashScreen(),
          settings: routeSettings,
        );
      case onboarding:
        return MaterialPageRoute(
          builder: (_) => const ProfessionalOnboardingScreen(),
          settings: routeSettings,
        );
      case roleSelection:
        return MaterialPageRoute(
          builder: (_) => const ProfessionalRoleSelectionScreen(),
          settings: routeSettings,
        );
      case login:
        return MaterialPageRoute(
          builder: (_) => const ProfessionalLoginScreen(),
          settings: routeSettings,
        );
      case signup:
        return MaterialPageRoute(
          builder: (_) => const SignupScreen(),
          settings: routeSettings,
        );
      case forgotPassword:
        return MaterialPageRoute(
          builder: (_) => const ForgotPasswordScreen(),
          settings: routeSettings,
        );
      case home:
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
          settings: routeSettings,
        );
      case donorDashboard:
        return MaterialPageRoute(
          builder: (_) => const DonorDashboard(),
          settings: routeSettings,
        );
      case recipientDashboard:
        return MaterialPageRoute(
          builder: (_) => const RecipientDashboard(),
          settings: routeSettings,
        );
      case donorDashboardAlt:
        return MaterialPageRoute(
          builder: (_) => const DonorDashboard(),
          settings: routeSettings,
        );
      case recipientDashboardAlt:
        return MaterialPageRoute(
          builder: (_) => const RecipientDashboard(),
          settings: routeSettings,
        );
      case createDonation:
        return MaterialPageRoute(
          builder: (_) => const CreateDonationScreen(),
          settings: routeSettings,
        );
      case donationDetails:
        final args = routeSettings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => DonationDetailsScreen(donationId: args['donationId']),
          settings: routeSettings,
        );
      case myDonations:
        return MaterialPageRoute(
          builder: (_) => const MyDonationsScreen(),
          settings: routeSettings,
        );
      case matches:
        return MaterialPageRoute(
          builder: (_) => const MatchesScreen(),
          settings: routeSettings,
        );
      case matchDetails:
        final args = routeSettings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => MatchDetailsScreen(matchId: args['matchId']),
          settings: routeSettings,
        );
      case chatList:
        return MaterialPageRoute(
          builder: (_) => const ChatListScreen(),
          settings: routeSettings,
        );
      case chatRoom:
        final args = routeSettings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => ChatRoomScreen(
            chatRoomId: args['chatRoomId'],
            otherUserName: args['otherUserName'],
            otherUserId: args['otherUserId'],
            donationId: args['donationId'],
          ),
          settings: routeSettings,
        );
      case profile:
        return MaterialPageRoute(
          builder: (_) => const ProfileScreen(),
          settings: routeSettings,
        );
      case editProfile:
        return MaterialPageRoute(
          builder: (_) => const EditProfileScreen(),
          settings: routeSettings,
        );
      case settings:
        return MaterialPageRoute(
          builder: (_) => const SettingsScreen(),
          settings: routeSettings,
        );
      case help:
        return MaterialPageRoute(
          builder: (_) => const HelpScreen(),
          settings: routeSettings,
        );
      case createAdvertisement:
        return MaterialPageRoute(
          builder: (_) => const CreateAdvertisementScreen(),
          settings: routeSettings,
        );
      case advertisementList:
        return MaterialPageRoute(
          builder: (_) => const AdvertisementListScreen(),
          settings: routeSettings,
        );
      case advertisementDetails:
        final args = routeSettings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => AdvertisementDetailsScreen(
            advertisementId: args['advertisementId'],
          ),
          settings: routeSettings,
        );
      case feedback:
        final args = routeSettings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => FeedbackScreen(
            match: args['match'],
            feedbackType: args['feedbackType'],
          ),
          settings: routeSettings,
        );
      case deliveryOptions:
        final args = routeSettings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => DeliveryOptionsScreen(matchId: args['matchId'] ?? ''),
          settings: routeSettings,
        );
      case notificationSettings:
        return MaterialPageRoute(
          builder: (_) => const NotificationSettingsScreen(),
          settings: routeSettings,
        );
      case findFood:
        return MaterialPageRoute(
          builder: (_) => const FindFoodScreen(),
          settings: routeSettings,
        );
      case myRequests:
        return MaterialPageRoute(
          builder: (_) => const MyRequestsScreen(),
          settings: routeSettings,
        );
      case welcome:
        return MaterialPageRoute(
          builder: (_) => const WelcomeScreen(),
          settings: routeSettings,
        );
      case auth:
        return MaterialPageRoute(
          builder: (_) => const AuthScreen(),
          settings: routeSettings,
        );
      case about:
        return MaterialPageRoute(
          builder: (_) => const AboutScreen(),
          settings: routeSettings,
        );
      case impact:
        return MaterialPageRoute(
          builder: (_) => const ImpactScreen(),
          settings: routeSettings,
        );
      case notificationList:
        return MaterialPageRoute(
          builder: (_) => const NotificationListScreen(),
          settings: routeSettings,
        );
      case chat:
        final args = routeSettings.arguments as Map<String, dynamic>?;
        final chatRoomId = args?['chatRoomId'] as String? ?? '';
        final otherUserName = args?['otherUserName'] as String? ?? '';
        final otherUserId = args?['otherUserId'] as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => ChatScreen(
            chatRoomId: chatRoomId,
            otherUserName: otherUserName,
            otherUserId: otherUserId,
          ),
          settings: routeSettings,
        );
      case userProfileView:
        final args = routeSettings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => UserProfileViewScreen(
            userId: args['userId'],
            userRole: args['userRole'],
          ),
          settings: routeSettings,
        );
      case donationsMap:
        return MaterialPageRoute(
          builder: (_) => const DonationsMapScreen(),
          settings: routeSettings,
        );
      case mapPicker:
        final args = routeSettings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => MapPickerScreen(
            initialLocation: args?['initialLocation'],
            title: args?['title'],
          ),
          settings: routeSettings,
        );
      case logoGenerator:
        return MaterialPageRoute(
          builder: (_) => const LogoGeneratorScreen(),
          settings: routeSettings,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${routeSettings.name}'),
            ),
          ),
        );
    }
  }

  // Navigation methods
  static void navigateTo(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    Navigator.pushNamed(context, routeName, arguments: arguments);
  }

  static void navigateToReplacement(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    Navigator.pushReplacementNamed(context, routeName, arguments: arguments);
  }

  static void navigateToAndClear(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      routeName,
      (route) => false,
      arguments: arguments,
    );
  }

  static void goBack(BuildContext context, [Object? result]) {
    Navigator.pop(context, result);
  }

  static void goBackWithResult(BuildContext context, Object result) {
    Navigator.pop(context, result);
  }
}
