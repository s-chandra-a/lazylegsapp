import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/delivery_service.dart';
import '../services/auth_service.dart'; // Added import for AuthService

class DeliveriesScreen extends StatefulWidget {
  const DeliveriesScreen({super.key});

  @override
  State<DeliveriesScreen> createState() => _DeliveriesScreenState();
}

class _DeliveriesScreenState extends State<DeliveriesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<DeliveryRequest> _userDeliveries = [];
  List<DeliveryRequest> _acceptedDeliveries = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final deliveryService = context.read<DeliveryService>();
      await deliveryService.fetchOpenDeliveries();
      _userDeliveries = await deliveryService.fetchUserDeliveries();
      _acceptedDeliveries = await deliveryService.fetchAcceptedDeliveries();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading deliveries: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _acceptDelivery(String deliveryId) async {
    try {
      final deliveryService = context.read<DeliveryService>();
      await deliveryService.acceptDelivery(deliveryId);
      await _loadData();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Delivery accepted successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error accepting delivery: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _completeDelivery(String deliveryId) async {
    try {
      final deliveryService = context.read<DeliveryService>();
      await deliveryService.completeDelivery(deliveryId);
      await _loadData();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Delivery completed successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error completing delivery: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Deliveries'),
          backgroundColor: Colors.blue.shade600,
          foregroundColor: Colors.white,
          elevation: 0,
          bottom: TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white.withValues(alpha: 0.7),
            tabs: const [
              Tab(text: 'Available'),
              Tab(text: 'My Requests'),
              Tab(text: 'Accepted'),
            ],
          ),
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
          child: TabBarView(
            children: [
              _buildAvailableDeliveries(),
              _buildMyRequests(),
              _buildAcceptedDeliveries(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvailableDeliveries() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Consumer<DeliveryService>(
      builder: (context, deliveryService, child) {
        final availableDeliveries = deliveryService.deliveries
            .where((d) => d.status != 'completed')
            .toList();

        if (availableDeliveries.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.local_shipping_outlined,
                  size: 64,
                  color: isDark ? Colors.white.withValues(alpha: 0.4) : Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  'No available deliveries',
                  style: TextStyle(
                    fontSize: 18,
                    color: isDark ? Colors.white.withValues(alpha: 0.6) : Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Check back later for new delivery requests',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white.withValues(alpha: 0.5) : Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: availableDeliveries.length,
          itemBuilder: (context, index) {
            return _buildDeliveryCard(
              availableDeliveries[index],
              showAcceptButton: true,
            );
          },
        );
      },
    );
  }

  Widget _buildMyRequests() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Consumer<DeliveryService>(
      builder: (context, deliveryService, child) {
        // Get the current user's phone number from AuthService
        final currentUserPhone = context.read<AuthService>().debugPhoneNumber ?? '1234567890';
        
        final myDeliveries = deliveryService.deliveries
            .where((d) => d.userPhone == currentUserPhone)
            .toList();

        if (myDeliveries.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add_circle_outline,
                  size: 64,
                  color: isDark ? Colors.white.withValues(alpha: 0.4) : Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  'No delivery requests yet',
                  style: TextStyle(
                    fontSize: 18,
                    color: isDark ? Colors.white.withValues(alpha: 0.6) : Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Post a delivery request to get started',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white.withValues(alpha: 0.5) : Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: myDeliveries.length,
          itemBuilder: (context, index) {
            return _buildDeliveryCard(myDeliveries[index]);
          },
        );
      },
    );
  }

  Widget _buildAcceptedDeliveries() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Consumer<DeliveryService>(
      builder: (context, deliveryService, child) {
        final acceptedDeliveries = deliveryService.deliveries
            .where((d) => d.status == 'accepted')
            .toList();

        if (acceptedDeliveries.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 64,
                  color: isDark ? Colors.white.withValues(alpha: 0.4) : Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  'No accepted deliveries',
                  style: TextStyle(
                    fontSize: 18,
                    color: isDark ? Colors.white.withValues(alpha: 0.6) : Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Accept a delivery request to see it here',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white.withValues(alpha: 0.5) : Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: acceptedDeliveries.length,
          itemBuilder: (context, index) {
            return _buildDeliveryCard(
              acceptedDeliveries[index],
              showCompleteButton: true,
            );
          },
        );
      },
    );
  }

  Widget _buildDeliveryCard(DeliveryRequest delivery, {
    bool showAcceptButton = false,
    bool showCompleteButton = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canAccept = delivery.status == 'open';
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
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
                Icon(
                  Icons.location_on,
                  color: Colors.blue.shade600,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    delivery.pickupLocation,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  color: Colors.red.shade600,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    delivery.dropLocation,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.inventory,
                  size: 16,
                  color: isDark ? Colors.white.withValues(alpha: 0.6) : Colors.grey.shade600,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    delivery.itemDescription,
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.white.withValues(alpha: 0.8) : Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.attach_money,
                  color: Colors.amber.shade700,
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  '₹${delivery.price.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.amber.shade800,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.phone,
                  size: 16,
                  color: isDark ? Colors.white.withValues(alpha: 0.6) : Colors.grey.shade600,
                ),
                const SizedBox(width: 4),
                Text(
                  delivery.userPhone,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.white.withValues(alpha: 0.6) : Colors.grey.shade600,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(delivery.status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    delivery.status.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.access_time,
                  size: 16,
                  color: isDark ? Colors.white.withValues(alpha: 0.6) : Colors.grey.shade600,
                ),
                const SizedBox(width: 4),
                Text(
                  'Posted ${_formatDateTime(delivery.createdAt)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.white.withValues(alpha: 0.6) : Colors.grey.shade600,
                  ),
                ),
                const Spacer(),
                if (showAcceptButton && canAccept)
                  ElevatedButton(
                    onPressed: () => _acceptDelivery(delivery.id),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade600,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Accept'),
                  ),
                if (showAcceptButton && !canAccept)
                  ElevatedButton(
                    onPressed: null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark ? Colors.white.withValues(alpha: 0.3) : Colors.grey.shade400,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Accept'),
                  ),
                if (showCompleteButton && delivery.status == 'accepted')
                  ElevatedButton(
                    onPressed: () => _completeDelivery(delivery.id),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade600,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Complete'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'open':
        return Colors.orange;
      case 'accepted':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
} 