# 🍽️ MealMates - Food Donation & Sharing Platform

[![Flutter](https://img.shields.io/badge/Flutter-3.9.0-blue.svg)](https://flutter.dev/)
[![Firebase](https://img.shields.io/badge/Firebase-Google-orange.svg)](https://firebase.google.com/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

**MealMates** is a comprehensive food donation and sharing platform built with Flutter and Firebase. It connects food donors with recipients in need, helping reduce food waste while supporting communities.

## 🌟 Features

### 👥 User Management
- **Dual Role System**: Users can be either donors or recipients
- **Profile Management**: Complete user profiles with preferences and location
- **Authentication**: Secure Firebase Authentication with email/password
- **Role-based Dashboards**: Customized interfaces for donors and recipients

### 🍕 Donation System
- **Create Donations**: Post food donations with images and details
- **Edit Donations**: Modify donations before they're requested
- **Real-time Updates**: Live donation status updates
- **Image Support**: Upload and display donation images
- **Location-based**: GPS location and address integration

### 🤝 Matching System
- **Request Donations**: Recipients can request available donations
- **Edit/Delete Requests**: Manage donation requests
- **Real-time Matching**: Instant notifications for matches
- **Status Tracking**: Track donation and request statuses

### 📍 Location Services
- **GPS Integration**: High-accuracy location services
- **Address Geocoding**: Convert coordinates to readable addresses
- **District-based Filtering**: Show donations from user's district
- **Distance Calculations**: Calculate distances between users

### 💬 Communication
- **Real-time Chat**: In-app messaging between donors and recipients
- **Notifications**: Push notifications for matches and updates
- **Feedback System**: Rate and review users after interactions

### 🙏 Thank You Posts
- **Post Creation**: Recipients can create thank you posts after receiving donations
- **Image Support**: Upload multiple images (up to 3) with posts
- **Automatic Sharing**: Posts automatically appear on both recipient and donor profiles
- **Personalized Messages**: Dynamic content with real donor/recipient names
- **Cross-Platform Images**: ImageBB integration for web and mobile compatibility

### 🎨 User Experience
- **Responsive Design**: Works on mobile, tablet, and desktop
- **Dark/Light Theme**: Theme switching support
- **Multi-language**: English, Sinhala, and Tamil support
- **Smooth Animations**: Polished UI with smooth transitions

## 🏗️ Technical Architecture

### Frontend (Flutter)
- **Framework**: Flutter 3.9.0
- **State Management**: Provider pattern
- **UI Components**: Material Design 3
- **Navigation**: Named routes with proper navigation stack
- **Responsive**: LayoutBuilder and ResponsiveWrapper

### Backend (Firebase)
- **Authentication**: Firebase Auth
- **Database**: Cloud Firestore with real-time updates
- **Storage**: Firebase Storage for images
- **Functions**: Cloud Functions for server-side logic
- **Hosting**: Firebase Hosting for web deployment
- **Image Hosting**: ImageBB integration for cross-platform image support

### Data Models
```dart
// Core Models
- UserModel: User profiles and preferences
- DonationModel: Food donation data
- MatchModel: Donor-recipient connections
- AdvertisementModel: Promotional content
- FeedbackModel: User ratings and reviews
- NotificationModel: User notifications
- ThankYouPost: Thank you posts with images and messages
- PostSharingRequest: Sharing requests for thank you posts
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.9.0 or higher
- Dart SDK 3.0.0 or higher
- Firebase CLI
- Android Studio / VS Code
- Git

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/mealmates-app.git
   cd mealmates-app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   ```bash
   # Install Firebase CLI
   npm install -g firebase-tools
   
   # Login to Firebase
   firebase login
   
   # Initialize Firebase (if not already done)
   firebase init
   ```

4. **Configure Firebase**
   - Copy your Firebase configuration to `lib/firebase_options.dart`
   - Ensure `google-services.json` is in `android/app/`
   - Deploy Firestore rules and indexes:
     ```bash
     firebase deploy --only firestore:rules,firestore:indexes
     ```

### Required Firestore Indexes
The app requires specific composite indexes for optimal performance:

```json
{
  "indexes": [
    {
      "collectionGroup": "thank_you_posts",
      "queryScope": "COLLECTION",
      "fields": [
        {"fieldPath": "recipientId", "order": "ASCENDING"},
        {"fieldPath": "createdAt", "order": "DESCENDING"}
      ]
    },
    {
      "collectionGroup": "thank_you_posts", 
      "queryScope": "COLLECTION",
      "fields": [
        {"fieldPath": "donorId", "order": "ASCENDING"},
        {"fieldPath": "isSharedOnDonorProfile", "order": "ASCENDING"},
        {"fieldPath": "createdAt", "order": "DESCENDING"}
      ]
    }
  ]
}
```

5. **Run the app**
   ```bash
   # Debug mode
   flutter run
   
   # Release mode
   flutter run --release
   ```

## 📱 Platform Support

### Mobile
- **Android**: API level 21+ (Android 5.0+)
- **iOS**: iOS 11.0+

### Web
- **Progressive Web App (PWA)** support
- **Responsive design** for all screen sizes
- **Firebase Hosting** ready

### Desktop
- **Windows**: Windows 10+
- **macOS**: macOS 10.14+
- **Linux**: Ubuntu 18.04+

## 🔧 Configuration

### Firebase Configuration
The app uses Firebase for backend services. Ensure the following are configured:

1. **Firebase Project**: `mealmatesapp-22dd1`
2. **Authentication**: Email/password enabled
3. **Firestore**: Database with proper security rules
4. **Storage**: Image storage with security rules
5. **Cloud Functions**: Server-side logic for ratings

### Environment Variables
Create a `.env` file in the root directory:
```env
FIREBASE_API_KEY=your_api_key
FIREBASE_PROJECT_ID=mealmatesapp-22dd1
FIREBASE_MESSAGING_SENDER_ID=577156793782
```

## 📊 Database Structure

### Firestore Collections

#### Users Collection (`users`)
```javascript
{
  id: "user_id",
  email: "user@example.com",
  name: "User Name",
  role: "donor" | "recipient",
  phone: "+1234567890",
  address: "User Address",
  latitude: 6.9271,
  longitude: 79.8612,
  district: "Colombo",
  preferences: {
    foodTypes: ["vegetarian", "non-vegetarian"],
    maxDistance: 10
  },
  rating: 4.5,
  totalRatings: 10,
  isVerified: true,
  createdAt: timestamp,
  updatedAt: timestamp
}
```

#### Donations Collection (`donations`)
```javascript
{
  id: "donation_id",
  donorId: "user_id",
  title: "Fresh Vegetables",
  description: "Fresh vegetables from garden",
  foodType: "vegetarian",
  quantity: 5,
  unit: "kg",
  expiryDate: timestamp,
  pickupLocation: "Colombo 07",
  district: "Colombo",
  latitude: 6.9271,
  longitude: 79.8612,
  images: ["image_url_1", "image_url_2"],
  status: "available" | "reserved" | "completed" | "expired",
  createdAt: timestamp,
  updatedAt: timestamp
}
```

#### Matches Collection (`matches`)
```javascript
{
  id: "match_id",
  donationId: "donation_id",
  donorId: "donor_user_id",
  recipientId: "recipient_user_id",
  status: "pending" | "accepted" | "completed" | "cancelled",
  requestedAt: timestamp,
  acceptedAt: timestamp,
  completedAt: timestamp,
  notes: "Special instructions"
}
```

#### Thank You Posts Collection (`thank_you_posts`)
```javascript
{
  id: "post_id",
  recipientId: "recipient_user_id",
  recipientName: "Recipient Name",
  recipientProfileImage: "profile_image_url",
  donorId: "donor_user_id",
  donorName: "Donor Name",
  donationId: "donation_id",
  title: "Optional Title",
  message: "Thank you message",
  imageUrls: ["image_url_1", "image_url_2", "image_url_3"],
  createdAt: timestamp,
  status: "shared",
  isSharedOnDonorProfile: true
}
```

## 🔐 Security

### Firestore Security Rules
- **Users**: Read public, write own data only
- **Donations**: Read public, write authenticated users
- **Matches**: Read by participants only
- **Feedback**: Read public, write by participants only
- **Chat**: Read/write by participants only
- **Thank You Posts**: Read public, write by recipients only
- **Notifications**: Read/write by owner only

### Storage Security Rules
- **Profile Images**: Public read, own write
- **Donation Images**: Public read, authenticated write
- **Advertisement Images**: Public read, authenticated write
- **Thank You Post Images**: Hosted on ImageBB, public access

## 🚀 Deployment

### Android
```bash
# Build APK
flutter build apk --release

# Build App Bundle (recommended for Play Store)
flutter build appbundle --release
```

### iOS
```bash
# Build iOS app
flutter build ios --release
```

### Web
```bash
# Build web app
flutter build web --release

# Deploy to Firebase Hosting
firebase deploy --only hosting
```

## 🧪 Testing

### Unit Tests
```bash
flutter test
```

### Integration Tests
```bash
flutter test integration_test/
```

### Widget Tests
```bash
flutter test test/widget_test.dart
```

## 🆕 Recent Updates

### Version 2.0.0 - Thank You Posts Feature
- **New Feature**: Thank you posts system for recipients to express gratitude
- **Image Support**: Upload up to 3 images per thank you post
- **Automatic Sharing**: Posts automatically appear on both recipient and donor profiles
- **Cross-Platform**: Full support for web, mobile, and desktop platforms
- **Dynamic Content**: Personalized messages with real user names
- **ImageBB Integration**: Reliable image hosting for all platforms

### Performance Improvements
- **Notification System**: Optimized notification loading and caching
- **State Management**: Enhanced Provider pattern with better performance
- **Image Handling**: Improved image upload and display across platforms
- **UI/UX**: Removed hardcoded elements and improved user experience

### Bug Fixes
- **Profile Display**: Fixed thank you posts not appearing on donor profiles
- **Image Upload**: Resolved image upload issues on Flutter Web
- **Notification Flow**: Fixed notification creation and display
- **User Interface**: Cleaned up debug elements and hardcoded text

## 📈 Performance Optimizations

### Implemented Optimizations
- **Query Limits**: Limited Firestore queries to prevent data overload
- **Parallel Loading**: Critical data loads first, secondary data in parallel
- **Image Optimization**: Compressed images for faster loading
- **Code Minification**: Production builds are minified
- **Resource Shrinking**: Unused resources removed in release builds
- **Caching System**: Intelligent caching for thank you posts and notifications
- **State Management**: Optimized Provider pattern with Selector widgets
- **Image Hosting**: ImageBB integration for cross-platform image support

### Performance Metrics
- **App Startup**: ~1.5 seconds
- **Data Loading**: Parallel loading for faster UI
- **Real-time Updates**: <1 second latency
- **Navigation**: Instant transitions

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Guidelines
- Follow Flutter/Dart style guidelines
- Write tests for new features
- Update documentation for API changes
- Use meaningful commit messages

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **Flutter Team** for the amazing framework
- **Firebase Team** for the robust backend services
- **Material Design** for the beautiful UI components
- **Open Source Community** for various packages and tools

## 📞 Support

For support, email support@mealmates.app or join our community Discord server.

## 🔗 Links

- **Website**: [https://mealmates.app](https://mealmates.app)
- **Documentation**: [https://docs.mealmates.app](https://docs.mealmates.app)
- **Firebase Console**: [https://console.firebase.google.com/project/mealmatesapp-22dd1](https://console.firebase.google.com/project/mealmatesapp-22dd1)

---

**Made with ❤️ for reducing food waste and helping communities**