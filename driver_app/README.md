# Driver App

A comprehensive Flutter-based driver application with advanced Google Maps integration, real-time navigation, and intelligent route planning.

## 🚗 Features

### 🗺️ Advanced Map Integration
- **Google Maps Integration** with API key: `AIzaSyA4KwP-3e2uCBycsIHKBHGpP2uW3VIsX2A`
- **Real-time Location Tracking** with automatic updates
- **Default Location**: Chandmari, Guwahati, Assam (fallback when device location unavailable)
- **Traffic Layer Toggle** for real-time traffic information
- **Interactive Markers** for current location and destinations

### 🛣️ Smart Navigation & Routing
- **Multiple Route Options** with alternative path suggestions
- **Real-time Traffic Integration** with delay calculations
- **Polyline Visualization** with different styles for route alternatives
- **Route Comparison** showing time, distance, and traffic conditions
- **Intelligent Route Selection** with fastest/shortest/eco-friendly options

### ⏱️ Travel Time & Cost Estimation
- **Accurate ETA Calculation** with traffic considerations
- **Fuel Cost Estimation** based on distance and consumption
- **Traffic Delay Notifications** (Heavy/Light/Clear roads)
- **Real-time Updates** as conditions change

### 🔍 Destination Search & Places
- **Smart Destination Search** with Google Places API integration
- **Predefined Popular Locations** in Guwahati area:
  - Guwahati Railway Station
  - Lokpriya Gopinath Bordoloi Airport
  - Kamakhya Temple
  - Fancy Bazaar
  - Dispur
- **Nearby Places Discovery**:
  - ⛽ Fuel Stations
  - 🅿️ Parking Areas
  - 🍽️ Restaurants
  - 🚨 Emergency Services

### 🎯 Quick Actions & Utilities
- **Emergency SOS** with location sharing
- **Traffic Reporting** (Accidents, Road Work, Heavy Traffic)
- **Location Sharing** capabilities
- **Real-time Location Streaming** for continuous updates

### 📱 Enhanced User Experience
- **Intuitive UI** with Material Design 3
- **Accessibility Support** with proper semantics
- **Responsive Design** for different screen sizes
- **Dark/Light Theme** support
- **Smooth Animations** and transitions

## 🛠️ Technical Implementation

### Architecture
- **Clean Architecture** with separation of concerns
- **Service Layer** for API interactions
- **Model Classes** for data representation
- **Widget Composition** for reusable UI components

### Key Services
- **LocationService**: GPS tracking and permissions
- **DirectionsService**: Google Directions API integration
- **Real-time Updates**: Stream-based location tracking

### Dependencies
```yaml
dependencies:
  google_maps_flutter: ^2.5.0
  geolocator: ^10.1.0
  geocoding: ^2.1.1
  http: ^1.1.0
  google_polyline_algorithm: ^3.1.0
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.7.2 or higher)
- Android Studio / VS Code
- Google Maps API key

### Installation
1. Clone the repository
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run the app:
   ```bash
   flutter run
   ```

### Configuration
The Google Maps API key is already configured in the app. For production use, ensure you:
1. Restrict the API key to your app's package name
2. Enable required APIs:
   - Maps SDK for Android/iOS
   - Directions API
   - Places API
   - Geocoding API

## 📱 App Structure

```
lib/
├── models/
│   ├── directions.dart          # Route and navigation data
│   ├── trip.dart               # Trip information
│   └── message.dart            # Communication data
├── screens/
│   ├── home/
│   │   ├── map_home_screen.dart    # Main map interface
│   │   └── dashboard_screen.dart   # Driver dashboard
│   ├── trips/                  # Trip management
│   ├── communication/          # Messaging features
│   └── profile/               # User profile
├── services/
│   ├── location_service.dart   # GPS and location handling
│   └── directions_service.dart # Google Maps API integration
├── widgets/
│   ├── enhanced_trip_info_card.dart  # Detailed trip information
│   ├── map_quick_actions.dart        # Quick action buttons
│   ├── destination_search_widget.dart # Search functionality
│   └── navigation/             # Navigation components
└── utils/
    └── theme.dart             # App theming and colors
```

## 🎨 UI Components

### Enhanced Trip Info Card
- Distance, time, and ETA display
- Fuel cost calculation
- Traffic condition indicators
- Route alternatives selector
- Detailed route information modal

### Map Quick Actions
- Fuel station finder
- Parking locator
- Restaurant discovery
- Emergency SOS button

### Smart Search
- Real-time place search
- Popular destinations
- Address autocomplete
- Location history

## 🔧 Advanced Features

### Real-time Tracking
- Continuous location updates
- Route recalculation on deviation
- Traffic condition monitoring
- Automatic ETA adjustments

### Route Intelligence
- Multiple route comparison
- Traffic-aware routing
- Fuel-efficient path suggestions
- Real-time route optimization

### Safety Features
- Emergency contact integration
- Location sharing
- Traffic hazard reporting
- SOS functionality

## 🌟 Future Enhancements

- [ ] Voice navigation
- [ ] Offline map support
- [ ] Driver performance analytics
- [ ] Integration with delivery platforms
- [ ] Multi-language support
- [ ] Night mode optimization
- [ ] Weather integration
- [ ] Fuel price tracking

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📞 Support

For support and questions, please open an issue in the repository.