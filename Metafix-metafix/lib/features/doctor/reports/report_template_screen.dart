import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/services/firestore_service.dart';
import '../models/report.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../core/services/storage_service.dart';
import '../../../main.dart';

class ReportTemplateScreen extends StatefulWidget {
  final Map<String, dynamic> appointment;
  const ReportTemplateScreen({Key? key, required this.appointment})
    : super(key: key);

  @override
  State<ReportTemplateScreen> createState() => _ReportTemplateScreenState();
}

class _ReportTemplateScreenState extends State<ReportTemplateScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _patientNameController;
  late TextEditingController _diagnosisController;
  late TextEditingController _treatmentController;
  late TextEditingController _recommendationsController;
  bool _loading = false;
  String? _reportId;
  File? _heatmapFile;
  String? _heatmapUrl;

  @override
  void initState() {
    super.initState();
    _patientNameController = TextEditingController(
      text: widget.appointment['patientName'] ?? '',
    );
    _diagnosisController = TextEditingController();
    _treatmentController = TextEditingController();
    _recommendationsController = TextEditingController();
    _loadReport();
  }

  Future<void> _loadReport() async {
    setState(() => _loading = true);
    final appointmentId = widget.appointment['id'] ?? '';
    final doc = await FirestoreService().getReport(appointmentId);
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      final report = MedicalReport.fromMap({...data, 'id': doc.id});
      _reportId = report.id;
      _diagnosisController.text = report.diagnosis;
      _treatmentController.text = report.treatment;
      _recommendationsController.text = report.recommendations.join(', ');
      _heatmapUrl = report.heatmapUrl;
    }
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _patientNameController.dispose();
    _diagnosisController.dispose();
    _treatmentController.dispose();
    _recommendationsController.dispose();
    super.dispose();
  }

  Future<void> _pickHeatmapImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _heatmapFile = File(picked.path);
      });
    }
  }

  Future<void> _uploadHeatmap(String reportId) async {
    if (_heatmapFile != null) {
      _heatmapUrl = await StorageService().uploadFile(
        'heatmaps/$reportId.jpg',
        _heatmapFile!,
      );
    }
  }

  void _saveReport() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final now = DateTime.now();
    final appointment = widget.appointment;
    final reportId = appointment['id'];
    await _uploadHeatmap(reportId);
    final report = MedicalReport(
      id: reportId,
      userId: appointment['userId'] ?? '',
      doctorId: appointment['doctorId'] ?? '',
      appointmentId: appointment['id'],
      patientName: _patientNameController.text,
      diagnosis: _diagnosisController.text,
      treatment: _treatmentController.text,
      footMapping: {},
      heatmapUrl: _heatmapUrl,
      reportPdfUrl: null,
      measurements: {},
      recommendations:
          _recommendationsController.text
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList(),
      reportDate: now,
      createdAt: now,
      updatedAt: now,
    );
    await FirestoreService().addReport(report.id, report.toMap());
    setState(() => _loading = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Report saved successfully!')));
  }

  Future<void> _downloadPdf() async {
    final pdf = pw.Document();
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
                pw.Text('Patient Name: ${_patientNameController.text}'),
                pw.Text('Diagnosis: ${_diagnosisController.text}'),
                pw.Text('Treatment: ${_treatmentController.text}'),
                pw.Text('Recommendations: ${_recommendationsController.text}'),
              ],
            ),
      ),
    );
    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Template'),
        backgroundColor: const Color(0xFF24522c),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: 'Download as PDF',
            onPressed: _downloadPdf,
          ),
        ],
      ),
      body:
          _loading
              ? const MetaFixLoading()
              : Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      TextFormField(
                        controller: _patientNameController,
                        decoration: const InputDecoration(
                          labelText: 'Patient Name',
                          border: OutlineInputBorder(),
                        ),
                        readOnly: true,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _diagnosisController,
                        decoration: const InputDecoration(
                          labelText: 'Diagnosis',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 2,
                        validator:
                            (value) =>
                                value == null || value.isEmpty
                                    ? 'Enter diagnosis'
                                    : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _treatmentController,
                        decoration: const InputDecoration(
                          labelText: 'Treatment',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 2,
                        validator:
                            (value) =>
                                value == null || value.isEmpty
                                    ? 'Enter treatment'
                                    : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _recommendationsController,
                        decoration: const InputDecoration(
                          labelText: 'Recommendations',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Foot Heatmap',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      _heatmapFile != null
                          ? Image.file(_heatmapFile!, height: 120)
                          : (_heatmapUrl != null && _heatmapUrl!.isNotEmpty
                              ? Image.network(_heatmapUrl!, height: 120)
                              : const Text('No heatmap uploaded')),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: _pickHeatmapImage,
                        icon: const Icon(Icons.image),
                        label: const Text('Upload Heatmap'),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: _saveReport,
                        icon: const Icon(Icons.save),
                        label: const Text('Save Report'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF24522c),
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(48),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
    );
  }
}
