enum TripStatus {
  pending,
  inProgress,
  pickedUp,
  delivered,
  completed,
  cancelled,
}

class Trip {
  final String id;
  final String pickupLocation;
  final String dropoffLocation;
  final String distance;
  final TripStatus status;
  final DateTime createdAt;
  final String? notes;

  Trip({
    required this.id,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.distance,
    required this.status,
    required this.createdAt,
    this.notes,
  });

  String get statusText {
    switch (status) {
      case TripStatus.pending:
        return 'Pending';
      case TripStatus.inProgress:
        return 'In Progress';
      case TripStatus.pickedUp:
        return 'Picked Up';
      case TripStatus.delivered:
        return 'Delivered';
      case TripStatus.completed:
        return 'Completed';
      case TripStatus.cancelled:
        return 'Cancelled';
    }
  }

  String get formattedDate {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }
}
