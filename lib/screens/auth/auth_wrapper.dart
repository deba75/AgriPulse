import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import 'splash_screen.dart';
import 'login_screen.dart';
import '../dashboard/farmer_dashboard.dart';
import '../dashboard/seller_dashboard.dart';
import '../dashboard/researcher_dashboard.dart';
import '../dashboard/admin_dashboard.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        print('DEBUG: AuthWrapper - isLoading: ${authProvider.isLoading}, isAuthenticated: ${authProvider.isAuthenticated}, userRole: ${authProvider.userRole}, user: ${authProvider.user?.name}');
        
        // Show loading screen while checking auth state
        if (authProvider.isLoading) {
          print('DEBUG: Showing SplashScreen due to loading');
          return const SplashScreen();
        }

        // User is not authenticated
        if (!authProvider.isAuthenticated) {
          print('DEBUG: Showing LoginScreen - user not authenticated');
          return const LoginScreen();
        }

        // User is authenticated but profile is not loaded yet
        if (authProvider.user == null || authProvider.userRole.isEmpty) {
          print('DEBUG: User authenticated but profile not loaded - user: ${authProvider.user}, role: ${authProvider.userRole}');
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading your profile...'),
                ],
              ),
            ),
          );
        }

        // Navigate to appropriate dashboard based on user role
        print('DEBUG: Navigating to dashboard for authenticated user with role: ${authProvider.userRole}');
        return _getDashboardForRole(authProvider.userRole);
      },
    );
  }

  Widget _getDashboardForRole(String role) {
    try {
      print('DEBUG: Getting dashboard for role: $role');
      
      switch (role.toLowerCase()) {
        case 'farmer':
          print('DEBUG: Navigating to FarmerDashboard');
          return const FarmerDashboard();
        case 'seller':
          print('DEBUG: Navigating to SellerDashboard');
          return const SellerDashboard();
        case 'researcher':
          print('DEBUG: Navigating to ResearcherDashboard');
          return const ResearcherDashboard();
        case 'admin':
          print('DEBUG: Navigating to AdminDashboard');
          return const AdminDashboard();
        default:
          print('DEBUG: Unknown role $role, falling back to FarmerDashboard');
          // Fallback to farmer dashboard if role is unknown
          return const FarmerDashboard();
      }
    } catch (e) {
      // If dashboard fails to load, fallback to farmer dashboard
      return const FarmerDashboard();
    }
  }
}