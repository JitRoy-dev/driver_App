class Message {
  final String id;
  final String content;
  final bool isFromDriver;
  final DateTime timestamp;
  final bool isRead;

  Message({
    required this.id,
    required this.content,
    required this.isFromDriver,
    required this.timestamp,
    this.isRead = false,
  });

  String get formattedTime {
    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
