import 'package:flutter/material.dart';
import '../../utils/theme.dart';
import 'drawer_list_tile.dart';

class AppDrawer extends StatelessWidget {
  final int currentIndex;
  final Function(int) onNavigate;

  const AppDrawer({
    super.key,
    required this.currentIndex,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final headerHeight = screenHeight * 0.25; // 25% of screen height

    return Drawer(
      backgroundColor: AppColors.grey50,
      child: Column(
        children: [
          // Beautiful Header Section - Flexible height
          Container(
            constraints: BoxConstraints(
              minHeight: 140,
              maxHeight: headerHeight.clamp(160.0, 200.0),
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: AppColors.grey300.withValues(alpha: 0.2),
                  spreadRadius: 0,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo/Icon - Smaller and more compact
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.primary, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            spreadRadius: 0,
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.local_shipping,
                        size: screenHeight > 600 ? 36 : 32,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // App Name - Smaller font
                    Text(
                      "Driver Pro",
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: screenHeight > 600 ? 18 : 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 1),

                    // Tagline - Smaller font
                    Text(
                      "Delivery Management",
                      style: TextStyle(
                        color: AppColors.primaryVariant,
                        fontSize: screenHeight > 600 ? 11 : 9,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Menu Items - Scrollable
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              child: Column(
                children: [
                  DrawerListTile(
                    text: "Map",
                    icon: Icons.map,
                    color: AppColors.primary,
                    isSelected: currentIndex == 0,
                    onTap: () {
                      Navigator.pop(context);
                      onNavigate(0);
                    },
                  ),
                  const SizedBox(height: 6),
                  DrawerListTile(
                    text: "Trip Details",
                    icon: Icons.local_shipping,
                    color: AppColors.secondary,
                    isSelected: currentIndex == 1,
                    onTap: () {
                      Navigator.pop(context);
                      onNavigate(1);
                    },
                  ),
                  const SizedBox(height: 6),
                  DrawerListTile(
                    text: "Messages",
                    icon: Icons.message,
                    color: AppColors.accent1,
                    isSelected: currentIndex == 2,
                    onTap: () {
                      Navigator.pop(context);
                      onNavigate(2);
                    },
                  ),
                  const SizedBox(height: 6),
                  DrawerListTile(
                    text: "Profile",
                    icon: Icons.person,
                    color: AppColors.info,
                    isSelected: currentIndex == 3,
                    onTap: () {
                      Navigator.pop(context);
                      onNavigate(3);
                    },
                  ),
                  const SizedBox(height: 12),

                  // Divider
                  Divider(color: AppColors.grey300),
                  const SizedBox(height: 6),

                  // Settings
                  DrawerListTile(
                    text: "Settings",
                    icon: Icons.settings,
                    color: AppColors.grey600,
                    isSelected: false,
                    onTap: () {
                      Navigator.pop(context);
                      // Navigate to settings if needed
                    },
                  ),
                  const SizedBox(height: 12),

                  // Version info
                  Text(
                    "Version 1.0.0",
                    style: TextStyle(color: AppColors.grey500, fontSize: 9),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
