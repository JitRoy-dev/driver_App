import 'package:flutter/material.dart';
import 'screens/home/map_home_screen.dart';
import 'screens/trips/trip_details_screen.dart';
import 'screens/communication/messages_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'widgets/navigation/app_drawer.dart';
import 'utils/theme.dart';

void main() {
  runApp(const DriverApp());
}

class DriverApp extends StatelessWidget {
  const DriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Driver App',
      theme: AppTheme.lightTheme,
      home: const MainScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // List of screens corresponding to drawer navigation
  final List<Widget> _screens = const [
    MapHomeScreen(),
    TripDetailsScreen(),
    MessagesScreen(),
    ProfileScreen(),
  ];

  // List of app bar titles for each screen
  final List<String> _titles = const [
    'Map',
    'Trip Details',
    'Messages',
    'Profile',
  ];

  void _onNavigate(int index) {
    if (index != _currentIndex) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          _currentIndex == 0
              ? null
              : AppBar(
                title: Semantics(
                  header: true,
                  child: Text(_titles[_currentIndex]),
                ),
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                elevation: 2,
                leading: Builder(
                  builder:
                      (context) => IconButton(
                        icon: const Icon(Icons.menu),
                        onPressed: () => Scaffold.of(context).openDrawer(),
                        tooltip: 'Open navigation menu',
                      ),
                ),
              ),
      drawer: AppDrawer(currentIndex: _currentIndex, onNavigate: _onNavigate),
      body: IndexedStack(index: _currentIndex, children: _screens),
    );
  }
}
