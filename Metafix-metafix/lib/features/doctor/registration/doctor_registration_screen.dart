import 'package:flutter/material.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/firestore_service.dart';
import '../../../main.dart';

class DoctorRegistrationScreen extends StatefulWidget {
  const DoctorRegistrationScreen({super.key});

  @override
  State<DoctorRegistrationScreen> createState() =>
      _DoctorRegistrationScreenState();
}

class _DoctorRegistrationScreenState extends State<DoctorRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  String name = '', email = '', credentials = '', clinicInfo = '';
  String specialization = '', phone = '', clinicAddress = '', city = '';
  String passkey = '';
  bool _loading = false;
  bool _submitted = false;
  final String _requiredPasskey = 'ORTHO2024';

  // Availability (simple: available all days, 9am-5pm)
  Map<String, List<String>> availability = {
    'Monday': ['09:00', '17:00'],
    'Tuesday': ['09:00', '17:00'],
    'Wednesday': ['09:00', '17:00'],
    'Thursday': ['09:00', '17:00'],
    'Friday': ['09:00', '17:00'],
    'Saturday': ['09:00', '17:00'],
    'Sunday': ['09:00', '17:00'],
  };

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _formKey.currentState?.save();
    if (passkey != _requiredPasskey) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid passkey. Please contact admin.')),
      );
      return;
    }
    setState(() {
      _loading = true;
      _submitted = false;
    });
    try {
      final user = AuthService().auth.currentUser;
      if (user == null) throw Exception('Not logged in');
      await FirestoreService().addDoctor(user.uid, {
        'name': name,
        'email': email,
        'credentials': credentials,
        'clinicInfo': clinicInfo,
        'specialization': specialization,
        'phoneNumber': phone,
        'clinicAddress': clinicAddress,
        'city': city,
        'availability': availability,
        'isApproved': false,
        'isAvailable': true,
        'passkey': passkey,
      });
      setState(() {
        _submitted = true;
      });
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _submitted = false);
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    } finally {
      setState(() => _loading = false);
    }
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
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFe3eee2),
      appBar: AppBar(
        title: const Text('Doctor Registration'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: theme.colorScheme.primary,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: Card(
              key: ValueKey(_loading.toString() + _submitted.toString()),
              elevation: 8,
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.medical_services,
                        size: 48,
                        color: Color(0xFF24522c),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        decoration: _inputDecoration('Name'),
                        onSaved: (v) => name = v ?? '',
                        validator:
                            (v) => v == null || v.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        decoration: _inputDecoration('Email'),
                        onSaved: (v) => email = v ?? '',
                        validator:
                            (v) => v == null || v.isEmpty ? 'Required' : null,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        decoration: _inputDecoration('Credentials'),
                        onSaved: (v) => credentials = v ?? '',
                        validator:
                            (v) => v == null || v.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        decoration: _inputDecoration('Clinic Info'),
                        onSaved: (v) => clinicInfo = v ?? '',
                        validator:
                            (v) => v == null || v.isEmpty ? 'Required' : null,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        decoration: _inputDecoration('Specialization').copyWith(
                          hintText: 'e.g. Orthopedic, Physiotherapist',
                        ),
                        onSaved: (v) => specialization = v ?? '',
                        validator:
                            (v) => v == null || v.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        decoration: _inputDecoration(
                          'Phone Number',
                        ).copyWith(hintText: 'Contact number'),
                        onSaved: (v) => phone = v ?? '',
                        validator:
                            (v) => v == null || v.isEmpty ? 'Required' : null,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        decoration: _inputDecoration(
                          'Clinic Address',
                        ).copyWith(hintText: 'Full address'),
                        onSaved: (v) => clinicAddress = v ?? '',
                        validator:
                            (v) => v == null || v.isEmpty ? 'Required' : null,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        decoration: _inputDecoration(
                          'City',
                        ).copyWith(hintText: 'City'),
                        onSaved: (v) => city = v ?? '',
                        validator:
                            (v) => v == null || v.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        decoration: _inputDecoration('Passkey (ask admin)'),
                        onSaved: (v) => passkey = v ?? '',
                        validator:
                            (v) => v == null || v.isEmpty ? 'Required' : null,
                        obscureText: true,
                      ),
                      const SizedBox(height: 32),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child:
                            _loading
                                ? const MetaFixLoading()
                                : _submitted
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
                                      'Submitted!',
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
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      elevation: 4,
                                      textStyle: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    onPressed: _submit,
                                    child: const Text('Submit'),
                                  ),
                                ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
