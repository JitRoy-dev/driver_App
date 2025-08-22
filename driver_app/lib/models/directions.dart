import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_polyline_algorithm/google_polyline_algorithm.dart';

class Directions {
  final String distance;
  final String duration;
  final String durationInTraffic;
  final List<LatLng> polylinePoints;
  final LatLng startLocation;
  final LatLng endLocation;
  final String summary;

  const Directions({
    required this.distance,
    required this.duration,
    required this.durationInTraffic,
    required this.polylinePoints,
    required this.startLocation,
    required this.endLocation,
    required this.summary,
  });

  factory Directions.fromMap(Map<String, dynamic> map) {
    // Get route info
    final leg = map['legs'][0];
    final polyline = map['overview_polyline']['points'];

    // Decode polyline points
    final points = decodePolyline(polyline);
    final polylinePoints =
        points
            .map((point) => LatLng(point[0].toDouble(), point[1].toDouble()))
            .toList();

    return Directions(
      distance: leg['distance']['text'],
      duration: leg['duration']['text'],
      durationInTraffic:
          leg['duration_in_traffic']?['text'] ?? leg['duration']['text'],
      polylinePoints: polylinePoints,
      startLocation: LatLng(
        leg['start_location']['lat'].toDouble(),
        leg['start_location']['lng'].toDouble(),
      ),
      endLocation: LatLng(
        leg['end_location']['lat'].toDouble(),
        leg['end_location']['lng'].toDouble(),
      ),
      summary: map['summary'] ?? 'Route',
    );
  }

  /// Get estimated arrival time
  String getEstimatedArrival() {
    final now = DateTime.now();
    final durationMinutes = parseDuration(duration);
    final arrivalTime = now.add(Duration(minutes: durationMinutes));

    return '${arrivalTime.hour.toString().padLeft(2, '0')}:'
        '${arrivalTime.minute.toString().padLeft(2, '0')}';
  }

  /// Parse duration string to minutes
  int parseDuration(String duration) {
    final parts = duration.split(' ');
    int totalMinutes = 0;

    for (int i = 0; i < parts.length; i += 2) {
      if (i + 1 < parts.length) {
        final value = int.tryParse(parts[i]) ?? 0;
        final unit = parts[i + 1].toLowerCase();

        if (unit.contains('hour')) {
          totalMinutes += value * 60;
        } else if (unit.contains('min')) {
          totalMinutes += value;
        }
      }
    }

    return totalMinutes;
  }

  /// Get distance in kilometers
  double getDistanceInKm() {
    final distanceText = distance.toLowerCase();
    if (distanceText.contains('km')) {
      final value = double.tryParse(
        distanceText.replaceAll(RegExp(r'[^0-9.]'), ''),
      );
      return value ?? 0.0;
    } else if (distanceText.contains('m')) {
      final value = double.tryParse(
        distanceText.replaceAll(RegExp(r'[^0-9.]'), ''),
      );
      return (value ?? 0.0) / 1000;
    }
    return 0.0;
  }

  /// Calculate estimated fuel cost (assuming average fuel consumption)
  double calculateFuelCost({
    double fuelPricePerLiter = 100.0,
    double kmPerLiter = 15.0,
  }) {
    final distanceKm = getDistanceInKm();
    final fuelNeeded = distanceKm / kmPerLiter;
    return fuelNeeded * fuelPricePerLiter;
  }
}
