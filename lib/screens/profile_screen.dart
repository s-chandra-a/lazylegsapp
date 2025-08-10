import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/delivery_service.dart';
import '../../main.dart'; // Import ThemeProvider from main.dart

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<DeliveryRequest> _userDeliveries = [];
  List<DeliveryRequest> _acceptedDeliveries = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final deliveryService = context.read<DeliveryService>();
      _userDeliveries = await deliveryService.fetchUserDeliveries();
      _acceptedDeliveries = await deliveryService.fetchAcceptedDeliveries();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error loading user data: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _signOut() async {
    try {
      await context.read<AuthService>().signOut();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Signed out successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error signing out: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Consumer<AuthService>(
      builder: (context, authService, child) {
        final user = authService.currentUser;
        
        return Scaffold(
          appBar: AppBar(
            title: const Text('Profile'),
            backgroundColor: Colors.blue.shade600,
            foregroundColor: Colors.white,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: _signOut,
              ),
            ],
          ),
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark 
                  ? [const Color(0xFF2C2C2C), const Color(0xFF1A1A1A)]
                  : [Colors.blue.shade50, Colors.white],
              ),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // User Info Card
                  Card(
                    elevation: 4,
                    color: isDark ? const Color(0xFF3A3A3A) : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.blue.shade100,
                            child: Icon(
                              Icons.person,
                              size: 50,
                              color: Colors.blue.shade600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Delivery User',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            user ?? 'No contact information',
                            style: TextStyle(
                              fontSize: 16,
                              color: isDark ? Colors.white.withValues(alpha: 0.7) : Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildStatItem(
                                'Posted',
                                _userDeliveries.length.toString(),
                                Icons.local_shipping_outlined,
                              ),
                              _buildStatItem(
                                'Accepted',
                                _acceptedDeliveries.length.toString(),
                                Icons.check_circle_outline,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Quick Actions
                  Card(
                    elevation: 2,
                    color: isDark ? const Color(0xFF3A3A3A) : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(Icons.history, color: Colors.blue.shade600),
                          title: Text(
                            'Delivery History',
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          subtitle: Text(
                            'View all your past deliveries',
                            style: TextStyle(
                              color: isDark ? Colors.white.withValues(alpha: 0.7) : Colors.grey.shade600,
                            ),
                          ),
                          trailing: Icon(
                            Icons.arrow_forward_ios, 
                            size: 16,
                            color: isDark ? Colors.white.withValues(alpha: 0.5) : Colors.grey.shade400,
                          ),
                          onTap: () {
                            // Navigate to delivery history
                          },
                        ),
                        Divider(height: 1, color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.shade300),
                        ListTile(
                          leading: Icon(Icons.settings, color: isDark ? Colors.white.withValues(alpha: 0.7) : Colors.grey.shade600),
                          title: Text(
                            'Settings',
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          subtitle: Text(
                            'App preferences and notifications',
                            style: TextStyle(
                              color: isDark ? Colors.white.withValues(alpha: 0.7) : Colors.grey.shade600,
                            ),
                          ),
                          trailing: Icon(
                            Icons.arrow_forward_ios, 
                            size: 16,
                            color: isDark ? Colors.white.withValues(alpha: 0.5) : Colors.grey.shade400,
                          ),
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                              ),
                              backgroundColor: isDark ? const Color(0xFF3A3A3A) : Colors.white,
                              builder: (context) {
                                return Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Consumer<ThemeProvider>(
                                    builder: (context, themeProvider, _) {
                                      return Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Dark Theme', 
                                            style: TextStyle(
                                              fontSize: 16,
                                              color: isDark ? Colors.white : Colors.black,
                                            ),
                                          ),
                                          Switch(
                                            value: themeProvider.themeMode == ThemeMode.dark,
                                            onChanged: (val) {
                                              themeProvider.toggleTheme();
                                            },
                                            activeColor: Colors.red,
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                );
                              },
                            );
                          },
                        ),
                        Divider(height: 1, color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.shade300),
                        ListTile(
                          leading: Icon(Icons.help_outline, color: isDark ? Colors.white.withValues(alpha: 0.7) : Colors.grey.shade600),
                          title: Text(
                            'Help & Support',
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          subtitle: Text(
                            'Get help and contact support',
                            style: TextStyle(
                              color: isDark ? Colors.white.withValues(alpha: 0.7) : Colors.grey.shade600,
                            ),
                          ),
                          trailing: Icon(
                            Icons.arrow_forward_ios, 
                            size: 16,
                            color: isDark ? Colors.white.withValues(alpha: 0.5) : Colors.grey.shade400,
                          ),
                          onTap: () {
                            // Navigate to help
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Recent Activity
                  Card(
                    elevation: 2,
                    color: isDark ? const Color(0xFF3A3A3A) : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.timeline, color: Colors.blue.shade600),
                              const SizedBox(width: 8),
                              Text(
                                'Recent Activity',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (_isLoading)
                            const Center(child: CircularProgressIndicator())
                          else if (_userDeliveries.isEmpty && _acceptedDeliveries.isEmpty)
                            Center(
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.inbox_outlined,
                                    size: 48,
                                    color: isDark ? Colors.white.withValues(alpha: 0.4) : Colors.grey.shade400,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'No recent activity',
                                    style: TextStyle(
                                      color: isDark ? Colors.white.withValues(alpha: 0.6) : Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            Column(
                              children: [
                                if (_userDeliveries.isNotEmpty) ...[
                                  _buildActivityItem(
                                    'Posted delivery request',
                                    _userDeliveries.first.pickupLocation,
                                    Icons.add_circle_outline,
                                    Colors.green,
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                if (_acceptedDeliveries.isNotEmpty) ...[
                                  _buildActivityItem(
                                    'Accepted delivery',
                                    _acceptedDeliveries.first.pickupLocation,
                                    Icons.check_circle_outline,
                                    Colors.blue,
                                  ),
                                ],
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // App Info
                  Card(
                    elevation: 2,
                    color: isDark ? const Color(0xFF3A3A3A) : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.info_outline, color: Colors.blue.shade600),
                              const SizedBox(width: 8),
                              Text(
                                'App Information',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildInfoRow('Version', '1.0.0'),
                          _buildInfoRow('Build', '1'),
                          _buildInfoRow('Platform', 'Flutter'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        Icon(icon, size: 32, color: Colors.blue.shade600),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.blue.shade600,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: isDark ? Colors.white.withValues(alpha: 0.7) : Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildActivityItem(String title, String subtitle, IconData icon, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white.withValues(alpha: 0.7) : Colors.grey.shade600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isDark ? Colors.white.withValues(alpha: 0.7) : Colors.grey.shade600,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
} 