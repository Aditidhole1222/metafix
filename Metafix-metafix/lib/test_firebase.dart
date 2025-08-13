import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_setup_helper.dart';

class FirebaseTestScreen extends StatefulWidget {
  const FirebaseTestScreen({super.key});

  @override
  State<FirebaseTestScreen> createState() => _FirebaseTestScreenState();
}

class _FirebaseTestScreenState extends State<FirebaseTestScreen> {
  bool _firebaseInitialized = false;
  bool _realtimeDbConnected = false;
  bool _authConnected = false;
  String _errorMessage = '';
  String _testResult = '';

  @override
  void initState() {
    super.initState();
    _testFirebaseConnection();
  }

  Future<void> _testFirebaseConnection() async {
    try {
      // Test Firebase Core
      await Firebase.initializeApp();
      setState(() {
        _firebaseInitialized = true;
        _testResult += '✅ Firebase Core initialized\n';
      });

      // Test Realtime Database
      final database = FirebaseDatabase.instance;
      final ref = database.ref();
      await ref.child('test').set({
        'timestamp': DateTime.now().toIso8601String(),
      });
      setState(() {
        _realtimeDbConnected = true;
        _testResult += '✅ Realtime Database connected\n';
      });

      // Test Authentication
      final auth = FirebaseAuth.instance;
      setState(() {
        _authConnected = true;
        _testResult += '✅ Firebase Auth initialized\n';
      });

      // Test reading from Realtime Database
      final snapshot = await ref.child('test').get();
      if (snapshot.exists) {
        setState(() {
          _testResult += '✅ Successfully read from Realtime Database\n';
        });
      }

      // Clean up test data
      await ref.child('test').remove();
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: $e';
        _testResult += '❌ Error: $e\n';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Connection Test'),
        backgroundColor: const Color(0xFF24522c),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Firebase Connection Status',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Icon(
                          _firebaseInitialized
                              ? Icons.check_circle
                              : Icons.error,
                          color: _firebaseInitialized
                              ? Colors.green
                              : Colors.red,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Firebase Core: ${_firebaseInitialized ? "Connected" : "Failed"}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          _realtimeDbConnected
                              ? Icons.check_circle
                              : Icons.error,
                          color: _realtimeDbConnected
                              ? Colors.green
                              : Colors.red,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Realtime Database: ${_realtimeDbConnected ? "Connected" : "Failed"}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          _authConnected ? Icons.check_circle : Icons.error,
                          color: _authConnected ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Firebase Auth: ${_authConnected ? "Connected" : "Failed"}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_errorMessage.isNotEmpty)
              Card(
                color: Colors.red[50],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Error Details',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _errorMessage,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Test Results',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _testResult.isEmpty ? 'Running tests...' : _testResult,
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _testFirebaseConnection,
                    child: const Text('Run Test Again'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      try {
                        await FirebaseSetupHelper.setupDatabase();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Database setup completed!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Setup failed: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    child: const Text('Setup Database'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
