import 'package:flutter/material.dart';

class DeliveryRequest {
  final String id;
  final String userId;
  final String userPhone;
  final String pickupLocation;
  final String dropLocation;
  final String itemDescription;
  final double price;
  final String status;
  final String? acceptedBy;
  final String? acceptedByPhone;
  final DateTime createdAt;
  final DateTime? acceptedAt;

  DeliveryRequest({
    required this.id,
    required this.userId,
    required this.userPhone,
    required this.pickupLocation,
    required this.dropLocation,
    required this.itemDescription,
    required this.price,
    required this.status,
    this.acceptedBy,
    this.acceptedByPhone,
    required this.createdAt,
    this.acceptedAt,
  });
}

class DeliveryService extends ChangeNotifier {
  List<DeliveryRequest> _deliveries = [
    DeliveryRequest(
      id: '1',
      userId: 'user1',
      pickupLocation: 'Mumbai Central Station',
      dropLocation: 'Andheri West',
      itemDescription: 'Small package, 2kg weight',
      userPhone: '1234567890',
      status: 'open',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      price: 150.0,
    ),
    DeliveryRequest(
      id: '2',
      userId: 'user2',
      pickupLocation: 'Bandra Kurla Complex',
      dropLocation: 'Juhu Beach',
      itemDescription: 'Documents in sealed envelope',
      userPhone: '9876543210',
      status: 'accepted',
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      price: 200.0,
    ),
    DeliveryRequest(
      id: '3',
      userId: 'user1',
      pickupLocation: 'Colaba Causeway',
      dropLocation: 'Worli Sea Face',
      itemDescription: 'Grocery items, 5kg total',
      userPhone: '1234567890', // Same as current user
      status: 'open',
      createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
      price: 180.0,
    ),
    DeliveryRequest(
      id: '4',
      userId: 'user1',
      pickupLocation: 'Powai Lake',
      dropLocation: 'Vashi Station',
      itemDescription: 'Electronics package, fragile',
      userPhone: '1234567890', // Same as current user
      status: 'completed',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      price: 300.0,
    ),
    DeliveryRequest(
      id: '5',
      userId: 'user3',
      pickupLocation: 'Thane Station',
      dropLocation: 'Mulund West',
      itemDescription: 'Books and stationery',
      userPhone: '5555555555',
      status: 'open',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      price: 120.0,
    ),
  ];
  bool _isLoading = false;

  List<DeliveryRequest> get deliveries => _deliveries;
  bool get isLoading => _isLoading;

  DeliveryService() {
    // Add some mock data
    _deliveries = [
      DeliveryRequest(
        id: '1',
        userId: 'user1',
        userPhone: '+1234567890',
        pickupLocation: '123 Main St, City',
        dropLocation: '456 Oak Ave, Town',
        itemDescription: 'Small package, 2kg',
        price: 100.0,
        status: 'open',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      DeliveryRequest(
        id: '2',
        userId: 'user2',
        userPhone: '+0987654321',
        pickupLocation: '789 Pine Rd, Village',
        dropLocation: '321 Elm St, Borough',
        itemDescription: 'Documents, urgent delivery',
        price: 200.0,
        status: 'open',
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
    ];
  }

  // Get all open deliveries
  Future<void> fetchOpenDeliveries() async {
    _isLoading = true;
    notifyListeners();

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    _isLoading = false;
    notifyListeners();
  }

  // Get user's own deliveries
  Future<List<DeliveryRequest>> fetchUserDeliveries() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _deliveries.where((d) => d.userId == 'user1').toList();
  }

  // Get accepted deliveries by current user
  Future<List<DeliveryRequest>> fetchAcceptedDeliveries() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _deliveries.where((d) => d.status == 'accepted' && d.acceptedBy == 'user1').toList();
  }

  // Create new delivery request
  Future<void> createDeliveryRequest({
    required String pickupLocation,
    required String dropLocation,
    required String itemDescription,
    required double price,
  }) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    final newDelivery = DeliveryRequest(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: 'user1',
      userPhone: '+1234567890',
      pickupLocation: pickupLocation,
      dropLocation: dropLocation,
      itemDescription: itemDescription,
      price: price,
      status: 'open',
      createdAt: DateTime.now(),
    );

    _deliveries.insert(0, newDelivery);
    
    _isLoading = false;
    notifyListeners();
  }

  // Accept a delivery
  Future<void> acceptDelivery(String deliveryId) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    final index = _deliveries.indexWhere((d) => d.id == deliveryId);
    if (index != -1) {
      _deliveries[index] = DeliveryRequest(
        id: _deliveries[index].id,
        userId: _deliveries[index].userId,
        userPhone: _deliveries[index].userPhone,
        pickupLocation: _deliveries[index].pickupLocation,
        dropLocation: _deliveries[index].dropLocation,
        itemDescription: _deliveries[index].itemDescription,
        price: _deliveries[index].price,
        status: 'accepted',
        acceptedBy: 'user1',
        acceptedByPhone: '+1234567890',
        createdAt: _deliveries[index].createdAt,
        acceptedAt: DateTime.now(),
      );
    }

    _isLoading = false;
    notifyListeners();
  }

  // Complete a delivery
  Future<void> completeDelivery(String deliveryId) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    final index = _deliveries.indexWhere((d) => d.id == deliveryId);
    if (index != -1) {
      _deliveries[index] = DeliveryRequest(
        id: _deliveries[index].id,
        userId: _deliveries[index].userId,
        userPhone: _deliveries[index].userPhone,
        pickupLocation: _deliveries[index].pickupLocation,
        dropLocation: _deliveries[index].dropLocation,
        itemDescription: _deliveries[index].itemDescription,
        price: _deliveries[index].price,
        status: 'completed',
        acceptedBy: _deliveries[index].acceptedBy,
        acceptedByPhone: _deliveries[index].acceptedByPhone,
        createdAt: _deliveries[index].createdAt,
        acceptedAt: _deliveries[index].acceptedAt,
      );
    }

    _isLoading = false;
    notifyListeners();
  }

  // Cancel a delivery
  Future<void> cancelDelivery(String deliveryId) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    final index = _deliveries.indexWhere((d) => d.id == deliveryId);
    if (index != -1) {
      _deliveries[index] = DeliveryRequest(
        id: _deliveries[index].id,
        userId: _deliveries[index].userId,
        userPhone: _deliveries[index].userPhone,
        pickupLocation: _deliveries[index].pickupLocation,
        dropLocation: _deliveries[index].dropLocation,
        itemDescription: _deliveries[index].itemDescription,
        price: _deliveries[index].price,
        status: 'cancelled',
        acceptedBy: _deliveries[index].acceptedBy,
        acceptedByPhone: _deliveries[index].acceptedByPhone,
        createdAt: _deliveries[index].createdAt,
        acceptedAt: _deliveries[index].acceptedAt,
      );
    }

    _isLoading = false;
    notifyListeners();
  }
} 