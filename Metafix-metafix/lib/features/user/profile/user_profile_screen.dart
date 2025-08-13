import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:typed_data';
import '../../../core/services/storage_service.dart';
import '../../../core/services/firestore_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../features/doctor/models/report.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:http/http.dart' as http;
import '../../../core/services/auth_service.dart';
import '../../../main.dart';
import 'package:flutter_svg/flutter_svg.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  String name = '', bio = '', sex = '', city = '';
  int age = 0;
  File? _imageFile;
  String? _photoUrl;
  bool _loading = false;
  bool _saved = false;
  List<MedicalReport> _reports = [];
  File? _externalReportFile;
  bool _reportLoading = false;

  @override
  void initState() {
    super.initState();
    final user = AuthService().auth.currentUser;
    if (user == null) {
      // Not authenticated, redirect to login
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacementNamed('/login');
      });
      return;
    }
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() => _reportLoading = true);
    final query =
        await FirebaseFirestore.instance
            .collection('reports')
            .where('userId', isEqualTo: AuthService().auth.currentUser!.uid)
            .get();
    setState(() {
      _reports =
          query.docs
              .map(
                (doc) => MedicalReport.fromMap({
                  ...doc.data() as Map<String, dynamic>,
                  'id': doc.id,
                }),
              )
              .toList();
      _reportLoading = false;
    });
  }

  Future<void> _downloadReportPdf(MedicalReport report) async {
    final pdf = pw.Document();
    pw.Widget? heatmapWidget;
    if (report.heatmapUrl != null && report.heatmapUrl!.isNotEmpty) {
      // Fetch image bytes from network
      final response = await http.get(Uri.parse(report.heatmapUrl!));
      if (response.statusCode == 200) {
        final imageBytes = response.bodyBytes;
        heatmapWidget = pw.Column(
          children: [
            pw.SizedBox(height: 16),
            pw.Text('Foot Heatmap:'),
            pw.Image(pw.MemoryImage(imageBytes)),
          ],
        );
      }
    }
    pdf.addPage(
      pw.Page(
        build:
            (pw.Context context) => pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Medical Report',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 16),
                pw.Text('Patient Name: ${report.patientName}'),
                pw.Text('Diagnosis: ${report.diagnosis}'),
                pw.Text('Treatment: ${report.treatment}'),
                pw.Text(
                  'Recommendations: ${report.recommendations.join(", ")}',
                ),
                if (heatmapWidget != null) heatmapWidget,
              ],
            ),
      ),
    );
    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  Future<void> _pickExternalReport() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _externalReportFile = File(picked.path);
      });
      // Optionally upload to storage and link to user profile
    }
  }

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
    String? photoUrl = _photoUrl;
    if (_imageFile != null) {
      try {
        photoUrl = await StorageService().uploadFile(
          'profile_photos/${AuthService().auth.currentUser!.uid}.jpg',
          _imageFile!,
        );
        setState(() {
          _photoUrl = photoUrl;
        });
      } catch (e) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to upload photo: $e')));
        return;
      }
    }
    // Save profile data to Firestore
    final data = {
      'id': AuthService().auth.currentUser!.uid,
      'name': name,
      'bio': bio,
      'sex': sex,
      'age': age,
      'city': city,
      'photoUrl': photoUrl,
      'updatedAt': DateTime.now(),
    };
    await FirestoreService().addUser(AuthService().auth.currentUser!.uid, data);
    setState(() {
      _saved = true;
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _saved = false);
    });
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
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFe3eee2),
      appBar: AppBar(
        leading: IconButton(
          icon: SvgPicture.asset('idea/Icons/menu.svg', width: 28, height: 28),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
        title: const Text('Profile'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: theme.colorScheme.primary,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 56,
                        backgroundColor: Colors.white,
                        child: CircleAvatar(
                          radius: 50,
                          backgroundImage:
                              _imageFile != null
                                  ? FileImage(_imageFile!)
                                  : (_photoUrl != null && _photoUrl!.isNotEmpty
                                      ? NetworkImage(_photoUrl!)
                                          as ImageProvider
                                      : AssetImage(
                                        'assets/images/default_profile.png',
                                      )),
                          backgroundColor: const Color(0xFFe3eee2),
                        ),
                      ),
                      Positioned(
                        bottom: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            padding: const EdgeInsets.all(6),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                    ],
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
                          'Personal Information',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF24522c),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          decoration: _inputDecoration('Name').copyWith(
                            prefixIcon: const Icon(Icons.person),
                            hintText: 'Enter your full name',
                          ),
                          onSaved: (v) => name = v ?? '',
                          validator:
                              (v) => v == null || v.isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          decoration: _inputDecoration('Bio').copyWith(
                            prefixIcon: const Icon(Icons.info),
                            hintText: 'Tell us about yourself',
                          ),
                          onSaved: (v) => bio = v ?? '',
                          maxLines: 2,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                decoration: _inputDecoration('Sex').copyWith(
                                  prefixIcon: const Icon(Icons.transgender),
                                  hintText: 'Gender',
                                ),
                                onSaved: (v) => sex = v ?? '',
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                decoration: _inputDecoration('Age').copyWith(
                                  prefixIcon: const Icon(Icons.cake),
                                  hintText: 'Your age',
                                ),
                                keyboardType: TextInputType.number,
                                onSaved:
                                    (v) => age = int.tryParse(v ?? '') ?? 0,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          decoration: _inputDecoration('City').copyWith(
                            prefixIcon: const Icon(Icons.location_city),
                            hintText: 'Where do you live?',
                          ),
                          onSaved: (v) => city = v ?? '',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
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
                              onPressed: _saveProfile,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                minimumSize: const Size.fromHeight(48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              child: const Text('SAVE'),
                            ),
                          ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
