// Dummy Auth Service for testing without Firebase
import '../models/user.dart';
import '../utils/constants.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const _storage = FlutterSecureStorage();
  static const _currentUserKey = 'current_user_id';
  
  // Dummy users database
  static final Map<String, AppUser> _dummyUsers = {
    'admin@test.com': AppUser(
      id: 'admin_001',
      email: 'admin@test.com',
      name: 'Admin User',
      role: AppConstants.roleAdmin,
      division: 'Dhaka',
      phone: '+8801711111111',
      address: 'Dhaka, Bangladesh',
      isEmailVerified: true,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      updatedAt: DateTime.now(),
    ),
    'farmer@test.com': AppUser(
      id: 'farmer_001',
      email: 'farmer@test.com',
      name: 'Rahul Ahmed',
      role: AppConstants.roleFarmer,
      division: 'Sylhet',
      phone: '+8801722222222',
      address: 'Sylhet, Bangladesh',
      isEmailVerified: true,
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
      updatedAt: DateTime.now(),
    ),
    'seller@test.com': AppUser(
      id: 'seller_001',
      email: 'seller@test.com',
      name: 'Fatima Khan',
      role: AppConstants.roleSeller,
      division: 'Chittagong',
      phone: '+8801733333333',
      address: 'Chittagong, Bangladesh',
      isEmailVerified: true,
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
      updatedAt: DateTime.now(),
    ),
    'researcher@test.com': AppUser(
      id: 'researcher_001',
      email: 'researcher@test.com',
      name: 'Dr. Karim Hassan',
      role: AppConstants.roleResearcher,
      division: 'Rajshahi',
      phone: '+8801744444444',
      address: 'Rajshahi, Bangladesh',
      isEmailVerified: true,
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
      updatedAt: DateTime.now(),
    ),
  };
  
  // Dummy passwords
  static final Map<String, String> _dummyPasswords = {
    'admin@test.com': 'admin123',
    'farmer@test.com': 'farmer123',
    'seller@test.com': 'seller123',
    'researcher@test.com': 'researcher123',
  };

  // Current logged in user
  AppUser? _currentUser;

  // Get current user
  AppUser? get currentUser => _currentUser;

  // Auth state changes stream (simplified)
  Stream<AppUser?> get authStateChanges async* {
    // Load saved user on start
    await _loadCurrentUser();
    yield _currentUser;
  }

  // Load current user from storage
  Future<void> _loadCurrentUser() async {
    try {
      final userId = await _storage.read(key: _currentUserKey);
      if (userId != null) {
        _currentUser = _dummyUsers.values.firstWhere(
          (user) => user.id == userId,
          orElse: () => _dummyUsers.values.first,
        );
      }
    } catch (e) {
      _currentUser = null;
    }
  }

  // Sign up with email and password (dummy implementation)
  Future<AppUser?> signUp({
    required String email,
    required String password,
    required String name,
    required String role,
    required String division,
    String? phone,
    String? address,
  }) async {
    try {
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));

      // Check if user already exists
      if (_dummyUsers.containsKey(email)) {
        throw Exception('User already exists with this email');
      }

      // Create new user
      final newUser = AppUser(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        email: email,
        name: name,
        role: role,
        division: division,
        phone: phone,
        address: address,
        isEmailVerified: true, // Auto verify for demo
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Add to dummy database
      _dummyUsers[email] = newUser;
      _dummyPasswords[email] = password;

      // Set as current user
      _currentUser = newUser;
      await _storage.write(key: _currentUserKey, value: newUser.id);

      return newUser;
    } catch (e) {
      throw Exception('Sign up failed: $e');
    }
  }

  // Sign in with email and password
  Future<AppUser?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));

      // Check if user exists and password matches
      if (!_dummyUsers.containsKey(email)) {
        throw Exception('User not found');
      }

      if (_dummyPasswords[email] != password) {
        throw Exception('Invalid password');
      }

      // Set current user
      _currentUser = _dummyUsers[email];
      await _storage.write(key: _currentUserKey, value: _currentUser!.id);

      return _currentUser;
    } catch (e) {
      throw Exception('Sign in failed: $e');
    }
  }

  // Sign out
  Future<void> signOut() async {
    _currentUser = null;
    await _storage.delete(key: _currentUserKey);
  }

  // Send password reset email (dummy)
  Future<void> sendPasswordResetEmail(String email) async {
    await Future.delayed(const Duration(seconds: 1));
    
    if (!_dummyUsers.containsKey(email)) {
      throw Exception('User not found');
    }
    
    // In a real app, this would send an email
    // For demo, we just simulate success
  }

  // Check if email is verified (always true for demo)
  Future<bool> isEmailVerified() async {
    return _currentUser?.isEmailVerified ?? false;
  }

  // Reload user data (dummy)
  Future<void> reloadUser() async {
    await Future.delayed(const Duration(milliseconds: 500));
    // In demo, user data doesn't change
  }

  // Update user profile
  Future<void> updateUserProfile({
    String? name,
    String? phone,
    String? address,
  }) async {
    if (_currentUser == null) return;

    _currentUser = _currentUser!.copyWith(
      name: name ?? _currentUser!.name,
      phone: phone ?? _currentUser!.phone,
      address: address ?? _currentUser!.address,
      updatedAt: DateTime.now(),
    );

    // Update in dummy database
    _dummyUsers[_currentUser!.email] = _currentUser!;
  }

  // Get user by ID
  Future<AppUser?> getUserById(String userId) async {
    return _dummyUsers.values.where((user) => user.id == userId).firstOrNull;
  }

  // Get all users (admin only)
  Future<List<AppUser>> getAllUsers() async {
    return _dummyUsers.values.toList();
  }

  // Delete user (admin only)
  Future<void> deleteUser(String userId) async {
    final userToDelete = _dummyUsers.values.where((user) => user.id == userId).firstOrNull;
    if (userToDelete != null) {
      _dummyUsers.remove(userToDelete.email);
      _dummyPasswords.remove(userToDelete.email);
    }
  }

  // Get dummy credentials for testing
  static Map<String, String> getDummyCredentials() {
    return {
      'Admin': 'admin@test.com / admin123',
      'Farmer': 'farmer@test.com / farmer123',
      'Seller': 'seller@test.com / seller123',
      'Researcher': 'researcher@test.com / researcher123',
    };
  }
}