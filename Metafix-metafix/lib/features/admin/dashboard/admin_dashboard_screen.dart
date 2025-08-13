import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../doctor/models/doctor.dart';
import '../../user/models/user.dart';
import '../../user/models/product.dart';
import '../../../main.dart'; // For MetaFixLoading
import 'package:flutter_svg/flutter_svg.dart';
import 'product_management_screen.dart';
import 'user_management_screen.dart';
import 'doctor_management_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFe3eee2),
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/images/app_logo.png', height: 40),
            const SizedBox(width: 12),
            const Text('Admin Dashboard'),
          ],
        ),
        backgroundColor: const Color(0xFF24522c),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            tooltip: 'Notifications',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notifications coming soon!')),
              );
            },
          ),
        ],
      ),
      body: Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Welcome Section
              Center(
                child: Column(
                  children: [
                    Image.asset('assets/images/app_logo.png', height: 120),
                    const SizedBox(height: 16),
                    const Text(
                      'Welcome to Metafix Admin',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF24522c),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Manage your platform',
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),

              // Manage Users Button
              _buildAdminButton(
                'Manage Users',
                Icons.people,
                Colors.blue,
                () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const UserManagementScreen(),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Manage Doctors Button
              _buildAdminButton(
                'Manage Doctors',
                Icons.medical_services,
                Colors.green,
                () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const DoctorManagementScreen(),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Manage Products Button
              _buildAdminButton(
                'Manage Products',
                Icons.shopping_bag,
                Colors.orange,
                () => _showProductsManagement(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdminButton(
    String title,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 80,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
          textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32),
            const SizedBox(width: 16),
            Text(title),
          ],
        ),
      ),
    );
  }

  void _showUsersManagement() {
    // No longer used; navigation handled in button
  }

  void _showDoctorsManagement() {
    // No longer used; navigation handled in button
  }

  void _showProductsManagement() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const ProductManagementScreen()),
    );
  }
}
