import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import '../utils/theme.dart';
import '../services/location_service.dart';

enum LocationSearchType { origin, destination }

class EnhancedLocationSearch extends StatefulWidget {
  final Function(LatLng, LocationSearchType) onLocationSelected;
  final VoidCallback onClose;
  final LocationSearchType searchType;
  final LatLng? currentLocation;

  const EnhancedLocationSearch({
    super.key,
    required this.onLocationSelected,
    required this.onClose,
    required this.searchType,
    this.currentLocation,
  });

  @override
  State<EnhancedLocationSearch> createState() => _EnhancedLocationSearchState();
}

class _EnhancedLocationSearchState extends State<EnhancedLocationSearch> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final LocationService _locationService = LocationService();
  Timer? _debounceTimer;
  List<PlaceResult> _searchResults = [];
  bool _isSearching = false;
  bool _isGettingCurrentLocation = false;

  static const String _apiKey = 'AIzaSyBW2a17E2s5j8lLnhx-MTLxx1wh_BT3Pwo';

  @override
  void initState() {
    super.initState();
    _focusNode.requestFocus();
    _loadPredefinedLocations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _loadPredefinedLocations() {
    setState(() {
      _searchResults = [
        PlaceResult(
          name: 'Guwahati Railway Station',
          address: 'Paltan Bazaar, Guwahati, Assam',
          location: const LatLng(26.1888, 91.7340),
          icon: Icons.train,
        ),
        PlaceResult(
          name: 'Lokpriya Gopinath Bordoloi Airport',
          address: 'Borjhar, Guwahati, Assam',
          location: const LatLng(26.1061, 91.5859),
          icon: Icons.flight,
        ),
        PlaceResult(
          name: 'Kamakhya Temple',
          address: 'Nilachal Hills, Guwahati, Assam',
          location: const LatLng(26.1665, 91.7037),
          icon: Icons.temple_hindu,
        ),
        PlaceResult(
          name: 'Fancy Bazaar',
          address: 'Fancy Bazaar, Guwahati, Assam',
          location: const LatLng(26.1833, 91.7333),
          icon: Icons.shopping_bag,
        ),
        PlaceResult(
          name: 'Dispur',
          address: 'Dispur, Guwahati, Assam',
          location: const LatLng(26.1433, 91.7898),
          icon: Icons.location_city,
        ),
        PlaceResult(
          name: 'IIT Guwahati',
          address: 'North Guwahati, Assam',
          location: const LatLng(26.1901, 91.6932),
          icon: Icons.school,
        ),
      ];
    });
  }

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();

    if (query.isEmpty) {
      _loadPredefinedLocations();
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _searchPlaces(query);
    });
  }

  Future<void> _searchPlaces(String query) async {
    if (query.isEmpty) return;

    setState(() {
      _isSearching = true;
    });

    try {
      final String url =
          'https://maps.googleapis.com/maps/api/place/textsearch/json?'
          'query=$query&'
          'location=26.1445,91.7362&'
          'radius=50000&'
          'key=$_apiKey';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'OK') {
          final List<PlaceResult> results = [];

          for (var place in data['results']) {
            results.add(
              PlaceResult(
                name: place['name'],
                address: place['formatted_address'],
                location: LatLng(
                  place['geometry']['location']['lat'].toDouble(),
                  place['geometry']['location']['lng'].toDouble(),
                ),
                icon: _getIconForPlaceType(place['types']),
              ),
            );
          }

          setState(() {
            _searchResults = results;
          });
        }
      }
    } catch (e) {
      _showErrorSnackBar('Failed to search places');
    } finally {
      setState(() {
        _isSearching = false;
      });
    }
  }

  IconData _getIconForPlaceType(List<dynamic>? types) {
    if (types == null) return Icons.location_on;
    
    for (String type in types) {
      switch (type) {
        case 'airport':
          return Icons.flight;
        case 'train_station':
        case 'transit_station':
          return Icons.train;
        case 'hospital':
          return Icons.local_hospital;
        case 'school':
        case 'university':
          return Icons.school;
        case 'restaurant':
        case 'food':
          return Icons.restaurant;
        case 'gas_station':
          return Icons.local_gas_station;
        case 'shopping_mall':
        case 'store':
          return Icons.shopping_bag;
        case 'bank':
          return Icons.account_balance;
        case 'hotel':
        case 'lodging':
          return Icons.hotel;
        default:
          continue;
      }
    }
    return Icons.location_on;
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isGettingCurrentLocation = true;
    });

    try {
      final position = await _locationService.getCurrentLocation();
      if (position != null) {
        final location = LatLng(position.latitude, position.longitude);
        widget.onLocationSelected(location, widget.searchType);
      } else {
        _showErrorSnackBar('Unable to get current location');
      }
    } catch (e) {
      _showErrorSnackBar('Failed to get current location');
    } finally {
      setState(() {
        _isGettingCurrentLocation = false;
      });
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOrigin = widget.searchType == LocationSearchType.origin;
    final title = isOrigin ? 'Select Origin' : 'Select Destination';
    final hint = isOrigin ? 'Search for pickup location...' : 'Search for destination...';

    return Container(
      color: Colors.black.withValues(alpha: 0.5),
      child: SafeArea(
        child: Column(
          children: [
            // Search header
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: widget.onClose,
                        icon: const Icon(Icons.arrow_back),
                      ),
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _searchController,
                    focusNode: _focusNode,
                    decoration: InputDecoration(
                      hintText: hint,
                      prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                      suffixIcon: _isSearching
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : _searchController.text.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    _loadPredefinedLocations();
                                  },
                                  icon: const Icon(Icons.clear),
                                )
                              : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.grey300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.primary),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    onChanged: _onSearchChanged,
                  ),
                ],
              ),
            ),

            // Current location option
            Container(
              color: Colors.white,
              child: ListTile(
                leading: _isGettingCurrentLocation
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(
                        Icons.my_location,
                        color: AppColors.primary,
                      ),
                title: Text(
                  isOrigin ? 'Use Current Location' : 'Set Current Location as Destination',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                subtitle: const Text('GPS location'),
                onTap: _isGettingCurrentLocation ? null : _getCurrentLocation,
              ),
            ),

            const Divider(height: 1),

            // Search results
            Expanded(
              child: Container(
                color: Colors.white,
                child: _searchResults.isEmpty
                    ? const Center(
                        child: Text(
                          'No locations found',
                          style: TextStyle(color: AppColors.grey600),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _searchResults.length,
                        itemBuilder: (context, index) {
                          final result = _searchResults[index];
                          return ListTile(
                            leading: Icon(
                              result.icon,
                              color: AppColors.primary,
                            ),
                            title: Text(
                              result.name,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              result.address,
                              style: const TextStyle(
                                color: AppColors.grey600,
                                fontSize: 12,
                              ),
                            ),
                            onTap: () {
                              widget.onLocationSelected(result.location, widget.searchType);
                            },
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PlaceResult {
  final String name;
  final String address;
  final LatLng location;
  final IconData icon;

  PlaceResult({
    required this.name,
    required this.address,
    required this.location,
    this.icon = Icons.location_on,
  });
}