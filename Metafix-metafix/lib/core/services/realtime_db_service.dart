import 'package:firebase_database/firebase_database.dart';

class RealtimeDbService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  // Write a doctor's schedule for a specific day
  Future<void> setDoctorScheduleDay({
    required String doctorId,
    required String dayOfWeek,
    required List<Map<String, dynamic>> slots, // [{time, status, bookedBy?}]
  }) async {
    await _db.child('schedules/$doctorId/$dayOfWeek').set(slots);
  }

  // Listen for real-time schedule changes for a doctor
  Stream<Map<String, dynamic>?> streamDoctorSchedule(String doctorId) {
    return _db.child('schedules/$doctorId').onValue.map((event) {
      final data = event.snapshot.value;
      if (data is Map) {
        return Map<String, dynamic>.from(data);
      }
      return null;
    });
  }

  // Write a new appointment
  Future<String> createAppointment({
    required String doctorId,
    required String userId,
    required String date,
    required String time,
    required String status,
    String? notes,
  }) async {
    final newRef = _db.child('appointments').push();
    await newRef.set({
      'doctorId': doctorId,
      'userId': userId,
      'date': date,
      'time': time,
      'status': status,
      'notes': notes ?? '',
    });
    return newRef.key!;
  }

  // Listen for all appointments for a doctor
  Stream<Map<String, dynamic>> streamDoctorAppointments(String doctorId) {
    return _db
        .child('appointments')
        .orderByChild('doctorId')
        .equalTo(doctorId)
        .onValue
        .map((event) {
          final data = event.snapshot.value;
          if (data is Map) {
            return Map<String, dynamic>.from(data);
          }
          return {};
        });
  }

  // Listen for all appointments for a user
  Stream<Map<String, dynamic>> streamUserAppointments(String userId) {
    return _db
        .child('appointments')
        .orderByChild('userId')
        .equalTo(userId)
        .onValue
        .map((event) {
          final data = event.snapshot.value;
          if (data is Map) {
            return Map<String, dynamic>.from(data);
          }
          return {};
        });
  }

  // Read a doctor's schedule for a specific day (once)
  Future<List<Map<String, dynamic>>> getDoctorScheduleDay({
    required String doctorId,
    required String dayOfWeek,
  }) async {
    final snapshot = await _db.child('schedules/$doctorId/$dayOfWeek').get();
    if (snapshot.exists && snapshot.value is List) {
      return List<Map<String, dynamic>>.from(snapshot.value as List);
    }
    return [];
  }

  // Read a single appointment by ID
  Future<Map<String, dynamic>?> getAppointment(String appointmentId) async {
    final snapshot = await _db.child('appointments/$appointmentId').get();
    if (snapshot.exists) {
      return Map<String, dynamic>.from(snapshot.value as Map);
    }
    return null;
  }
}
