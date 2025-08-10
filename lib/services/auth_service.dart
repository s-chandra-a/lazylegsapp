import 'package:flutter/foundation.dart';

class AuthService extends ChangeNotifier {
  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _phoneNumber;
  String? _email;

  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get currentUser => _isLoggedIn ? (_phoneNumber ?? _email) : null;
  
  // Debug getters
  String? get debugPhoneNumber => _phoneNumber;
  String? get debugEmail => _email;
  
  // Debug setters for testing
  set debugIsLoggedIn(bool value) {
    _isLoggedIn = value;
    notifyListeners();
  }
  
  set debugPhoneNumber(String? value) {
    _phoneNumber = value;
    notifyListeners();
  }

  AuthService() {
    // Mock initialization
    _isLoading = false;
  }

  Future<void> sendOTP(String phoneNumber) async {
    if (kIsWeb) {
      throw Exception('Phone authentication is not supported on web');
    }

    _isLoading = true;
    notifyListeners();

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));
    
    _phoneNumber = phoneNumber;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> verifyOTP(String otp) async {
    if (kIsWeb) {
      throw Exception('Phone authentication is not supported on web');
    }

    _isLoading = true;
    notifyListeners();

    // Simulate verification
    await Future.delayed(const Duration(seconds: 1));
    
    if (otp == '123456') { // Mock OTP
      _isLoggedIn = true;
      if (kDebugMode) {
        debugPrint('OTP verification successful - isLoggedIn: $_isLoggedIn, phoneNumber: $_phoneNumber');
      }
    } else {
      if (kDebugMode) {
        debugPrint('OTP verification failed - expected: 123456, received: $otp');
      }
      throw Exception('Invalid OTP');
    }
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loginWithEmail(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    // Simulate login
    await Future.delayed(const Duration(seconds: 1));
    
    if (email == 'demo@example.com' && password == 'password123') {
      _email = email;
      _isLoggedIn = true;
      if (kDebugMode) {
        debugPrint('Email login successful - isLoggedIn: $_isLoggedIn, email: $_email');
      }
    } else {
      if (kDebugMode) {
        debugPrint('Email login failed - email: $email, password: $password');
      }
      throw Exception('Invalid credentials');
    }
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));
    
    _isLoggedIn = false;
    _phoneNumber = null;
    _email = null;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> resendOTP(String phoneNumber) async {
    if (kIsWeb) {
      throw Exception('Phone authentication is not supported on web');
    }

    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));
    
    _isLoading = false;
    notifyListeners();
  }
} 