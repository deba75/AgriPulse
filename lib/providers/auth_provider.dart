import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user.dart';
import '../services/firebase_auth_service.dart';
import '../utils/constants.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuthService _authService = FirebaseAuthService();
  
  AppUser? _user;
  bool _isLoading = false;
  String? _error;
  
  AppUser? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  bool get isEmailVerified => _authService.isEmailVerified;
  
  String get userRole => _user?.role ?? '';
  bool get isFarmer => userRole == AppConstants.roleFarmer;
  bool get isSeller => userRole == AppConstants.roleSeller;
  bool get isResearcher => userRole == AppConstants.roleResearcher;
  bool get isAdmin => userRole == AppConstants.roleAdmin;

  AuthProvider() {
    _initializeAuth();
  }

  void _initializeAuth() {
    _authService.authStateChanges.listen((User? firebaseUser) async {
      print('DEBUG: Auth state changed - firebaseUser: ${firebaseUser?.email}');
      if (firebaseUser != null) {
        // Get user profile from Firestore
        try {
          print('DEBUG: Getting user profile for ${firebaseUser.uid}');
          final userProfile = await _authService.getUserProfile(firebaseUser.uid);
          if (userProfile != null) {
            print('DEBUG: User profile found: $userProfile');
            _user = _createAppUserFromFirebase(firebaseUser, userProfile);
            print('DEBUG: Created AppUser with role: ${_user?.role}');
          } else {
            print('DEBUG: User profile not found, retrying...');
            // If no profile exists, user might be newly created, wait a bit and try again
            await Future.delayed(const Duration(seconds: 1));
            final retryProfile = await _authService.getUserProfile(firebaseUser.uid);
            if (retryProfile != null) {
              print('DEBUG: User profile found on retry: $retryProfile');
              _user = _createAppUserFromFirebase(firebaseUser, retryProfile);
            } else {
              print('DEBUG: User profile still not found after retry');
              _error = 'User profile not found. Please try logging in again.';
              await _authService.signOut();
            }
          }
        } catch (e) {
          print('DEBUG: Error loading user profile: $e');
          _error = 'Failed to load user profile: $e';
        }
      } else {
        print('DEBUG: No firebase user, setting _user to null');
        _user = null;
      }
      print('DEBUG: Notifying listeners - _user: ${_user?.name}, role: ${_user?.role}');
      notifyListeners();
    });
  }

  AppUser _createAppUserFromFirebase(User firebaseUser, Map<String, dynamic> profile) {
    final userType = profile['userType'] ?? 'farmer';
    print('DEBUG: Creating AppUser with role: $userType, profile: $profile');
    
    return AppUser(
      id: firebaseUser.uid,
      email: firebaseUser.email ?? '',
      name: profile['fullName'] ?? '',
      role: userType,
      division: profile['city'] ?? '',
      phone: profile['phoneNumber'] ?? '',
      address: profile['address'] ?? '',
      isEmailVerified: firebaseUser.emailVerified,
      createdAt: profile['createdAt']?.toDate(),
      updatedAt: profile['updatedAt']?.toDate(),
    );
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
    required String role,
    required String division,
    String? phone,
    String? address,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final result = await _authService.signUpWithEmailAndPassword(
        email: email,
        password: password,
        fullName: name,
        phoneNumber: phone ?? '',
        userType: role,
        division: division,
        address: address,
      );

      if (result != null) {
        // User will be automatically updated through auth state listener
        return true;
      } else {
        _error = 'Sign up failed';
        return false;
      }
    } catch (e) {
      String errorMessage = e.toString();
      if (errorMessage.startsWith('Exception: ')) {
        errorMessage = errorMessage.substring(11);
      }
      _error = errorMessage;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final result = await _authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      print('DEBUG: Sign in result: $result');
      if (result != null) {
        print('DEBUG: Sign in successful, waiting for auth state listener to update user');
        // User will be automatically updated through auth state listener
        return true;
      } else {
        print('DEBUG: Sign in failed - no result');
        _error = 'Sign in failed';
        return false;
      }
    } catch (e) {
      String errorMessage = e.toString();
      if (errorMessage.startsWith('Exception: ')) {
        errorMessage = errorMessage.substring(11);
      }
      _error = errorMessage;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    try {
      _isLoading = true;
      notifyListeners();

      await _authService.signOut();
      _user = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _authService.sendPasswordResetEmail(email: email);
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshUser() async {
    try {
      await _authService.reloadUser();
      // User will be updated through auth state listener
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    String? name,
    String? phone,
    String? address,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      if (_authService.currentUser != null) {
        Map<String, dynamic> updateData = {};
        if (name != null) updateData['fullName'] = name;
        if (phone != null) updateData['phoneNumber'] = phone;
        if (address != null) updateData['address'] = address;
        updateData['updatedAt'] = DateTime.now();

        await _authService.updateUserProfile(
          userId: _authService.currentUser!.uid,
          data: updateData,
        );
        
        // Refresh user data
        await refreshUser();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Admin functions - To be implemented with proper admin SDK
  Future<List<AppUser>> getAllUsers() async {
    if (!isAdmin) return [];
    
    try {
      // This would require Firebase Admin SDK or Cloud Functions
      // For now, return empty list
      return [];
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  Future<bool> deleteUser(String userId) async {
    if (!isAdmin) return false;
    
    try {
      // This would require Firebase Admin SDK or Cloud Functions
      // For now, only allow deleting current user's account
      if (userId == _authService.currentUser?.uid) {
        await _authService.deleteAccount();
        return true;
      }
      return false;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Send email verification
  Future<bool> sendEmailVerification() async {
    try {
      await _authService.sendEmailVerification();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Change password
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _authService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}