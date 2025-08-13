import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/services/firestore_service.dart';
import '../../user/models/user.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Users')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No users found.'));
          }
          final users = <User>[];
          for (final doc in snapshot.data!.docs) {
            try {
              final user = User.fromMap({
                ...doc.data() as Map<String, dynamic>,
                'id': doc.id,
              });
              users.add(user);
            } catch (e) {
              print('Error parsing user ${doc.id}: $e');
              // Skip this user and continue with others
            }
          }
          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundImage:
                      user.photoUrl != null
                          ? NetworkImage(user.photoUrl!)
                          : null,
                  child:
                      user.photoUrl == null ? const Icon(Icons.person) : null,
                ),
                title: Text(user.name),
                subtitle: Text(user.email),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => _showUserForm(context, user: user),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _confirmDeleteUser(context, user),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: Builder(
        builder:
            (context) => FloatingActionButton(
              onPressed: () => _showUserForm(context),
              child: const Icon(Icons.add),
              tooltip: 'Add User',
            ),
      ),
    );
  }

  void _confirmDeleteUser(BuildContext context, User user) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Delete User'),
            content: Text('Are you sure you want to delete ${user.name}?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () async {
                  await _firestoreService.deleteUser(user.id);
                  Navigator.of(context).pop();
                },
                child: const Text(
                  'Delete',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
    );
  }

  void _showUserForm(BuildContext context, {User? user}) {
    final _formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: user?.name ?? '');
    final emailController = TextEditingController(text: user?.email ?? '');
    final photoUrlController = TextEditingController(
      text: user?.photoUrl ?? '',
    );
    final bioController = TextEditingController(text: user?.bio ?? '');
    final sexController = TextEditingController(text: user?.sex ?? '');
    final ageController = TextEditingController(
      text: user?.age?.toString() ?? '',
    );
    final cityController = TextEditingController(text: user?.city ?? '');
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(user == null ? 'Add User' : 'Edit User'),
            content: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Name'),
                      validator:
                          (v) =>
                              v == null || v.trim().isEmpty
                                  ? 'Enter name'
                                  : null,
                    ),
                    TextFormField(
                      controller: emailController,
                      decoration: const InputDecoration(labelText: 'Email'),
                      validator:
                          (v) =>
                              v == null || v.trim().isEmpty
                                  ? 'Enter email'
                                  : null,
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
                      controller: sexController,
                      decoration: const InputDecoration(labelText: 'Sex'),
                    ),
                    TextFormField(
                      controller: ageController,
                      decoration: const InputDecoration(labelText: 'Age'),
                      keyboardType: TextInputType.number,
                    ),
                    TextFormField(
                      controller: cityController,
                      decoration: const InputDecoration(labelText: 'City'),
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
                      'sex': sexController.text.trim(),
                      'age': int.tryParse(ageController.text.trim()),
                      'city': cityController.text.trim(),
                      'createdAt': user?.createdAt ?? DateTime.now(),
                      'updatedAt': DateTime.now(),
                    };
                    try {
                      if (user == null) {
                        // Add new user
                        final newId =
                            FirebaseFirestore.instance
                                .collection('users')
                                .doc()
                                .id;
                        await _firestoreService.addUser(newId, {
                          ...data,
                          'id': newId,
                        });
                      } else {
                        // Update existing user
                        await _firestoreService.updateUser(user.id, data);
                      }
                      Navigator.of(context).pop();
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error:  $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
                child: Text(user == null ? 'Add' : 'Update'),
              ),
            ],
          ),
    );
  }
}
