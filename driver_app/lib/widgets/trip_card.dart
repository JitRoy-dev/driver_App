import 'package:flutter/material.dart';
import '../models/trip.dart';
import '../utils/theme.dart';

class TripCard extends StatelessWidget {
  final Trip trip;
  final bool showActions;
  final bool showNotes;

  const TripCard({
    super.key,
    required this.trip,
    this.showActions = false,
    this.showNotes = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Trip ID and Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Trip ${trip.id}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                _buildStatusChip(trip.status),
              ],
            ),

            const SizedBox(height: 16),

            // Pickup Location
            _buildLocationRow(
              context,
              'Pickup',
              trip.pickupLocation,
              Icons.location_on,
              Colors.green,
            ),

            const SizedBox(height: 12),

            // Route indicator
            Padding(
              padding: const EdgeInsets.only(left: 24),
              child: Container(
                width: 2,
                height: 20,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Dropoff Location
            _buildLocationRow(
              context,
              'Dropoff',
              trip.dropoffLocation,
              Icons.flag,
              Colors.red,
            ),

            const SizedBox(height: 16),

            // Trip Info
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    context,
                    'Distance',
                    trip.distance,
                    Icons.straighten,
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    context,
                    'Date',
                    trip.formattedDate,
                    Icons.calendar_today,
                  ),
                ),
              ],
            ),

            // Notes section
            if (showNotes && trip.notes != null) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber[200]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.note, size: 16, color: Colors.amber[700]),
                        const SizedBox(width: 4),
                        Text(
                          'Notes',
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.amber[700],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      trip.notes!,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLocationRow(
    BuildContext context,
    String label,
    String location,
    IconData icon,
    Color color,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(location, style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
            ),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusChip(TripStatus status) {
    Color backgroundColor;
    Color textColor;

    switch (status) {
      case TripStatus.pending:
        backgroundColor = AppColors.warning.withValues(alpha: 0.1);
        textColor = AppColors.warning;
        break;
      case TripStatus.inProgress:
        backgroundColor = AppColors.primary.withValues(alpha: 0.1);
        textColor = AppColors.primary;
        break;
      case TripStatus.pickedUp:
        backgroundColor = AppColors.accent4.withValues(alpha: 0.1);
        textColor = AppColors.accent4;
        break;
      case TripStatus.delivered:
      case TripStatus.completed:
        backgroundColor = AppColors.success.withValues(alpha: 0.1);
        textColor = AppColors.success;
        break;
      case TripStatus.cancelled:
        backgroundColor = AppColors.error.withValues(alpha: 0.1);
        textColor = AppColors.error;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        trip.statusText,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
