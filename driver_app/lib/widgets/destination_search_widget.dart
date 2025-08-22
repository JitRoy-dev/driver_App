import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import '../utils/theme.dart';

class DestinationSearchWidget extends StatefulWidget {
  final Function(LatLng) onDestinationSelected;
  final VoidCallback onClose;

  const DestinationSearchWidget({
    super.key,
    required this.onDestinationSelected,
    required this.onClose,
  });

  @override
  State<DestinationSearchWidget> createState() =>
      _DestinationSearchWidgetState();
}

class _DestinationSearchWidgetState extends State<DestinationSearchWidget> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  Timer? _debounceTimer;
  List<PlaceResult> _searchResults = [];
  bool _isSearching = false;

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
        ),
        PlaceResult(
          name: 'Lokpriya Gopinath Bordoloi Airport',
          address: 'Borjhar, Guwahati, Assam',
          location: const LatLng(26.1061, 91.5859),
        ),
        PlaceResult(
          name: 'Kamakhya Temple',
          address: 'Nilachal Hills, Guwahati, Assam',
          location: const LatLng(26.1665, 91.7037),
        ),
        PlaceResult(
          name: 'Fancy Bazaar',
          address: 'Fancy Bazaar, Guwahati, Assam',
          location: const LatLng(26.1833, 91.7333),
        ),
        PlaceResult(
          name: 'Dispur',
          address: 'Dispur, Guwahati, Assam',
          location: const LatLng(26.1433, 91.7898),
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
              ),
            );
          }

          setState(() {
            _searchResults = results;
          });
        }
      }
    } catch (e) {
      // Handle error silently or show a message
    } finally {
      setState(() {
        _isSearching = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.5),
      child: SafeArea(
        child: Column(
          children: [
            // Search header
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  IconButton(
                    onPressed: widget.onClose,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      focusNode: _focusNode,
                      decoration: const InputDecoration(
                        hintText: 'Search for a destination...',
                        border: InputBorder.none,
                        hintStyle: TextStyle(color: AppColors.grey600),
                      ),
                      onChanged: _onSearchChanged,
                    ),
                  ),
                  if (_isSearching)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
            ),

            // Search results
            Expanded(
              child: Container(
                color: Colors.white,
                child: ListView.builder(
                  itemCount: _searchResults.length,
                  itemBuilder: (context, index) {
                    final result = _searchResults[index];
                    return ListTile(
                      leading: const Icon(
                        Icons.location_on,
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
                        widget.onDestinationSelected(result.location);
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

  PlaceResult({
    required this.name,
    required this.address,
    required this.location,
  });
}
