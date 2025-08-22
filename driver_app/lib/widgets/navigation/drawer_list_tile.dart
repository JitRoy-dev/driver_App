import 'package:flutter/material.dart';
import '../../utils/theme.dart';

class DrawerListTile extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;
  final String? badge;
  final bool isSelected;
  final void Function()? onTap;

  const DrawerListTile({
    super.key,
    required this.text,
    required this.icon,
    required this.color,
    this.badge,
    this.isSelected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors:
                isSelected
                    ? [
                      color.withValues(alpha: 0.1),
                      color.withValues(alpha: 0.05),
                    ]
                    : [Colors.white, AppColors.grey50],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColors.grey300.withValues(alpha: 0.08),
              spreadRadius: 0,
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.6),
              spreadRadius: 0,
              blurRadius: 3,
              offset: const Offset(-1, -1),
            ),
          ],
          border: Border.all(
            color: isSelected ? color.withValues(alpha: 0.3) : Colors.white,
            width: isSelected ? 1.5 : 0.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              // Icon Container - Responsive size
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [color.withValues(alpha: 0.8), color],
                  ),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.2),
                      spreadRadius: 0,
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 16),
              ),

              const SizedBox(width: 12),

              // Text - Flexible to prevent overflow
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    color: isSelected ? color : Colors.black87,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              // Badge (if provided) - Responsive
              if (badge != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color.withValues(alpha: 0.8), color],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.2),
                        spreadRadius: 0,
                        blurRadius: 3,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Text(
                    badge!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],

              const SizedBox(width: 8),

              // Arrow Icon - Smaller, highlighted if selected
              Icon(
                Icons.arrow_forward_ios,
                color: isSelected ? color : AppColors.grey400,
                size: 12,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
