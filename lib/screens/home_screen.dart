import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import '../services/delivery_service.dart';
import 'deliveries_screen.dart';
import 'post_delivery_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  
  final List<Widget> _screens = [
    DeliveriesScreen(),
    PostDeliveryScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Load deliveries when app starts - use a post-frame callback to ensure context is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        try {
          context.read<DeliveryService>().fetchOpenDeliveries();
        } catch (e) {
          if (kDebugMode) {
            debugPrint('Error loading deliveries: $e');
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (kDebugMode) {
      debugPrint('🏠 HomeScreen build - currentIndex: $_currentIndex');
    }
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery App'),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (kDebugMode) {
            debugPrint('🏠 HomeScreen - Tab changed to: $index');
          }
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue.shade600,
        unselectedItemColor: Colors.grey.shade600,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'Deliveries',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            label: 'Post Request',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
} 