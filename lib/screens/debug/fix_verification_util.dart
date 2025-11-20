import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FixVerificationScreen extends StatefulWidget {
  const FixVerificationScreen({super.key});

  @override
  State<FixVerificationScreen> createState() => _FixVerificationScreenState();
}

class _FixVerificationScreenState extends State<FixVerificationScreen> {
  bool _isLoading = false;
  String _status = '';
  int _usersUpdated = 0;

  Future<void> _fixAllUsers() async {
    setState(() {
      _isLoading = true;
      _status = 'Starting verification fix...';
      _usersUpdated = 0;
    });

    try {
      final FirebaseFirestore firestore = FirebaseFirestore.instance;
      
      // Get all users with isVerified = false
      final QuerySnapshot unverifiedUsers = await firestore
          .collection('users')
          .where('isVerified', isEqualTo: false)
          .get();

      if (unverifiedUsers.docs.isEmpty) {
        setState(() {
          _status = 'No users found with isVerified = false. All users are already verified!';
          _isLoading = false;
        });
        return;
      }

      setState(() {
        _status = 'Found ${unverifiedUsers.docs.length} users to update...';
      });

      // Update each user to set isVerified = true
      for (QueryDocumentSnapshot doc in unverifiedUsers.docs) {
        await doc.reference.update({
          'isVerified': true,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        
        setState(() {
          _usersUpdated++;
          _status = 'Updated $_usersUpdated of ${unverifiedUsers.docs.length} users...';
        });
      }

      setState(() {
        _status = 'Successfully updated $_usersUpdated users! All users can now sign in.';
        _isLoading = false;
      });

    } catch (e) {
      setState(() {
        _status = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _checkVerificationStatus() async {
    setState(() {
      _isLoading = true;
      _status = 'Checking user verification status...';
    });

    try {
      final FirebaseFirestore firestore = FirebaseFirestore.instance;
      
      // Get all users
      final QuerySnapshot allUsers = await firestore.collection('users').get();
      
      // Count verified and unverified users
      int verifiedCount = 0;
      int unverifiedCount = 0;
      
      for (QueryDocumentSnapshot doc in allUsers.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final isVerified = data['isVerified'] ?? false;
        
        if (isVerified) {
          verifiedCount++;
        } else {
          unverifiedCount++;
        }
      }

      setState(() {
        _status = '''Database Status:
• Total users: ${allUsers.docs.length}
• Verified users: $verifiedCount
• Unverified users: $unverifiedCount

${unverifiedCount > 0 ? 'Some users need verification fix!' : 'All users are verified and can sign in!'}''';
        _isLoading = false;
      });

    } catch (e) {
      setState(() {
        _status = 'Error checking status: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fix User Verification'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'User Verification Fix Tool',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'This tool will update all users with isVerified=false to isVerified=true, allowing them to sign in successfully.',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _checkVerificationStatus,
              icon: const Icon(Icons.search),
              label: const Text('Check Verification Status'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 12),
            
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _fixAllUsers,
              icon: const Icon(Icons.check_circle),
              label: const Text('Fix All Users (Set isVerified = true)'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 24),
            
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(),
              ),
            
            if (_status.isNotEmpty)
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Status:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: SingleChildScrollView(
                            child: Text(
                              _status,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}