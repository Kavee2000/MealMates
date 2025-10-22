import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_si.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('si'),
    Locale('ta'),
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'MealMates'**
  String get appTitle;

  /// Settings screen title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Language setting label
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Language selection dialog title
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// English language option
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// Sinhala language option
  ///
  /// In en, this message translates to:
  /// **'සිංහල (Sinhala)'**
  String get sinhala;

  /// Tamil language option
  ///
  /// In en, this message translates to:
  /// **'தமிழ் (Tamil)'**
  String get tamil;

  /// Account section header
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// Edit profile option
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// Edit profile subtitle
  ///
  /// In en, this message translates to:
  /// **'Update your personal information'**
  String get updatePersonalInfo;

  /// Change password option
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// Change password subtitle
  ///
  /// In en, this message translates to:
  /// **'Update your password'**
  String get updatePassword;

  /// Account verification option
  ///
  /// In en, this message translates to:
  /// **'Account Verification'**
  String get accountVerification;

  /// Account verification subtitle
  ///
  /// In en, this message translates to:
  /// **'Verify your account'**
  String get verifyAccount;

  /// Notifications section header
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// Enable notifications option
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get enableNotifications;

  /// Enable notifications subtitle
  ///
  /// In en, this message translates to:
  /// **'Receive notifications about matches and updates'**
  String get receiveNotifications;

  /// Email notifications option
  ///
  /// In en, this message translates to:
  /// **'Email Notifications'**
  String get emailNotifications;

  /// Email notifications subtitle
  ///
  /// In en, this message translates to:
  /// **'Receive email updates'**
  String get receiveEmailUpdates;

  /// Push notifications option
  ///
  /// In en, this message translates to:
  /// **'Push Notifications'**
  String get pushNotifications;

  /// Push notifications subtitle
  ///
  /// In en, this message translates to:
  /// **'Receive push notifications'**
  String get receivePushUpdates;

  /// Location services option
  ///
  /// In en, this message translates to:
  /// **'Location Services'**
  String get locationServices;

  /// Location services subtitle
  ///
  /// In en, this message translates to:
  /// **'Allow location access for better matching'**
  String get allowLocationAccess;

  /// App settings section header
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get appSettings;

  /// Dark mode option
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// Dark mode subtitle
  ///
  /// In en, this message translates to:
  /// **'Use dark theme'**
  String get useDarkTheme;

  /// Clear cache option
  ///
  /// In en, this message translates to:
  /// **'Clear Cache'**
  String get clearCache;

  /// Clear cache subtitle
  ///
  /// In en, this message translates to:
  /// **'Free up storage space'**
  String get freeUpStorage;

  /// Support section header
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// Help and support option
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get helpSupport;

  /// Help and support subtitle
  ///
  /// In en, this message translates to:
  /// **'Get help and contact support'**
  String get getHelpContact;

  /// Send feedback option
  ///
  /// In en, this message translates to:
  /// **'Send Feedback'**
  String get sendFeedback;

  /// Send feedback subtitle
  ///
  /// In en, this message translates to:
  /// **'Share your thoughts with us'**
  String get shareThoughts;

  /// Rate app option
  ///
  /// In en, this message translates to:
  /// **'Rate App'**
  String get rateApp;

  /// Rate app subtitle
  ///
  /// In en, this message translates to:
  /// **'Rate us on app store'**
  String get rateOnStore;

  /// About section header
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// Privacy policy option
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// Terms of service option
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// App version label
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// Home navigation label
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// Donations navigation label
  ///
  /// In en, this message translates to:
  /// **'Donations'**
  String get donations;

  /// Matches navigation label
  ///
  /// In en, this message translates to:
  /// **'Matches'**
  String get matches;

  /// Chat navigation label
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// Profile navigation label
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// Login button text
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// Sign up button text
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signup;

  /// Logout button text
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logout;

  /// Cancel button text
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Confirm button text
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// Save button text
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Edit button text
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// Delete button text
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Send button text
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// Create button text
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// View button text
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// Contact button text
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// Call button text
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// Message button text
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get message;

  /// Welcome screen title
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// Welcome message
  ///
  /// In en, this message translates to:
  /// **'Welcome to MealMates'**
  String get welcomeToMealMates;

  /// App description
  ///
  /// In en, this message translates to:
  /// **'Connecting communities through food sharing'**
  String get connectingCommunities;

  /// Get started button
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// Login prompt
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// Signup prompt
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// Email field label
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// Password field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// Confirm password field label
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// Full name field label
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// Phone number field label
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// Forgot password link
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// Reset password button
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// Send reset link button
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get sendResetLink;

  /// Back to login button
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get backToLogin;

  /// Role selection title
  ///
  /// In en, this message translates to:
  /// **'Select Your Role'**
  String get selectRole;

  /// Donor role
  ///
  /// In en, this message translates to:
  /// **'Donor'**
  String get donor;

  /// Recipient role
  ///
  /// In en, this message translates to:
  /// **'Recipient'**
  String get recipient;

  /// Donor role description
  ///
  /// In en, this message translates to:
  /// **'Share surplus food with those in need'**
  String get donorDescription;

  /// Recipient role description
  ///
  /// In en, this message translates to:
  /// **'Find and request food donations'**
  String get recipientDescription;

  /// Continue button
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// Dashboard title
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// Recent donations section
  ///
  /// In en, this message translates to:
  /// **'Recent Donations'**
  String get recentDonations;

  /// Nearby donations section
  ///
  /// In en, this message translates to:
  /// **'Nearby Donations'**
  String get nearbyDonations;

  /// Quick actions section
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// Create donation button
  ///
  /// In en, this message translates to:
  /// **'Create Donation'**
  String get createDonation;

  /// Find food button
  ///
  /// In en, this message translates to:
  /// **'Find Food'**
  String get findFood;

  /// View all button
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No donations message
  ///
  /// In en, this message translates to:
  /// **'No donations found'**
  String get noDonationsFound;

  /// Loading message
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// Donation details title
  ///
  /// In en, this message translates to:
  /// **'Donation Details'**
  String get donationDetails;

  /// Donation title field
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get donationTitle;

  /// Donation description field
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get donationDescription;

  /// Quantity field
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// Expiry date field
  ///
  /// In en, this message translates to:
  /// **'Expiry Date'**
  String get expiryDate;

  /// Location field
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// Category field
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// Request donation button
  ///
  /// In en, this message translates to:
  /// **'Request Donation'**
  String get requestDonation;

  /// My donations title
  ///
  /// In en, this message translates to:
  /// **'My Donations'**
  String get myDonations;

  /// My requests title
  ///
  /// In en, this message translates to:
  /// **'My Requests'**
  String get myRequests;

  /// Status field
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// Available status
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// Requested status
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get requested;

  /// Matched status
  ///
  /// In en, this message translates to:
  /// **'Matched'**
  String get matched;

  /// Completed status
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// Expired status
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expired;

  /// My profile title
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;

  /// Personal info section
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInfo;

  /// Contact info section
  ///
  /// In en, this message translates to:
  /// **'Contact Information'**
  String get contactInfo;

  /// Preferences section
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// Impact section
  ///
  /// In en, this message translates to:
  /// **'Impact'**
  String get impact;

  /// Donations made count
  ///
  /// In en, this message translates to:
  /// **'Donations Made'**
  String get donationsMade;

  /// Donations received count
  ///
  /// In en, this message translates to:
  /// **'Donations Received'**
  String get donationsReceived;

  /// Lives impacted count
  ///
  /// In en, this message translates to:
  /// **'Lives Impacted'**
  String get livesImpacted;

  /// Food saved amount
  ///
  /// In en, this message translates to:
  /// **'Food Saved (kg)'**
  String get foodSaved;

  /// Yes button
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No button
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// OK button
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// Close button
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// Back button
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// Next button
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// Previous button
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// Done button
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// Search button/field
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// Filter button
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// Sort button
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// Refresh button
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// Retry button
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Error message
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// Success message
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// Warning message
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get warning;

  /// Information message
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get info;

  /// Email validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get pleaseEnterEmail;

  /// Valid email validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get pleaseEnterValidEmail;

  /// Password validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get pleaseEnterPassword;

  /// Password length validation message
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordMinLength;

  /// Name validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get pleaseEnterName;

  /// Sign in loading message
  ///
  /// In en, this message translates to:
  /// **'Signing In...'**
  String get signingIn;

  /// Sign up loading message
  ///
  /// In en, this message translates to:
  /// **'Creating Account...'**
  String get creatingAccount;

  /// Forgot password coming soon message
  ///
  /// In en, this message translates to:
  /// **'Forgot password feature coming soon!'**
  String get forgotPasswordComingSoon;

  /// Terms agreement text
  ///
  /// In en, this message translates to:
  /// **'By signing up, you agree to our'**
  String get bySigningUpAgree;

  /// Terms and conditions link
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions'**
  String get termsAndConditions;

  /// Privacy policy link
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicyLink;

  /// First onboarding screen title
  ///
  /// In en, this message translates to:
  /// **'Share Food, Share Love'**
  String get onboardingTitle1;

  /// First onboarding screen description
  ///
  /// In en, this message translates to:
  /// **'Connect with your community by sharing surplus food and reducing waste'**
  String get onboardingDescription1;

  /// Second onboarding screen title
  ///
  /// In en, this message translates to:
  /// **'Find Fresh Food'**
  String get onboardingTitle2;

  /// Second onboarding screen description
  ///
  /// In en, this message translates to:
  /// **'Discover nearby food donations and help those in need'**
  String get onboardingDescription2;

  /// Third onboarding screen title
  ///
  /// In en, this message translates to:
  /// **'Make a Difference'**
  String get onboardingTitle3;

  /// Third onboarding screen description
  ///
  /// In en, this message translates to:
  /// **'Join thousands of people making a positive impact in their communities'**
  String get onboardingDescription3;

  /// Skip button
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// Welcome back message
  ///
  /// In en, this message translates to:
  /// **'Welcome Back!'**
  String get welcomeBack;

  /// Sign in prompt
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue with MealMates'**
  String get signInToContinue;

  /// Create account prompt
  ///
  /// In en, this message translates to:
  /// **'Create a new account'**
  String get createNewAccount;

  /// Join app prompt
  ///
  /// In en, this message translates to:
  /// **'Join MealMates today'**
  String get joinMealMates;

  /// Phone number input hint with Sri Lankan format
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number (+94xxxxxxxxx)'**
  String get phoneNumberHint;

  /// Address field label
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// City field label
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// State field label
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get state;

  /// ZIP code field label
  ///
  /// In en, this message translates to:
  /// **'ZIP Code'**
  String get zipCode;

  /// Country field label
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// Bio field label
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get bio;

  /// Bio field hint
  ///
  /// In en, this message translates to:
  /// **'Tell us about yourself'**
  String get tellUsAboutYourself;

  /// Profile picture label
  ///
  /// In en, this message translates to:
  /// **'Profile Picture'**
  String get profilePicture;

  /// Change photo button
  ///
  /// In en, this message translates to:
  /// **'Change Photo'**
  String get changePhoto;

  /// Take photo option
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhoto;

  /// Choose from gallery option
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery;

  /// Remove photo option
  ///
  /// In en, this message translates to:
  /// **'Remove Photo'**
  String get removePhoto;

  /// Food categories section
  ///
  /// In en, this message translates to:
  /// **'Food Categories'**
  String get foodCategories;

  /// Vegetables category
  ///
  /// In en, this message translates to:
  /// **'Vegetables'**
  String get vegetables;

  /// Fruits category
  ///
  /// In en, this message translates to:
  /// **'Fruits'**
  String get fruits;

  /// Grains category
  ///
  /// In en, this message translates to:
  /// **'Grains'**
  String get grains;

  /// Dairy category
  ///
  /// In en, this message translates to:
  /// **'Dairy'**
  String get dairy;

  /// Meat category
  ///
  /// In en, this message translates to:
  /// **'Meat'**
  String get meat;

  /// Beverages category
  ///
  /// In en, this message translates to:
  /// **'Beverages'**
  String get beverages;

  /// Snacks category
  ///
  /// In en, this message translates to:
  /// **'Snacks'**
  String get snacks;

  /// Other category
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// Pickup location label
  ///
  /// In en, this message translates to:
  /// **'Pickup Location'**
  String get pickupLocation;

  /// Delivery location label
  ///
  /// In en, this message translates to:
  /// **'Delivery Location'**
  String get deliveryLocation;

  /// Pickup time label
  ///
  /// In en, this message translates to:
  /// **'Pickup Time'**
  String get pickupTime;

  /// Delivery time label
  ///
  /// In en, this message translates to:
  /// **'Delivery Time'**
  String get deliveryTime;

  /// Special instructions label
  ///
  /// In en, this message translates to:
  /// **'Special Instructions'**
  String get specialInstructions;

  /// Special instructions hint
  ///
  /// In en, this message translates to:
  /// **'Add any special instructions'**
  String get addInstructions;

  /// Contact donor button
  ///
  /// In en, this message translates to:
  /// **'Contact Donor'**
  String get contactDonor;

  /// Contact recipient button
  ///
  /// In en, this message translates to:
  /// **'Contact Recipient'**
  String get contactRecipient;

  /// Request pickup button
  ///
  /// In en, this message translates to:
  /// **'Request Pickup'**
  String get requestPickup;

  /// Schedule pickup button
  ///
  /// In en, this message translates to:
  /// **'Schedule Pickup'**
  String get schedulePickup;

  /// Confirm pickup button
  ///
  /// In en, this message translates to:
  /// **'Confirm Pickup'**
  String get confirmPickup;

  /// Mark as completed button
  ///
  /// In en, this message translates to:
  /// **'Mark as Completed'**
  String get markAsCompleted;

  /// Report issue button
  ///
  /// In en, this message translates to:
  /// **'Report Issue'**
  String get reportIssue;

  /// Rate experience button
  ///
  /// In en, this message translates to:
  /// **'Rate Experience'**
  String get rateExperience;

  /// Write review button
  ///
  /// In en, this message translates to:
  /// **'Write Review'**
  String get writeReview;

  /// Share feedback button
  ///
  /// In en, this message translates to:
  /// **'Share Feedback'**
  String get shareFeedback;

  /// Help center title
  ///
  /// In en, this message translates to:
  /// **'Help Center'**
  String get helpCenter;

  /// FAQ section title
  ///
  /// In en, this message translates to:
  /// **'Frequently Asked Questions'**
  String get frequentlyAskedQuestions;

  /// Contact support button
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get contactSupport;

  /// Report bug button
  ///
  /// In en, this message translates to:
  /// **'Report Bug'**
  String get reportBug;

  /// Suggest feature button
  ///
  /// In en, this message translates to:
  /// **'Suggest Feature'**
  String get suggestFeature;

  /// App version label
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get appVersion;

  /// Build number label
  ///
  /// In en, this message translates to:
  /// **'Build Number'**
  String get buildNumber;

  /// Last updated label
  ///
  /// In en, this message translates to:
  /// **'Last Updated'**
  String get lastUpdated;

  /// Data usage label
  ///
  /// In en, this message translates to:
  /// **'Data Usage'**
  String get dataUsage;

  /// Storage usage label
  ///
  /// In en, this message translates to:
  /// **'Storage Usage'**
  String get storageUsage;

  /// Cache size label
  ///
  /// In en, this message translates to:
  /// **'Cache Size'**
  String get cacheSize;

  /// Clear data button
  ///
  /// In en, this message translates to:
  /// **'Clear Data'**
  String get clearData;

  /// Reset settings button
  ///
  /// In en, this message translates to:
  /// **'Reset Settings'**
  String get resetSettings;

  /// Logout confirmation message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutConfirmation;

  /// Delete account confirmation message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete your account? This action cannot be undone.'**
  String get deleteAccountConfirmation;

  /// Delete account button
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// Account deleted message
  ///
  /// In en, this message translates to:
  /// **'Account deleted successfully'**
  String get accountDeleted;

  /// Logout success message
  ///
  /// In en, this message translates to:
  /// **'Logged out successfully'**
  String get logoutSuccessful;

  /// Login success message
  ///
  /// In en, this message translates to:
  /// **'Logged in successfully'**
  String get loginSuccessful;

  /// Signup success message
  ///
  /// In en, this message translates to:
  /// **'Account created successfully'**
  String get signupSuccessful;

  /// Profile update success message
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdated;

  /// Donation created success message
  ///
  /// In en, this message translates to:
  /// **'Donation created successfully'**
  String get donationCreated;

  /// Donation updated success message
  ///
  /// In en, this message translates to:
  /// **'Donation updated successfully'**
  String get donationUpdated;

  /// Donation deleted success message
  ///
  /// In en, this message translates to:
  /// **'Donation deleted successfully'**
  String get donationDeleted;

  /// Request sent success message
  ///
  /// In en, this message translates to:
  /// **'Request sent successfully'**
  String get requestSent;

  /// Request accepted success message
  ///
  /// In en, this message translates to:
  /// **'Request accepted successfully'**
  String get requestAccepted;

  /// Request rejected message
  ///
  /// In en, this message translates to:
  /// **'Request rejected'**
  String get requestRejected;

  /// Match found message
  ///
  /// In en, this message translates to:
  /// **'Match found!'**
  String get matchFound;

  /// No matches found message
  ///
  /// In en, this message translates to:
  /// **'No matches found'**
  String get noMatchesFound;

  /// Searching for matches message
  ///
  /// In en, this message translates to:
  /// **'Searching for matches...'**
  String get searchingForMatches;

  /// Connection error message
  ///
  /// In en, this message translates to:
  /// **'Connection error. Please check your internet connection.'**
  String get connectionError;

  /// Server error message
  ///
  /// In en, this message translates to:
  /// **'Server error. Please try again later.'**
  String get serverError;

  /// Unknown error message
  ///
  /// In en, this message translates to:
  /// **'An unknown error occurred. Please try again.'**
  String get unknownError;

  /// Try again button
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// Go back button
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get goBack;

  /// Continue anyway button
  ///
  /// In en, this message translates to:
  /// **'Continue Anyway'**
  String get continueAnyway;

  /// Sri Lankan Rupee currency code
  ///
  /// In en, this message translates to:
  /// **'LKR'**
  String get currency;

  /// Sri Lankan Rupee symbol
  ///
  /// In en, this message translates to:
  /// **'Rs.'**
  String get currencySymbol;

  /// Sri Lankan phone number country code
  ///
  /// In en, this message translates to:
  /// **'+94'**
  String get phoneNumberFormat;

  /// Colombo city name
  ///
  /// In en, this message translates to:
  /// **'Colombo'**
  String get colombo;

  /// Kandy city name
  ///
  /// In en, this message translates to:
  /// **'Kandy'**
  String get kandy;

  /// Galle city name
  ///
  /// In en, this message translates to:
  /// **'Galle'**
  String get galle;

  /// Jaffna city name
  ///
  /// In en, this message translates to:
  /// **'Jaffna'**
  String get jaffna;

  /// Anuradhapura city name
  ///
  /// In en, this message translates to:
  /// **'Anuradhapura'**
  String get anuradhapura;

  /// Kurunegala city name
  ///
  /// In en, this message translates to:
  /// **'Kurunegala'**
  String get kurunegala;

  /// Negombo city name
  ///
  /// In en, this message translates to:
  /// **'Negombo'**
  String get negombo;

  /// Ratnapura city name
  ///
  /// In en, this message translates to:
  /// **'Ratnapura'**
  String get ratnapura;

  /// Trincomalee city name
  ///
  /// In en, this message translates to:
  /// **'Trincomalee'**
  String get trincomalee;

  /// Batticaloa city name
  ///
  /// In en, this message translates to:
  /// **'Batticaloa'**
  String get batticaloa;

  /// Sri Lanka country name
  ///
  /// In en, this message translates to:
  /// **'Sri Lanka'**
  String get sriLanka;

  /// Western Province name
  ///
  /// In en, this message translates to:
  /// **'Western Province'**
  String get westernProvince;

  /// Central Province name
  ///
  /// In en, this message translates to:
  /// **'Central Province'**
  String get centralProvince;

  /// Southern Province name
  ///
  /// In en, this message translates to:
  /// **'Southern Province'**
  String get southernProvince;

  /// Northern Province name
  ///
  /// In en, this message translates to:
  /// **'Northern Province'**
  String get northernProvince;

  /// Eastern Province name
  ///
  /// In en, this message translates to:
  /// **'Eastern Province'**
  String get easternProvince;

  /// North Western Province name
  ///
  /// In en, this message translates to:
  /// **'North Western Province'**
  String get northWesternProvince;

  /// North Central Province name
  ///
  /// In en, this message translates to:
  /// **'North Central Province'**
  String get northCentralProvince;

  /// Uva Province name
  ///
  /// In en, this message translates to:
  /// **'Uva Province'**
  String get uvaProvince;

  /// Sabaragamuwa Province name
  ///
  /// In en, this message translates to:
  /// **'Sabaragamuwa Province'**
  String get sabaragamuwaProvince;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'si', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'si':
      return AppLocalizationsSi();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
