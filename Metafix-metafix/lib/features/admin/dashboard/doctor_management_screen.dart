import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/services/firestore_service.dart';
import '../../doctor/models/doctor.dart';

class DoctorManagementScreen extends StatefulWidget {
  const DoctorManagementScreen({super.key});

  @override
  State<DoctorManagementScreen> createState() => _DoctorManagementScreenState();
}

class _DoctorManagementScreenState extends State<DoctorManagementScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Doctors')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('doctors').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No doctors found.'));
          }
          final doctors = <Doctor>[];
          for (final doc in snapshot.data!.docs) {
            try {
              final doctor = Doctor.fromMap({
                ...doc.data() as Map<String, dynamic>,
                'id': doc.id,
              });
              doctors.add(doctor);
            } catch (e) {
              print('Error parsing doctor ${doc.id}: $e');
              // Skip this doctor and continue with others
            }
          }
          return ListView.builder(
            itemCount: doctors.length,
            itemBuilder: (context, index) {
              final doctor = doctors[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: doctor.photoUrl != null
                      ? NetworkImage(doctor.photoUrl!)
                      : null,
                  child: doctor.photoUrl == null
                      ? const Icon(Icons.person)
                      : null,
                ),
                title: Text(doctor.name),
                subtitle: Text(doctor.email),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => _showDoctorForm(context, doctor: doctor),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _confirmDeleteDoctor(context, doctor),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: Builder(
        builder: (context) => FloatingActionButton(
          onPressed: () => _showDoctorForm(context),
          child: const Icon(Icons.add),
          tooltip: 'Add Doctor',
        ),
      ),
    );
  }

  void _confirmDeleteDoctor(BuildContext context, Doctor doctor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Doctor'),
        content: Text('Are you sure you want to delete ${doctor.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await _firestoreService.deleteDoctor(doctor.id);
              Navigator.of(context).pop();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showDoctorForm(BuildContext context, {Doctor? doctor}) {
    final _formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: doctor?.name ?? '');
    final emailController = TextEditingController(text: doctor?.email ?? '');
    final photoUrlController = TextEditingController(
      text: doctor?.photoUrl ?? '',
    );
    final bioController = TextEditingController(text: doctor?.bio ?? '');
    final specializationController = TextEditingController(
      text: doctor?.specialization ?? '',
    );
    final clinicNameController = TextEditingController(
      text: doctor?.clinicName ?? '',
    );
    final clinicAddressController = TextEditingController(
      text: doctor?.clinicAddress ?? '',
    );
    final phoneNumberController = TextEditingController(
      text: doctor?.phoneNumber ?? '',
    );
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(doctor == null ? 'Add Doctor' : 'Edit Doctor'),
        content: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Enter name' : null,
                ),
                TextFormField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Enter email' : null,
                ),
                TextFormField(
                  controller: photoUrlController,
                  decoration: const InputDecoration(labelText: 'Photo URL'),
                ),
                TextFormField(
                  controller: bioController,
                  decoration: const InputDecoration(labelText: 'Bio'),
                ),
                TextFormField(
                  controller: specializationController,
                  decoration: const InputDecoration(
                    labelText: 'Specialization',
                  ),
                ),
                TextFormField(
                  controller: clinicNameController,
                  decoration: const InputDecoration(labelText: 'Clinic Name'),
                ),
                TextFormField(
                  controller: clinicAddressController,
                  decoration: const InputDecoration(
                    labelText: 'Clinic Address',
                  ),
                ),
                TextFormField(
                  controller: phoneNumberController,
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (_formKey.currentState!.validate()) {
                final data = {
                  'name': nameController.text.trim(),
                  'email': emailController.text.trim(),
                  'photoUrl': photoUrlController.text.trim(),
                  'bio': bioController.text.trim(),
                  'specialization': specializationController.text.trim(),
                  'clinicName': clinicNameController.text.trim(),
                  'clinicAddress': clinicAddressController.text.trim(),
                  'phoneNumber': phoneNumberController.text.trim(),
                  'createdAt': doctor?.createdAt ?? DateTime.now(),
                  'updatedAt': DateTime.now(),
                  'isApproved': doctor?.isApproved ?? true,
                  'isAvailable': doctor?.isAvailable ?? true,
                  'availability': doctor?.availability ?? {},
                  'appointments': doctor?.appointments ?? [],
                  'patients': doctor?.patients ?? [],
                  'reports': doctor?.reports ?? [],
                };
                try {
                  if (doctor == null) {
                    // Add new doctor
                    final newId = FirebaseFirestore.instance
                        .collection('doctors')
                        .doc()
                        .id;
                    await _firestoreService.addDoctor(newId, {
                      ...data,
                      'id': newId,
                    });
                  } else {
                    // Update existing doctor
                    await _firestoreService.updateDoctor(doctor.id, data);
                  }
                  Navigator.of(context).pop();
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: Text(doctor == null ? 'Add' : 'Update'),
          ),
        ],
      ),
    );
  }
}
