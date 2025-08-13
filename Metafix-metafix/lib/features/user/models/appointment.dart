import 'package:cloud_firestore/cloud_firestore.dart';

enum AppointmentStatus { pending, confirmed, completed, cancelled, paid }

class Appointment {
  final String id;
  final String userId;
  final String doctorId;
  final DateTime appointmentDate;
  final String timeSlot;
  final AppointmentStatus status;
  final double amount;
  final bool isPaid;
  final String? notes;
  final String? reportId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Appointment({
    required this.id,
    required this.userId,
    required this.doctorId,
    required this.appointmentDate,
    required this.timeSlot,
    required this.status,
    required this.amount,
    this.isPaid = false,
    this.notes,
    this.reportId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Appointment.fromMap(Map<String, dynamic> map) {
    return Appointment(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      doctorId: map['doctorId'] ?? '',
      appointmentDate: (map['appointmentDate'] as Timestamp).toDate(),
      timeSlot: map['timeSlot'] ?? '',
      status: AppointmentStatus.values.firstWhere(
        (e) => e.toString() == 'AppointmentStatus.${map['status']}',
        orElse: () => AppointmentStatus.pending,
      ),
      amount: (map['amount'] ?? 0).toDouble(),
      isPaid: map['isPaid'] ?? false,
      notes: map['notes'],
      reportId: map['reportId'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'doctorId': doctorId,
      'appointmentDate': appointmentDate,
      'timeSlot': timeSlot,
      'status': status.toString().split('.').last,
      'amount': amount,
      'isPaid': isPaid,
      'notes': notes,
      'reportId': reportId,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  Appointment copyWith({
    String? id,
    String? userId,
    String? doctorId,
    DateTime? appointmentDate,
    String? timeSlot,
    AppointmentStatus? status,
    double? amount,
    bool? isPaid,
    String? notes,
    String? reportId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Appointment(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      doctorId: doctorId ?? this.doctorId,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      timeSlot: timeSlot ?? this.timeSlot,
      status: status ?? this.status,
      amount: amount ?? this.amount,
      isPaid: isPaid ?? this.isPaid,
      notes: notes ?? this.notes,
      reportId: reportId ?? this.reportId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
