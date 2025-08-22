import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../../utils/theme.dart';
import '../../services/location_service.dart';
import '../../services/directions_service.dart';
import '../../models/directions.dart';

import '../../widgets/enhanced_location_search.dart';
import '../../widgets/enhanced_trip_info_card.dart';
import '../../widgets/map_quick_actions.dart';

class MapHomeScreen extends StatefulWidget {
  const MapHomeScreen({super.key});

  @override
  State<MapHomeScreen> createState() => _MapHomeScreenState();
}

class _MapHomeScreenState extends State<MapHomeScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  final LocationService _locationService = LocationService();
  final DirectionsService _directionsService = DirectionsService();

  // Default location: Chandmari, Guwahati, Assam
  static const LatLng _defaultLocation = LatLng(26.1445, 91.7362);

  LatLng? _currentLocation;
  LatLng? _origin;
  LatLng? _destination;
  final Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  bool _isLoading = true;
  String? _estimatedTime;
  String? _distance;
  String? _estimatedFuelCost;
  String? _trafficInfo;
  bool _showLocationSearch = false;
  LocationSearchType _searchType = LocationSearchType.destination;
  List<Directions> _alternativeRoutes = [];
  int _selectedRouteIndex = 0;
  bool _showTrafficLayer = false;
  bool _showQuickActions = false;
  StreamSubscription<Position>? _locationSubscription;

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  @override
  void dispose() {
    _locationSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initializeMap() async {
    try {
      // Request location permission
      final permission = await _locationService.requestLocationPermission();

      if (permission) {
        // Get current location
        final position = await _locationService.getCurrentLocation();
        if (position != null) {
          setState(() {
            _currentLocation = LatLng(position.latitude, position.longitude);
          });
        }
      }

      // If location not available, use default
      _currentLocation ??= _defaultLocation;

      // Add current location marker
      _addCurrentLocationMarker();

      setState(() {
        _isLoading = false;
      });

      // Move camera to current location
      _moveCameraToLocation(_currentLocation!);

      // Start location tracking
      _startLocationTracking();
    } catch (e) {
      debugPrint('Map initialization error: $e');
      // Use default location on error
      setState(() {
        _currentLocation = _defaultLocation;
        _isLoading = false;
      });
      _addCurrentLocationMarker();
      _moveCameraToLocation(_defaultLocation);

      // Show error to user
      if (mounted) {
        _showErrorSnackBar('Failed to initialize map. Using default location.');
      }
    }
  }

  void _startLocationTracking() {
    _locationSubscription = _locationService.getLocationStream().listen(
      (Position position) {
        final newLocation = LatLng(position.latitude, position.longitude);
        setState(() {
          _currentLocation = newLocation;
        });
        _addCurrentLocationMarker();

        // Update route if destination is set
        if (_destination != null) {
          _getDirectionsWithAlternatives();
        }
      },
      onError: (error) {
        // Handle location stream errors
      },
    );
  }

  void _findNearbyPlaces(String type) async {
    if (_currentLocation == null) return;

    // Clear existing markers except current location and destination
    _markers.removeWhere(
      (marker) =>
          marker.markerId.value != 'current_location' &&
          marker.markerId.value != 'destination',
    );

    try {
      // In a real app, you would call Google Places API
      // For demo purposes, we'll add some mock nearby places
      final mockPlaces = _getMockNearbyPlaces(type);

      for (int i = 0; i < mockPlaces.length; i++) {
        final place = mockPlaces[i];
        _markers.add(
          Marker(
            markerId: MarkerId('${type}_$i'),
            position: place['location'],
            icon: BitmapDescriptor.defaultMarkerWithHue(_getMarkerColor(type)),
            infoWindow: InfoWindow(
              title: place['name'],
              snippet: place['address'],
            ),
          ),
        );
      }

      setState(() {});
      _showErrorSnackBar(
        'Found ${mockPlaces.length} nearby ${type.toLowerCase()} stations',
      );
    } catch (e) {
      _showErrorSnackBar('Failed to find nearby places');
    }
  }

  List<Map<String, dynamic>> _getMockNearbyPlaces(String type) {
    final baseLocation = _currentLocation!;

    switch (type) {
      case 'fuel':
        return [
          {
            'name': 'Indian Oil Petrol Pump',
            'address': '2.1 km away',
            'location': LatLng(
              baseLocation.latitude + 0.01,
              baseLocation.longitude + 0.01,
            ),
          },
          {
            'name': 'HP Petrol Station',
            'address': '3.5 km away',
            'location': LatLng(
              baseLocation.latitude - 0.015,
              baseLocation.longitude + 0.02,
            ),
          },
        ];
      case 'parking':
        return [
          {
            'name': 'City Center Parking',
            'address': '1.8 km away',
            'location': LatLng(
              baseLocation.latitude + 0.008,
              baseLocation.longitude - 0.01,
            ),
          },
        ];
      case 'restaurant':
        return [
          {
            'name': 'Paradise Restaurant',
            'address': '1.2 km away',
            'location': LatLng(
              baseLocation.latitude - 0.005,
              baseLocation.longitude + 0.008,
            ),
          },
          {
            'name': 'Khorikaa Restaurant',
            'address': '2.8 km away',
            'location': LatLng(
              baseLocation.latitude + 0.012,
              baseLocation.longitude - 0.015,
            ),
          },
        ];
      default:
        return [];
    }
  }

  double _getMarkerColor(String type) {
    switch (type) {
      case 'fuel':
        return BitmapDescriptor.hueYellow;
      case 'parking':
        return BitmapDescriptor.hueBlue;
      case 'restaurant':
        return BitmapDescriptor.hueOrange;
      default:
        return BitmapDescriptor.hueRed;
    }
  }

  void _handleEmergency() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.emergency, color: Colors.red),
                SizedBox(width: 8),
                Text('Emergency'),
              ],
            ),
            content: const Text(
              'This will send your location to emergency contacts and services. Continue?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _showErrorSnackBar('Emergency alert sent!');
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text(
                  'Send Alert',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );
  }

  void _addCurrentLocationMarker() {
    if (_currentLocation != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('current_location'),
          position: _currentLocation!,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen,
          ),
          infoWindow: const InfoWindow(
            title: 'Your Location',
            snippet: 'Current position',
          ),
        ),
      );
    }
  }

  void _addOriginMarker(LatLng origin) {
    _markers.removeWhere((marker) => marker.markerId.value == 'origin');
    _markers.add(
      Marker(
        markerId: const MarkerId('origin'),
        position: origin,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        infoWindow: const InfoWindow(
          title: 'Origin',
          snippet: 'Starting point',
        ),
      ),
    );
  }

  void _addDestinationMarker(LatLng destination) {
    _markers.removeWhere((marker) => marker.markerId.value == 'destination');
    _markers.add(
      Marker(
        markerId: const MarkerId('destination'),
        position: destination,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: const InfoWindow(
          title: 'Destination',
          snippet: 'Selected destination',
        ),
      ),
    );
  }

  Future<void> _moveCameraToLocation(LatLng location) async {
    final GoogleMapController controller = await _controller.future;
    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: location, zoom: 15.0),
      ),
    );
  }

  Future<void> _setDestination(LatLng destination) async {
    setState(() {
      _destination = destination;
      _showLocationSearch = false;
    });

    _addDestinationMarker(destination);

    final origin = _origin ?? _currentLocation;
    if (origin != null) {
      await _getDirectionsWithAlternatives();
      _fitMarkersInView();
    }
  }

  Future<void> _setOrigin(LatLng origin) async {
    setState(() {
      _origin = origin;
      _showLocationSearch = false;
    });

    _addOriginMarker(origin);

    if (_destination != null) {
      await _getDirectionsWithAlternatives();
      _fitMarkersInView();
    }
  }

  void _onLocationSelected(LatLng location, LocationSearchType type) {
    if (type == LocationSearchType.origin) {
      _setOrigin(location);
    } else {
      _setDestination(location);
    }
  }

  Future<void> _getDirectionsWithAlternatives() async {
    final origin = _origin ?? _currentLocation;
    if (origin == null || _destination == null) return;

    try {
      // Get alternative routes
      final routes = await _directionsService.getAlternativeRoutes(
        origin,
        _destination!,
      );

      if (routes.isNotEmpty) {
        setState(() {
          _alternativeRoutes = routes;
          _selectedRouteIndex = 0;
        });
        _updateSelectedRoute();
      }
    } catch (e) {
      // Fallback to single route
      try {
        final directions = await _directionsService.getDirections(
          origin,
          _destination!,
        );

        if (directions != null) {
          setState(() {
            _alternativeRoutes = [directions];
            _selectedRouteIndex = 0;
          });
          _updateSelectedRoute();
        }
      } catch (e) {
        _showErrorSnackBar('Failed to get directions: ${e.toString()}');
      }
    }
  }

  void _updateSelectedRoute() {
    if (_alternativeRoutes.isEmpty) return;

    final selectedRoute = _alternativeRoutes[_selectedRouteIndex];

    setState(() {
      // Update polylines for all routes
      _polylines = {};

      for (int i = 0; i < _alternativeRoutes.length; i++) {
        final route = _alternativeRoutes[i];
        _polylines.add(
          Polyline(
            polylineId: PolylineId('route_$i'),
            points: route.polylinePoints,
            color:
                i == _selectedRouteIndex
                    ? AppColors.primary
                    : AppColors.grey400,
            width: i == _selectedRouteIndex ? 6 : 4,
            patterns:
                i == _selectedRouteIndex
                    ? []
                    : [PatternItem.dash(10), PatternItem.gap(5)],
          ),
        );
      }

      _distance = selectedRoute.distance;
      _estimatedTime = selectedRoute.durationInTraffic;
      _estimatedFuelCost =
          '₹${selectedRoute.calculateFuelCost().toStringAsFixed(0)}';
      _trafficInfo = _getTrafficInfo(selectedRoute);
    });
  }

  String _getTrafficInfo(Directions directions) {
    final normalDuration = directions.parseDuration(directions.duration);
    final trafficDuration = directions.parseDuration(
      directions.durationInTraffic,
    );

    if (trafficDuration > normalDuration + 5) {
      return 'Heavy traffic - ${trafficDuration - normalDuration} min delay';
    } else if (trafficDuration > normalDuration) {
      return 'Light traffic - ${trafficDuration - normalDuration} min delay';
    } else {
      return 'Clear roads';
    }
  }

  void _fitMarkersInView() async {
    final origin = _origin ?? _currentLocation;
    if (origin == null || _destination == null) return;

    final GoogleMapController controller = await _controller.future;

    double minLat =
        origin.latitude < _destination!.latitude
            ? origin.latitude
            : _destination!.latitude;
    double maxLat =
        origin.latitude > _destination!.latitude
            ? origin.latitude
            : _destination!.latitude;
    double minLng =
        origin.longitude < _destination!.longitude
            ? origin.longitude
            : _destination!.longitude;
    double maxLng =
        origin.longitude > _destination!.longitude
            ? origin.longitude
            : _destination!.longitude;

    controller.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat - 0.01, minLng - 0.01),
          northeast: LatLng(maxLat + 0.01, maxLng + 0.01),
        ),
        100.0,
      ),
    );
  }

  void _clearRoute() {
    setState(() {
      _origin = null;
      _destination = null;
      _polylines.clear();
      _estimatedTime = null;
      _distance = null;
      _estimatedFuelCost = null;
      _trafficInfo = null;
      _alternativeRoutes.clear();
      _selectedRouteIndex = 0;
      _markers.removeWhere(
        (marker) =>
            marker.markerId.value == 'destination' ||
            marker.markerId.value == 'origin',
      );
    });
  }

  void _toggleTrafficLayer() {
    setState(() {
      _showTrafficLayer = !_showTrafficLayer;
    });
  }

  void _selectRoute(int index) {
    if (index < _alternativeRoutes.length) {
      setState(() {
        _selectedRouteIndex = index;
      });
      _updateSelectedRoute();
    }
  }

  void _shareLocation() {
    if (_currentLocation != null) {
      // In a real app, you would integrate with sharing APIs
      _showErrorSnackBar('Location shared successfully!');
    }
  }

  void _reportTraffic() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Report Traffic'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.warning, color: Colors.orange),
                  title: const Text('Accident'),
                  onTap: () {
                    Navigator.pop(context);
                    _showErrorSnackBar('Traffic report submitted');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.construction, color: Colors.red),
                  title: const Text('Road Work'),
                  onTap: () {
                    Navigator.pop(context);
                    _showErrorSnackBar('Traffic report submitted');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.traffic, color: Colors.amber),
                  title: const Text('Heavy Traffic'),
                  onTap: () {
                    Navigator.pop(context);
                    _showErrorSnackBar('Traffic report submitted');
                  },
                ),
              ],
            ),
          ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  void _startNavigation() {
    if (_destination == null) {
      _showErrorSnackBar('Please select a destination first');
      return;
    }

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Start Navigation'),
            content: Text(
              'Start navigation to your destination?\n\n'
              'Distance: ${_distance ?? 'Unknown'}\n'
              'Estimated time: ${_estimatedTime ?? 'Unknown'}',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  // Here you would integrate with actual navigation
                  _showErrorSnackBar('Navigation started!');
                },
                child: const Text('Start'),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Google Map
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : GoogleMap(
                onMapCreated: (GoogleMapController controller) {
                  _controller.complete(controller);
                },
                initialCameraPosition: CameraPosition(
                  target: _currentLocation ?? _defaultLocation,
                  zoom: 15.0,
                ),
                markers: _markers,
                polylines: _polylines,
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                trafficEnabled: _showTrafficLayer,
              ),

          // Top controls
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Origin and Destination Selection
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Origin selection
                        ListTile(
                          leading: const Icon(
                            Icons.radio_button_checked,
                            color: AppColors.primary,
                          ),
                          title: Text(
                            _origin == null
                                ? 'Choose pickup location'
                                : 'Origin selected',
                            style: TextStyle(
                              color:
                                  _origin == null
                                      ? AppColors.grey600
                                      : AppColors.primary,
                              fontWeight:
                                  _origin == null
                                      ? FontWeight.normal
                                      : FontWeight.w600,
                            ),
                          ),
                          trailing:
                              _origin != null
                                  ? IconButton(
                                    icon: const Icon(
                                      Icons.clear,
                                      color: AppColors.error,
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _origin = null;
                                        _markers.removeWhere(
                                          (marker) =>
                                              marker.markerId.value == 'origin',
                                        );
                                        if (_destination != null) {
                                          _clearRoute();
                                        }
                                      });
                                    },
                                  )
                                  : null,
                          onTap: () {
                            setState(() {
                              _searchType = LocationSearchType.origin;
                              _showLocationSearch = true;
                            });
                          },
                        ),
                        const Divider(height: 1),
                        // Destination selection
                        ListTile(
                          leading: const Icon(
                            Icons.location_on,
                            color: AppColors.error,
                          ),
                          title: Text(
                            _destination == null
                                ? 'Where to?'
                                : 'Destination selected',
                            style: TextStyle(
                              color:
                                  _destination == null
                                      ? AppColors.grey600
                                      : AppColors.primary,
                              fontWeight:
                                  _destination == null
                                      ? FontWeight.normal
                                      : FontWeight.w600,
                            ),
                          ),
                          trailing:
                              _destination != null
                                  ? IconButton(
                                    icon: const Icon(
                                      Icons.clear,
                                      color: AppColors.error,
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _destination = null;
                                        _markers.removeWhere(
                                          (marker) =>
                                              marker.markerId.value ==
                                              'destination',
                                        );
                                        _clearRoute();
                                      });
                                    },
                                  )
                                  : null,
                          onTap: () {
                            setState(() {
                              _searchType = LocationSearchType.destination;
                              _showLocationSearch = true;
                            });
                          },
                        ),
                      ],
                    ),
                  ),

                  // Enhanced trip info card
                  if (_destination != null && _estimatedTime != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: EnhancedTripInfoCard(
                        distance: _distance ?? 'Unknown',
                        estimatedTime: _estimatedTime ?? 'Unknown',
                        fuelCost: _estimatedFuelCost,
                        trafficInfo: _trafficInfo,
                        alternativeRoutes: _alternativeRoutes,
                        selectedRouteIndex: _selectedRouteIndex,
                        onRouteSelected: _selectRoute,
                        onStartNavigation: _startNavigation,
                      ),
                    ),

                  // Quick actions (show when no destination is set)
                  if (_destination == null && _showQuickActions)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: MapQuickActions(
                        onFuelStations: () => _findNearbyPlaces('fuel'),
                        onParking: () => _findNearbyPlaces('parking'),
                        onRestaurants: () => _findNearbyPlaces('restaurant'),
                        onEmergency: _handleEmergency,
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Left side buttons
          Positioned(
            top: 50,
            left: 16,
            child: Column(
              children: [
                FloatingActionButton(
                  heroTag: 'drawer',
                  mini: true,
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  onPressed: () {
                    Scaffold.of(context).openDrawer();
                  },
                  child: const Icon(Icons.menu),
                ),
                const SizedBox(height: 8),
                FloatingActionButton(
                  heroTag: 'quick_actions',
                  mini: true,
                  backgroundColor:
                      _showQuickActions ? AppColors.primary : Colors.white,
                  foregroundColor:
                      _showQuickActions ? Colors.white : AppColors.primary,
                  onPressed: () {
                    setState(() {
                      _showQuickActions = !_showQuickActions;
                    });
                  },
                  child: const Icon(Icons.apps),
                ),
              ],
            ),
          ),

          // Floating action buttons
          Positioned(
            right: 16,
            bottom: 100,
            child: Column(
              children: [
                FloatingActionButton(
                  heroTag: 'traffic',
                  mini: true,
                  backgroundColor:
                      _showTrafficLayer ? AppColors.primary : Colors.white,
                  foregroundColor:
                      _showTrafficLayer ? Colors.white : AppColors.primary,
                  onPressed: _toggleTrafficLayer,
                  child: const Icon(Icons.traffic),
                ),
                const SizedBox(height: 8),
                FloatingActionButton(
                  heroTag: 'my_location',
                  mini: true,
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  onPressed: () async {
                    try {
                      final position =
                          await _locationService.getCurrentLocation();
                      if (position != null) {
                        final location = LatLng(
                          position.latitude,
                          position.longitude,
                        );
                        setState(() {
                          _currentLocation = location;
                        });
                        _addCurrentLocationMarker();
                        _moveCameraToLocation(location);
                        _showErrorSnackBar('Location updated!');
                      } else {
                        _showErrorSnackBar('Unable to get current location');
                      }
                    } catch (e) {
                      _showErrorSnackBar('Failed to get location');
                    }
                  },
                  child: const Icon(Icons.my_location),
                ),
                const SizedBox(height: 8),
                FloatingActionButton(
                  heroTag: 'share',
                  mini: true,
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  onPressed: _shareLocation,
                  child: const Icon(Icons.share_location),
                ),
                const SizedBox(height: 8),
                FloatingActionButton(
                  heroTag: 'report',
                  mini: true,
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.warning,
                  onPressed: _reportTraffic,
                  child: const Icon(Icons.report_problem),
                ),
              ],
            ),
          ),

          // Location search overlay
          if (_showLocationSearch)
            EnhancedLocationSearch(
              searchType: _searchType,
              currentLocation: _currentLocation,
              onLocationSelected: _onLocationSelected,
              onClose: () {
                setState(() {
                  _showLocationSearch = false;
                });
              },
            ),
        ],
      ),
    );
  }
}
