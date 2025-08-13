import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../core/services/storage_service.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/services/auth_service.dart';
import '../../../main.dart';

class DoctorProfileScreen extends StatefulWidget {
  const DoctorProfileScreen({super.key});

  @override
  State<DoctorProfileScreen> createState() => _DoctorProfileScreenState();
}

class _DoctorProfileScreenState extends State<DoctorProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  bool _saved = false;
  File? _imageFile;

  // Form fields
  String name = 'Dr. Smith',
      bio = 'Experienced orthopedic specialist',
      specialization = 'Orthopedic Surgery',
      clinicName = 'MetaFix Orthopedic Clinic',
      clinicAddress = '123 Medical Center, City',
      phoneNumber = '+91 98765 43210';

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _imageFile = File(picked.path);
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _formKey.currentState?.save();
    setState(() {
      _loading = true;
      _saved = false;
    });
    final user = AuthService().auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Not authenticated. Please log in.')),
      );
      setState(() => _loading = false);
      return;
    }
    String? photoUrl;
    if (_imageFile != null) {
      try {
        photoUrl = await StorageService().uploadFile(
          'profile_photos/${user.uid}.jpg',
          _imageFile!,
        );
      } catch (e) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to upload photo: $e')));
        return;
      }
    }
    final data = {
      'id': user.uid,
      'name': name,
      'bio': bio,
      'specialization': specialization,
      'clinicName': clinicName,
      'clinicAddress': clinicAddress,
      'phoneNumber': phoneNumber,
      'photoUrl': photoUrl,
      'updatedAt': DateTime.now(),
    };
    try {
      await FirestoreService().addDoctor(user.uid, data);
      setState(() {
        _saved = true;
      });
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _saved = false);
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to save profile: $e')));
    }
    setState(() => _loading = false);
  }

  InputDecoration _inputDecoration(String label) => InputDecoration(
    labelText: label,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFe3eee2),
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset('assets/icons/metaflix.png'),
        ),
        title: const Text('Doctor Profile'),
        backgroundColor: const Color(0xFF24522c),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Picture
              _buildProfilePicture(),
              const SizedBox(height: 24),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Personal Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF24522c),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        decoration: _inputDecoration('Full Name').copyWith(
                          prefixIcon: const Icon(Icons.person),
                          hintText: 'Enter your full name',
                        ),
                        initialValue: name,
                        onSaved: (v) => name = v ?? '',
                        validator:
                            (v) => v == null || v.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        decoration: _inputDecoration('Specialization').copyWith(
                          prefixIcon: const Icon(Icons.medical_services),
                          hintText: 'Your specialty',
                        ),
                        initialValue: specialization,
                        onSaved: (v) => specialization = v ?? '',
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        decoration: _inputDecoration('Phone Number').copyWith(
                          prefixIcon: const Icon(Icons.phone),
                          hintText: 'Contact number',
                        ),
                        initialValue: phoneNumber,
                        onSaved: (v) => phoneNumber = v ?? '',
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        decoration: _inputDecoration('Bio').copyWith(
                          prefixIcon: const Icon(Icons.info),
                          hintText: 'Tell us about yourself',
                        ),
                        initialValue: bio,
                        onSaved: (v) => bio = v ?? '',
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Clinic Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF24522c),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        decoration: _inputDecoration('Clinic Name').copyWith(
                          prefixIcon: const Icon(Icons.local_hospital),
                          hintText: 'Name of your clinic',
                        ),
                        initialValue: clinicName,
                        onSaved: (v) => clinicName = v ?? '',
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        decoration: _inputDecoration('Clinic Address').copyWith(
                          prefixIcon: const Icon(Icons.location_on),
                          hintText: 'Clinic address',
                        ),
                        initialValue: clinicAddress,
                        onSaved: (v) => clinicAddress = v ?? '',
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child:
                    _loading
                        ? const MetaFixLoading()
                        : _saved
                        ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: 28,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Profile Updated!',
                              style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        )
                        : SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              elevation: 4,
                              textStyle: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            onPressed: _saveProfile,
                            child: const Text('SAVE'),
                          ),
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfilePicture() {
    return Center(
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          CircleAvatar(
            radius: 66,
            backgroundColor: Colors.white,
            child: CircleAvatar(
              radius: 60,
              backgroundImage:
                  _imageFile != null
                      ? FileImage(_imageFile!)
                      : AssetImage('assets/images/default_profile.png')
                          as ImageProvider,
              backgroundColor: const Color(0xFF24522c),
              child:
                  _imageFile == null
                      ? const Icon(Icons.person, color: Colors.white, size: 60)
                      : null,
            ),
          ),
          Positioned(
            bottom: 8,
            right: 8,
            child: GestureDetector(
              onTap: _pickImage,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                padding: const EdgeInsets.all(8),
                child: const Icon(
                  Icons.camera_alt,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfo() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Personal Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF24522c),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: _inputDecoration('Full Name'),
              initialValue: name,
              onSaved: (v) => name = v ?? '',
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: _inputDecoration('Specialization'),
              initialValue: specialization,
              onSaved: (v) => specialization = v ?? '',
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: _inputDecoration('Phone Number'),
              initialValue: phoneNumber,
              onSaved: (v) => phoneNumber = v ?? '',
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: _inputDecoration('Bio'),
              initialValue: bio,
              onSaved: (v) => bio = v ?? '',
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClinicInfo() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Clinic Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF24522c),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: _inputDecoration('Clinic Name'),
              initialValue: clinicName,
              onSaved: (v) => clinicName = v ?? '',
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: _inputDecoration('Clinic Address'),
              initialValue: clinicAddress,
              onSaved: (v) => clinicAddress = v ?? '',
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child:
          _loading
              ? const MetaFixLoading()
              : _saved
              ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.check_circle, color: Colors.green, size: 28),
                  SizedBox(width: 8),
                  Text(
                    'Profile Updated!',
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              )
              : SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF24522c),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    elevation: 4,
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: _saveProfile,
                  child: const Text('Save Profile'),
                ),
              ),
    );
  }
}
