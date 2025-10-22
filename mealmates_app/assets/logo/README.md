# MealMates App Logo

## 🍴 Custom Fork and Knife Logo

This directory contains the custom MealMates app logo featuring a fork and knife design in a green theme.

### Logo Design
- **Theme**: Green color scheme matching the app's primary colors
- **Design**: Circular logo with fork and knife utensils
- **Colors**: 
  - Primary: #4CAF50 (Green)
  - Dark: #2E7D32 (Dark Green)
  - Accent: #66BB6A (Light Green)

### Files
- `app_logo.svg` - Vector version of the logo
- `app_logo.png` - High-resolution PNG for app icons
- `app_logo_widget.dart` - Flutter widget for rendering the logo

### Usage
The logo is used as the app icon across all platforms:
- Android: Adaptive icon with green background
- iOS: Standard app icon
- Web: Favicon and PWA icon
- Windows/macOS: Desktop app icon

### Generation
To generate the PNG logo from the SVG or widget:
1. Use the Flutter widget: `AppLogoWidget`
2. Export as high-resolution PNG
3. Place in this directory as `app_logo.png`

### App Icon Configuration
The logo is configured in `pubspec.yaml` using `flutter_launcher_icons`:
```yaml
flutter_launcher_icons:
  android: "launcher_icon"
  ios: true
  web:
    generate: true
    image_path: "assets/logo/app_logo.png"
    background_color: "#2E7D32"
    theme_color: "#4CAF50"
```
