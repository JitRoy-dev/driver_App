# Driver App Setup Instructions

## 🚀 Quick Start Guide

### Prerequisites
1. **Flutter SDK** (3.7.2 or higher)
2. **Android Studio** or **VS Code** with Flutter extensions
3. **Android device** or **emulator** for testing
4. **Developer Mode enabled** on Windows (for symlink support)

### Enable Developer Mode on Windows
1. Open Settings (Windows + I)
2. Go to "Update & Security" → "For developers"
3. Enable "Developer Mode"
4. Restart your computer if prompted

### Installation Steps

1. **Clone and Navigate**
   ```bash
   cd driver_app
   ```

2. **Install Dependencies**
   ```bash
   flutter pub get
   ```

3. **Run Code Analysis**
   ```bash
   flutter analyze
   ```

4. **Connect Device or Start Emulator**
   ```bash
   flutter devices
   ```

5. **Run the App**
   ```bash
   flutter run
   ```

## 🗺️ Google Maps Configuration

### API Key Setup
The app is pre-configured with the Google Maps API key: `AIzaSyA4KwP-3e2uCBycsIHKBHGpP2uW3VIsX2A`

### Required APIs (Enable in Google Cloud Console)
- **Maps SDK for Android**
- **Maps SDK for iOS**
- **Directions API**
- **Places API**
- **Geocoding API**

### Platform Configuration

#### Android (Already Configured)
- API key added to `android/app/src/main/AndroidManifest.xml`
- Location permissions added
- Internet permission added

#### iOS (Already Configured)
- API key added to `ios/Runner/AppDelegate.swift`
- Location permissions added to `ios/Runner/Info.plist`

## 📱 Features Overview

### 🗺️ Map Features
- **Real-time location tracking**
- **Interactive Google Maps**
- **Traffic layer toggle**
- **Multiple route alternatives**
- **Polyline visualization**

### 🛣️ Navigation Features
- **Smart destination search**
- **Route comparison**
- **Traffic-aware routing**
- **ETA calculation**
- **Fuel cost estimation**

### 🎯 Quick Actions
- **Find fuel stations**
- **Locate parking**
- **Discover restaurants**
- **Emergency SOS**
- **Traffic reporting**

### 📊 Trip Information
- **Distance and time display**
- **Fuel cost calculation**
- **Traffic condition indicators**
- **Route alternatives**
- **Detailed trip breakdown**

## 🛠️ Troubleshooting

### Common Issues

1. **"Building with plugins requires symlink support"**
   - Enable Developer Mode in Windows Settings
   - Restart your computer

2. **"No devices found"**
   - Connect Android device with USB debugging enabled
   - Or start Android emulator from Android Studio

3. **Google Maps not loading**
   - Verify API key is correct
   - Check that required APIs are enabled in Google Cloud Console
   - Ensure internet connection is available

4. **Location not working**
   - Grant location permissions when prompted
   - Check that location services are enabled on device

### Build Commands

```bash
# Clean build
flutter clean
flutter pub get

# Debug build
flutter run --debug

# Release build
flutter build apk --release

# iOS build (on macOS)
flutter build ios --release
```

## 🔧 Development

### Project Structure
```
lib/
├── models/           # Data models
├── screens/          # UI screens
├── services/         # API services
├── widgets/          # Reusable widgets
└── utils/           # Utilities and themes
```

### Key Files
- `lib/screens/home/map_home_screen.dart` - Main map interface
- `lib/services/directions_service.dart` - Google Maps API integration
- `lib/services/location_service.dart` - GPS and location handling
- `lib/widgets/enhanced_trip_info_card.dart` - Trip information display

### Adding New Features
1. Create new widgets in `lib/widgets/`
2. Add new screens in `lib/screens/`
3. Update services in `lib/services/`
4. Follow existing code patterns and naming conventions

## 📋 Testing

### Run Tests
```bash
flutter test
```

### Code Analysis
```bash
flutter analyze
```

### Performance Testing
```bash
flutter run --profile
```

## 🚀 Deployment

### Android
```bash
flutter build apk --release
```

### iOS (requires macOS)
```bash
flutter build ios --release
```

## 📞 Support

If you encounter any issues:
1. Check this troubleshooting guide
2. Run `flutter doctor` to diagnose issues
3. Ensure all prerequisites are met
4. Check Google Cloud Console for API quotas

## 🎉 Success!

Once setup is complete, you'll have a fully functional driver app with:
- ✅ Real-time Google Maps integration
- ✅ GPS location tracking
- ✅ Route planning and navigation
- ✅ Traffic information
- ✅ Fuel cost estimation
- ✅ Emergency features
- ✅ Professional UI/UX

Happy driving! 🚗💨