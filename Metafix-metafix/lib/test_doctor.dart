import 'package:flutter/material.dart';
import 'features/doctor/main_doctor_navigation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'features/doctor/models/doctor.dart';

Future<void> addSampleDoctors() async {
  final doctors = [
    {
      'name': 'Dr. John Smith',
      'email': 'john.smith@hospital.com',
      'specialization': 'Orthopedic Surgery',
      'clinicName': 'City Ortho Clinic',
      'clinicAddress': '123 Main St, City',
      'phoneNumber': '+91 90000 00001',
      'isApproved': true,
      'isAvailable': true,
      'createdAt': DateTime.now(),
      'updatedAt': DateTime.now(),
    },
    {
      'name': 'Dr. Priya Mehra',
      'email': 'priya.mehra@hospital.com',
      'specialization': 'Sports Medicine',
      'clinicName': 'SportsMed Center',
      'clinicAddress': '456 Sports Ave, City',
      'phoneNumber': '+91 90000 00002',
      'isApproved': true,
      'isAvailable': true,
      'createdAt': DateTime.now(),
      'updatedAt': DateTime.now(),
    },
    {
      'name': 'Dr. Amit Patel',
      'email': 'amit.patel@hospital.com',
      'specialization': 'Physical Therapy',
      'clinicName': 'Therapy Plus',
      'clinicAddress': '789 Health Rd, City',
      'phoneNumber': '+91 90000 00003',
      'isApproved': true,
      'isAvailable': true,
      'createdAt': DateTime.now(),
      'updatedAt': DateTime.now(),
    },
  ];

  for (final doc in doctors) {
    await FirebaseFirestore.instance.collection('doctors').add(doc);
  }
  print('Sample doctors added to Firestore.');
}

void main() {
  print('Testing Doctor model boolean parsing...');

  // Test case 1: Boolean values as strings
  final testData1 = {
    'id': 'test1',
    'name': 'Dr. Test',
    'email': 'test@example.com',
    'isApproved': 'true',
    'isAvailable': 'false',
    'createdAt': DateTime.now(),
    'updatedAt': DateTime.now(),
  };

  try {
    final doctor1 = Doctor.fromMap(testData1);
    print(
      '✅ Test 1 passed: isApproved=${doctor1.isApproved}, isAvailable=${doctor1.isAvailable}',
    );
  } catch (e) {
    print('❌ Test 1 failed: $e');
  }

  // Test case 2: Boolean values as actual booleans
  final testData2 = {
    'id': 'test2',
    'name': 'Dr. Test 2',
    'email': 'test2@example.com',
    'isApproved': true,
    'isAvailable': false,
    'createdAt': DateTime.now(),
    'updatedAt': DateTime.now(),
  };

  try {
    final doctor2 = Doctor.fromMap(testData2);
    print(
      '✅ Test 2 passed: isApproved=${doctor2.isApproved}, isAvailable=${doctor2.isAvailable}',
    );
  } catch (e) {
    print('❌ Test 2 failed: $e');
  }

  // Test case 3: Boolean values as integers
  final testData3 = {
    'id': 'test3',
    'name': 'Dr. Test 3',
    'email': 'test3@example.com',
    'isApproved': 1,
    'isAvailable': 0,
    'createdAt': DateTime.now(),
    'updatedAt': DateTime.now(),
  };

  try {
    final doctor3 = Doctor.fromMap(testData3);
    print(
      '✅ Test 3 passed: isApproved=${doctor3.isApproved}, isAvailable=${doctor3.isAvailable}',
    );
  } catch (e) {
    print('❌ Test 3 failed: $e');
  }

  // Test case 4: Null values (should use defaults)
  final testData4 = {
    'id': 'test4',
    'name': 'Dr. Test 4',
    'email': 'test4@example.com',
    'createdAt': DateTime.now(),
    'updatedAt': DateTime.now(),
  };

  try {
    final doctor4 = Doctor.fromMap(testData4);
    print(
      '✅ Test 4 passed: isApproved=${doctor4.isApproved}, isAvailable=${doctor4.isAvailable}',
    );
  } catch (e) {
    print('❌ Test 4 failed: $e');
  }

  print('\nAll tests completed!');
}

class TestDoctorApp extends StatelessWidget {
  const TestDoctorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Doctor Test',
      theme: ThemeData(
        primaryColor: const Color(0xFF24522c),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF24522c)),
      ),
      home: const MainDoctorNavigation(),
    );
  }
}
