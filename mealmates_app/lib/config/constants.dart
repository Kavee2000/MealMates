class AppConstants {
  // App Information
  static const String appName = 'MealMates';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Food Donation Matching App';

  // Firebase Collections
  static const String usersCollection = 'users';
  static const String donationsCollection = 'donations';
  static const String matchesCollection = 'matches';
  static const String advertisementsCollection = 'advertisements';
  static const String feedbackCollection = 'feedback';
  static const String chatRoomsCollection = 'chat_rooms';
  static const String messagesCollection = 'messages';

  // User Roles
  static const String roleDonor = 'donor';
  static const String roleRecipient = 'recipient';

  // Donation Status
  static const String statusAvailable = 'available';
  static const String statusReserved = 'reserved';
  static const String statusClaimed = 'claimed';
  static const String statusCompleted = 'completed';
  static const String statusExpired = 'expired';
  static const String statusCancelled = 'cancelled';

  // Match Status
  static const String matchStatusPending = 'pending';
  static const String matchStatusAccepted = 'accepted';
  static const String matchStatusDeclined = 'declined';
  static const String matchStatusCompleted = 'completed';
  static const String matchStatusCancelled = 'cancelled';

  // Advertisement Status
  static const String adStatusActive = 'active';
  static const String adStatusInactive = 'inactive';
  static const String adStatusExpired = 'expired';

  // Feedback Types
  static const String feedbackTypeDonorToRecipient = 'donor_to_recipient';
  static const String feedbackTypeRecipientToDonor = 'recipient_to_donor';
  static const String feedbackTypeAppFeedback = 'app_feedback';

  // Notification Types
  static const String notificationTypeDonationRequest = 'donation_request';
  static const String notificationTypeMatchStatus = 'match_status';
  static const String notificationTypeChatMessage = 'chat_message';
  static const String notificationTypeDonationExpiry = 'donation_expiry';
  static const String notificationTypeNearbyDonation = 'new_donation_nearby';
  static const String notificationTypeFeedbackRequest = 'feedback_request';
  static const String notificationTypeAdvertisementUpdate =
      'advertisement_update';
  static const String notificationTypeDeliveryStatus = 'delivery_status';
  static const String notificationTypeCommunityMilestone =
      'community_milestone';
  static const String notificationTypeWeeklySummary = 'weekly_summary';

  // Time Constants
  static const int donationExpiryHours = 24;
  static const int matchExpiryHours = 48;
  static const int advertisementExpiryDays = 7;

  // Distance Constants
  static const double defaultSearchRadius = 10.0; // km
  static const double maxSearchRadius = 50.0; // km
  static const double minSearchRadius = 1.0; // km

  // Quantity Constants
  static const int maxDonationQuantity = 100;
  static const int minDonationQuantity = 1;
  static const int maxRequestQuantity = 50;
  static const int minRequestQuantity = 1;

  // Rating Constants
  static const double minRating = 1.0;
  static const double maxRating = 5.0;

  // Cost Constants
  static const double averageMealCostLKR =
      500.0; // Average cost of a meal in Sri Lankan Rupees
  static const double mealsPerPortion = 2.0; // Number of meals per food portion

  // File Upload Constants
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB
  static const List<String> allowedImageTypes = ['jpg', 'jpeg', 'png', 'webp'];
  static const int maxImageWidth = 1920;
  static const int maxImageHeight = 1080;

  // Text Length Limits
  static const int maxDonationTitleLength = 100;
  static const int maxDonationDescriptionLength = 500;
  static const int maxAdvertisementTitleLength = 100;
  static const int maxAdvertisementDescriptionLength = 500;
  static const int maxReviewLength = 1000;
  static const int maxReviewTitleLength = 100;
  static const int maxMessageLength = 500;
  static const int maxUserNameLength = 50;
  static const int maxUserBioLength = 200;

  // Validation Patterns
  static const String emailPattern =
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
  static const String phonePattern = r'^\+?[1-9]\d{1,14}$';
  static const String passwordPattern =
      r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)[a-zA-Z\d@$!%*?&]{8,}$';

  // Error Messages
  static const String errorEmailInvalid = 'Please enter a valid email address';
  static const String errorPasswordWeak =
      'Password must be at least 8 characters with uppercase, lowercase, and number';
  static const String errorPasswordMismatch = 'Passwords do not match';
  static const String errorFieldRequired = 'This field is required';
  static const String errorNetworkConnection =
      'No internet connection. Please check your network.';
  static const String errorServerError =
      'Server error. Please try again later.';
  static const String errorUnknown =
      'An unknown error occurred. Please try again.';

  // Success Messages
  static const String successDonationCreated = 'Donation created successfully!';
  static const String successDonationUpdated = 'Donation updated successfully!';
  static const String successDonationDeleted = 'Donation deleted successfully!';
  static const String successMatchRequested =
      'Donation request sent successfully!';
  static const String successMatchAccepted = 'Donation request accepted!';
  static const String successMatchDeclined = 'Donation request declined';
  static const String successMatchCompleted = 'Match completed successfully!';
  static const String successAdvertisementCreated =
      'Advertisement created successfully!';
  static const String successFeedbackSubmitted =
      'Feedback submitted successfully!';
  static const String successProfileUpdated = 'Profile updated successfully!';
  static const String successPasswordReset = 'Password reset email sent!';

  // Info Messages
  static const String infoNoDonations = 'No donations available in your area';
  static const String infoNoMatches = 'No matches found';
  static const String infoNoAdvertisements = 'No advertisements available';
  static const String infoNoChats = 'No conversations yet';
  static const String infoLocationRequired =
      'Location access is required to find nearby donations';
  static const String infoCameraPermission =
      'Camera permission is required to take photos';
  static const String infoStoragePermission =
      'Storage permission is required to save images';

  // Placeholder Text
  static const String placeholderSearchDonations = 'Search donations...';
  static const String placeholderDonationTitle = 'Enter donation title';
  static const String placeholderDonationDescription =
      'Describe the food item...';
  static const String placeholderAdvertisementTitle =
      'Enter advertisement title';
  static const String placeholderAdvertisementDescription =
      'Describe your advertisement...';
  static const String placeholderReview = 'Share your experience...';
  static const String placeholderMessage = 'Type a message...';
  static const String placeholderUserName = 'Enter your name';
  static const String placeholderUserBio = 'Tell us about yourself...';
  static const String placeholderPhoneNumber = 'Enter phone number';
  static const String placeholderAddress = 'Enter your address';

  // Button Text
  static const String buttonCreateDonation = 'Create Donation';
  static const String buttonEditDonation = 'Edit Donation';
  static const String buttonDeleteDonation = 'Delete Donation';
  static const String buttonRequestDonation = 'Request Donation';
  static const String buttonAcceptRequest = 'Accept Request';
  static const String buttonDeclineRequest = 'Decline Request';
  static const String buttonCompleteMatch = 'Complete Match';
  static const String buttonCancelMatch = 'Cancel Match';
  static const String buttonCreateAdvertisement = 'Create Advertisement';
  static const String buttonEditAdvertisement = 'Edit Advertisement';
  static const String buttonDeleteAdvertisement = 'Delete Advertisement';
  static const String buttonSubmitFeedback = 'Submit Feedback';
  static const String buttonUpdateProfile = 'Update Profile';
  static const String buttonSaveChanges = 'Save Changes';
  static const String buttonCancel = 'Cancel';
  static const String buttonConfirm = 'Confirm';
  static const String buttonDelete = 'Delete';
  static const String buttonEdit = 'Edit';
  static const String buttonView = 'View';
  static const String buttonContact = 'Contact';
  static const String buttonCall = 'Call';
  static const String buttonMessage = 'Message';
  static const String buttonSend = 'Send';
  static const String buttonLogin = 'Login';
  static const String buttonSignup = 'Sign Up';
  static const String buttonForgotPassword = 'Forgot Password?';
  static const String buttonResetPassword = 'Reset Password';
  static const String buttonLogout = 'Log Out';
  static const String buttonSettings = 'Settings';
  static const String buttonHelp = 'Help & Support';
  static const String buttonAbout = 'About';
  static const String buttonPrivacyPolicy = 'Privacy Policy';
  static const String buttonTermsOfService = 'Terms of Service';

  // Navigation Labels
  static const String navHome = 'Home';
  static const String navDonations = 'Donations';
  static const String navMatches = 'Matches';
  static const String navChat = 'Chat';
  static const String navProfile = 'Profile';
  static const String navAdvertisements = 'Ads';

  // Tab Labels
  static const String tabCreateDonation = 'Create';
  static const String tabMyDonations = 'My Donations';
  static const String tabFindFood = 'Find Food';
  static const String tabMyRequests = 'My Requests';
  static const String tabCreateAdvertisement = 'Create Ad';
  static const String tabMyAdvertisements = 'My Ads';

  // Screen Titles
  static const String titleSplash = 'MealMates';
  static const String titleOnboarding = 'Welcome to MealMates';
  static const String titleRoleSelection = 'Choose Your Role';
  static const String titleLogin = 'Login';
  static const String titleSignup = 'Sign Up';
  static const String titleForgotPassword = 'Forgot Password';
  static const String titleHome = 'Home';
  static const String titleCreateDonation = 'Create Donation';
  static const String titleEditDonation = 'Edit Donation';
  static const String titleDonationDetails = 'Donation Details';
  static const String titleMyDonations = 'My Donations';
  static const String titleFindFood = 'Find Food';
  static const String titleMatches = 'Matches';
  static const String titleMatchDetails = 'Match Details';
  static const String titleChat = 'Chat';
  static const String titleChatRoom = 'Chat Room';
  static const String titleProfile = 'Profile';
  static const String titleEditProfile = 'Edit Profile';
  static const String titleSettings = 'Settings';
  static const String titleNotificationSettings = 'Notification Settings';
  static const String titleHelp = 'Help & Support';
  static const String titleCreateAdvertisement = 'Create Advertisement';
  static const String titleEditAdvertisement = 'Edit Advertisement';
  static const String titleAdvertisementDetails = 'Advertisement Details';
  static const String titleMyAdvertisements = 'My Advertisements';
  static const String titleFeedback = 'Feedback';
  static const String titleDeliveryOptions = 'Delivery Options';

  // Animation Durations
  static const Duration animationDurationFast = Duration(milliseconds: 200);
  static const Duration animationDurationNormal = Duration(milliseconds: 300);
  static const Duration animationDurationSlow = Duration(milliseconds: 500);

  // API Endpoints (for future use)
  static const String apiBaseUrl = 'https://api.mealmates.com';
  static const String apiVersion = 'v1';

  // Social Media Links (for future use)
  static const String facebookUrl = 'https://facebook.com/mealmates';
  static const String twitterUrl = 'https://twitter.com/mealmates';
  static const String instagramUrl = 'https://instagram.com/mealmates';
  static const String linkedinUrl = 'https://linkedin.com/company/mealmates';

  // Support Information
  static const String supportEmail = 'support@mealmates.com';
  static const String supportPhone = '+1-800-MEALMATES';
  static const String supportWebsite = 'https://mealmates.com/support';

  // Legal Information
  static const String privacyPolicyUrl = 'https://mealmates.com/privacy';
  static const String termsOfServiceUrl = 'https://mealmates.com/terms';
  static const String cookiePolicyUrl = 'https://mealmates.com/cookies';
}
