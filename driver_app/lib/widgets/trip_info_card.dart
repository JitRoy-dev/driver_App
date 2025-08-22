import 'package:flutter/material.dart';
import '../utils/theme.dart';

class TripInfoCard extends StatelessWidget {
  final String distance;
  final String estimatedTime;
  final VoidCallback onStartNavigation;

  const TripInfoCard({
    super.key,
    required this.distance,
    required this.estimatedTime,
    required this.onStartNavigation,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Trip info row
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

            const SizedBox(height: 16),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _showRouteOptions(context);
                    },
                    icon: const Icon(Icons.alt_route),
                    label: const Text('Options'),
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
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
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

  void _showRouteOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Route Options',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                _buildRouteOption(
                  title: 'Fastest Route',
                  subtitle: 'Avoid traffic, $estimatedTime',
                  icon: Icons.speed,
                  isSelected: true,
                ),

                _buildRouteOption(
                  title: 'Shortest Route',
                  subtitle: 'Minimize distance, $distance',
                  icon: Icons.straighten,
                  isSelected: false,
                ),

                _buildRouteOption(
                  title: 'Eco-Friendly',
                  subtitle: 'Fuel efficient route',
                  icon: Icons.eco,
                  isSelected: false,
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                    ),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text('Apply'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildRouteOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.grey300,
          width: isSelected ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? AppColors.primary : AppColors.grey600,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected ? AppColors.primary : AppColors.onSurface,
          ),
        ),
        subtitle: Text(subtitle),
        trailing:
            isSelected
                ? const Icon(Icons.check_circle, color: AppColors.primary)
                : null,
      ),
    );
  }
}
