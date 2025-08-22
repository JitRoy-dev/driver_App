import 'dart:convert';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import '../models/directions.dart';

class DirectionsService {
  static const String _apiKey = 'AIzaSyBW2a17E2s5j8lLnhx-MTLxx1wh_BT3Pwo';
  static const String _baseUrl =
      'https://maps.googleapis.com/maps/api/directions/json';

  /// Get directions between two points
  Future<Directions?> getDirections(LatLng origin, LatLng destination) async {
    try {
      final String url =
          '$_baseUrl?'
          'origin=${origin.latitude},${origin.longitude}&'
          'destination=${destination.latitude},${destination.longitude}&'
          'key=$_apiKey&'
          'mode=driving&'
          'traffic_model=best_guess&'
          'departure_time=now';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'OK' && data['routes'].isNotEmpty) {
          return Directions.fromMap(data['routes'][0]);
        } else {
          throw Exception('No routes found: ${data['status']}');
        }
      } else {
        throw Exception('Failed to fetch directions: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting directions: $e');
    }
  }

  /// Get multiple route options
  Future<List<Directions>> getAlternativeRoutes(
    LatLng origin,
    LatLng destination,
  ) async {
    try {
      final String url =
          '$_baseUrl?'
          'origin=${origin.latitude},${origin.longitude}&'
          'destination=${destination.latitude},${destination.longitude}&'
          'key=$_apiKey&'
          'mode=driving&'
          'alternatives=true&'
          'traffic_model=best_guess&'
          'departure_time=now';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'OK' && data['routes'].isNotEmpty) {
          List<Directions> routes = [];
          for (var route in data['routes']) {
            routes.add(Directions.fromMap(route));
          }
          return routes;
        } else {
          throw Exception('No routes found: ${data['status']}');
        }
      } else {
        throw Exception('Failed to fetch directions: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting alternative routes: $e');
    }
  }

  /// Get estimated travel time with traffic
  Future<String?> getEstimatedTime(LatLng origin, LatLng destination) async {
    try {
      final directions = await getDirections(origin, destination);
      return directions?.duration;
    } catch (e) {
      return null;
    }
  }

  /// Get distance between two points
  Future<String?> getDistance(LatLng origin, LatLng destination) async {
    try {
      final directions = await getDirections(origin, destination);
      return directions?.distance;
    } catch (e) {
      return null;
    }
  }
}
