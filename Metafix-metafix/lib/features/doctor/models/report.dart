import 'package:cloud_firestore/cloud_firestore.dart';

class MedicalReport {
  final String id;
  final String userId;
  final String doctorId;
  final String appointmentId;
  final String patientName;
  final String diagnosis;
  final String treatment;
  final Map<String, dynamic> footMapping;
  final String? heatmapUrl;
  final String? reportPdfUrl;
  final Map<String, dynamic> measurements;
  final List<String> recommendations;
  final DateTime reportDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  MedicalReport({
    required this.id,
    required this.userId,
    required this.doctorId,
    required this.appointmentId,
    required this.patientName,
    required this.diagnosis,
    required this.treatment,
    required this.footMapping,
    this.heatmapUrl,
    this.reportPdfUrl,
    this.measurements = const {},
    this.recommendations = const [],
    required this.reportDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MedicalReport.fromMap(Map<String, dynamic> map) {
    return MedicalReport(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      doctorId: map['doctorId'] ?? '',
      appointmentId: map['appointmentId'] ?? '',
      patientName: map['patientName'] ?? '',
      diagnosis: map['diagnosis'] ?? '',
      treatment: map['treatment'] ?? '',
      footMapping: Map<String, dynamic>.from(map['footMapping'] ?? {}),
      heatmapUrl: map['heatmapUrl'],
      reportPdfUrl: map['reportPdfUrl'],
      measurements: Map<String, dynamic>.from(map['measurements'] ?? {}),
      recommendations: List<String>.from(map['recommendations'] ?? []),
      reportDate: (map['reportDate'] as Timestamp).toDate(),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'doctorId': doctorId,
      'appointmentId': appointmentId,
      'patientName': patientName,
      'diagnosis': diagnosis,
      'treatment': treatment,
      'footMapping': footMapping,
      'heatmapUrl': heatmapUrl,
      'reportPdfUrl': reportPdfUrl,
      'measurements': measurements,
      'recommendations': recommendations,
      'reportDate': reportDate,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  MedicalReport copyWith({
    String? id,
    String? userId,
    String? doctorId,
    String? appointmentId,
    String? patientName,
    String? diagnosis,
    String? treatment,
    Map<String, dynamic>? footMapping,
    String? heatmapUrl,
    String? reportPdfUrl,
    Map<String, dynamic>? measurements,
    List<String>? recommendations,
    DateTime? reportDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MedicalReport(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      doctorId: doctorId ?? this.doctorId,
      appointmentId: appointmentId ?? this.appointmentId,
      patientName: patientName ?? this.patientName,
      diagnosis: diagnosis ?? this.diagnosis,
      treatment: treatment ?? this.treatment,
      footMapping: footMapping ?? this.footMapping,
      heatmapUrl: heatmapUrl ?? this.heatmapUrl,
      reportPdfUrl: reportPdfUrl ?? this.reportPdfUrl,
      measurements: measurements ?? this.measurements,
      recommendations: recommendations ?? this.recommendations,
      reportDate: reportDate ?? this.reportDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
