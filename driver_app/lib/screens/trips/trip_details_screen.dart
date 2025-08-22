import 'package:flutter/material.dart';
import '../../models/trip.dart';
import '../../widgets/trip_card.dart';
import '../../widgets/map_placeholder.dart';
import '../../utils/theme.dart';

class TripDetailsScreen extends StatefulWidget {
  const TripDetailsScreen({super.key});

  @override
  State<TripDetailsScreen> createState() => _TripDetailsScreenState();
}

class _TripDetailsScreenState extends State<TripDetailsScreen> {
  // Mock current trip data
  final Trip? currentTrip = Trip(
    id: 'T001',
    pickupLocation: '123 Main Street, Downtown\nCity Center Mall, Floor 2',
    dropoffLocation: '456 Oak Avenue, Uptown\nResidential Complex, Building A',
    distance: '15.2 km',
    status: TripStatus.inProgress,
    createdAt: DateTime.now(),
    notes:
        'Handle with care - fragile items. Contact recipient before delivery.',
  );

  // Mock trip history
  final List<Trip> tripHistory = [
    Trip(
      id: 'T002',
      pickupLocation: '789 Pine Street, Westside',
      dropoffLocation: '321 Elm Road, Eastside',
      distance: '8.5 km',
      status: TripStatus.completed,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Trip(
      id: 'T003',
      pickupLocation: '555 Maple Avenue, Northtown',
      dropoffLocation: '777 Cedar Lane, Southtown',
      distance: '12.3 km',
      status: TripStatus.completed,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    Trip(
      id: 'T004',
      pickupLocation: '999 Birch Street, Central',
      dropoffLocation: '111 Spruce Way, Suburbs',
      distance: '6.7 km',
      status: TripStatus.cancelled,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trip Details'), centerTitle: true),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (currentTrip != null) ...[
              // Map Placeholder
              const MapPlaceholder(),

              const SizedBox(height: 16),

              // Current Trip Details
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Current Trip',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),

              TripCard(trip: currentTrip!, showActions: true, showNotes: true),

              // Trip Actions
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          _showStatusUpdateDialog('Picked Up');
                        },
                        icon: const Icon(Icons.check_circle),
                        label: const Text('Mark as Picked Up'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.warning,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          _showStatusUpdateDialog('Delivered');
                        },
                        icon: const Icon(Icons.done_all),
                        label: const Text('Mark as Delivered'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.local_shipping_outlined,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No Active Trip',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Trip History Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Trip History',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),

            const SizedBox(height: 12),

            if (tripHistory.isNotEmpty) ...[
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: tripHistory.length,
                itemBuilder: (context, index) {
                  return TripCard(trip: tripHistory[index], showActions: false);
                },
              ),
            ] else ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(Icons.history, size: 48, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      'No Trip History',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showStatusUpdateDialog(String status) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Update Trip Status'),
          content: Text('Mark this trip as $status?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Trip marked as $status'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
  }
}
