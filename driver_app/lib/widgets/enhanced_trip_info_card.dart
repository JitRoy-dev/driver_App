import 'package:flutter/material.dart';
import '../utils/theme.dart';
import '../models/directions.dart';

class EnhancedTripInfoCard extends StatelessWidget {
  final String distance;
  final String estimatedTime;
  final String? fuelCost;
  final String? trafficInfo;
  final List<Directions> alternativeRoutes;
  final int selectedRouteIndex;
  final Function(int) onRouteSelected;
  final VoidCallback onStartNavigation;

  const EnhancedTripInfoCard({
    super.key,
    required this.distance,
    required this.estimatedTime,
    this.fuelCost,
    this.trafficInfo,
    required this.alternativeRoutes,
    required this.selectedRouteIndex,
    required this.onRouteSelected,
    required this.onStartNavigation,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Main trip info
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Primary info row
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoItem(
                        icon: Icons.straighten,
                        label: 'Distance',
                        value: distance,
                        color: AppColors.primary,
                      ),
                    ),
                    Container(width: 1, height: 40, color: AppColors.grey300),
                    Expanded(
                      child: _buildInfoItem(
                        icon: Icons.access_time,
                        label: 'Time',
                        value: estimatedTime,
                        color: AppColors.secondary,
                      ),
                    ),
                    Container(width: 1, height: 40, color: AppColors.grey300),
                    Expanded(
                      child: _buildInfoItem(
                        icon: Icons.schedule,
                        label: 'ETA',
                        value: _calculateETA(),
                        color: AppColors.accent1,
                      ),
                    ),
                  ],
                ),

                if (fuelCost != null || trafficInfo != null) ...[
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  
                  // Secondary info row
                  Row(
                    children: [
                      if (fuelCost != null)
                        Expanded(
                          child: _buildInfoItem(
                            icon: Icons.local_gas_station,
                            label: 'Fuel Cost',
                            value: fuelCost!,
                            color: AppColors.accent4,
                          ),
                        ),
                      if (fuelCost != null && trafficInfo != null)
                        Container(width: 1, height: 40, color: AppColors.grey300),
                      if (trafficInfo != null)
                        Expanded(
                          flex: 2,
                          child: _buildTrafficInfo(),
                        ),
                    ],
                  ),
                ],

                // Route alternatives
                if (alternativeRoutes.length > 1) ...[
                  const SizedBox(height: 16),
                  _buildRouteAlternatives(),
                ],

                const SizedBox(height: 16),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _showRouteDetails(context),
                        icon: const Icon(Icons.info_outline),
                        label: const Text('Details'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: onStartNavigation,
                        icon: const Icon(Icons.navigation),
                        label: const Text('Start Navigation'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: AppColors.grey600,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            color: color,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildTrafficInfo() {
    if (trafficInfo == null) return const SizedBox.shrink();

    Color trafficColor = AppColors.success;
    IconData trafficIcon = Icons.check_circle;

    if (trafficInfo!.contains('Heavy')) {
      trafficColor = AppColors.error;
      trafficIcon = Icons.traffic;
    } else if (trafficInfo!.contains('Light')) {
      trafficColor = AppColors.warning;
      trafficIcon = Icons.warning;
    }

    return Column(
      children: [
        Icon(trafficIcon, color: trafficColor, size: 20),
        const SizedBox(height: 4),
        const Text(
          'Traffic',
          style: TextStyle(
            fontSize: 10,
            color: AppColors.grey600,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          trafficInfo!,
          style: TextStyle(
            fontSize: 12,
            color: trafficColor,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildRouteAlternatives() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Route Options',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 60,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: alternativeRoutes.length,
            itemBuilder: (context, index) {
              final route = alternativeRoutes[index];
              final isSelected = index == selectedRouteIndex;
              
              return GestureDetector(
                onTap: () => onRouteSelected(index),
                child: Container(
                  width: 120,
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : Colors.grey[300]!,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Route ${index + 1}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? AppColors.primary : AppColors.grey600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        route.durationInTraffic,
                        style: TextStyle(
                          fontSize: 10,
                          color: isSelected ? AppColors.primary : AppColors.grey600,
                        ),
                      ),
                      Text(
                        route.distance,
                        style: TextStyle(
                          fontSize: 10,
                          color: isSelected ? AppColors.primary : AppColors.grey600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  String _calculateETA() {
    try {
      final now = DateTime.now();
      final durationMinutes = _parseDuration(estimatedTime);
      final eta = now.add(Duration(minutes: durationMinutes));

      return '${eta.hour.toString().padLeft(2, '0')}:'
          '${eta.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return '--:--';
    }
  }

  int _parseDuration(String duration) {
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

  void _showRouteDetails(BuildContext context) {
    if (alternativeRoutes.isEmpty) return;
    
    final selectedRoute = alternativeRoutes[selectedRouteIndex];
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.3,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              const Text(
                'Route Details',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: [
                    _buildDetailCard(
                      'Distance & Time',
                      [
                        _buildDetailRow('Total Distance', selectedRoute.distance),
                        _buildDetailRow('Estimated Time', selectedRoute.duration),
                        _buildDetailRow('Time in Traffic', selectedRoute.durationInTraffic),
                        _buildDetailRow('Route Summary', selectedRoute.summary),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    _buildDetailCard(
                      'Cost Estimation',
                      [
                        _buildDetailRow('Fuel Cost', '₹${selectedRoute.calculateFuelCost().toStringAsFixed(0)}'),
                        _buildDetailRow('Distance (km)', selectedRoute.getDistanceInKm().toStringAsFixed(1)),
                        _buildDetailRow('Estimated Arrival', selectedRoute.getEstimatedArrival()),
                      ],
                    ),

                    const SizedBox(height: 16),
                    
                    _buildDetailCard(
                      'Route Information',
                      [
                        _buildDetailRow('Traffic Condition', trafficInfo ?? 'Unknown'),
                        _buildDetailRow('Route Type', 'Driving'),
                        _buildDetailRow('Waypoints', '${selectedRoute.polylinePoints.length} points'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailCard(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.grey600,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}