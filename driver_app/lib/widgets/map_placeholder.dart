import 'package:flutter/material.dart';
import '../utils/theme.dart';

class MapPlaceholder extends StatelessWidget {
  const MapPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Stack(
        children: [
          // Background pattern
          Positioned.fill(child: CustomPaint(painter: MapPatternPainter())),

          // Route line
          Positioned.fill(child: CustomPaint(painter: RouteLinePainter())),

          // Location markers
          Positioned(
            left: 30,
            top: 40,
            child: _buildLocationMarker(
              Icons.location_on,
              Colors.green,
              'Pickup',
            ),
          ),

          Positioned(
            right: 30,
            bottom: 40,
            child: _buildLocationMarker(Icons.flag, Colors.red, 'Dropoff'),
          ),

          // Map label
          Positioned(
            top: 16,
            left: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.map, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    'Route Map',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationMarker(IconData icon, Color color, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Text(
            label,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}

class MapPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.grey[300]!
          ..strokeWidth = 1;

    // Draw grid pattern
    const spacing = 20.0;

    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class RouteLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = AppColors.primary
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke;

    final path = Path();

    // Start from pickup location (left side)
    path.moveTo(50, 60);

    // Create a curved route to dropoff location (right side)
    path.quadraticBezierTo(
      size.width * 0.3,
      size.height * 0.3,
      size.width * 0.7,
      size.height * 0.7,
    );

    path.quadraticBezierTo(
      size.width * 0.8,
      size.height * 0.8,
      size.width - 50,
      size.height - 60,
    );

    canvas.drawPath(path, paint);

    // Draw dashed effect
    final dashedPaint =
        Paint()
          ..color = Colors.white
          ..strokeWidth = 1
          ..style = PaintingStyle.stroke;

    // Add some dashed lines for visual effect
    for (double i = 0; i < 1; i += 0.1) {
      final point1 = _getPointOnPath(path, i);
      final point2 = _getPointOnPath(path, i + 0.05);
      if (i % 0.2 == 0) {
        canvas.drawLine(point1, point2, dashedPaint);
      }
    }
  }

  Offset _getPointOnPath(Path path, double t) {
    final pathMetrics = path.computeMetrics();
    final pathMetric = pathMetrics.first;
    final tangent = pathMetric.getTangentForOffset(pathMetric.length * t);
    return tangent?.position ?? Offset.zero;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
