import 'package:cloud_firestore/cloud_firestore.dart';
import '../../features/user/models/user.dart';
import '../../features/doctor/models/doctor.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Users
  Future<void> addUser(String uid, Map<String, dynamic> data) =>
      _db.collection('users').doc(uid).set(data);

  Future<User?> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      return User.fromMap({...doc.data()!, 'id': doc.id});
    }
    return null;
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) =>
      _db.collection('users').doc(uid).update(data);

  Future<void> deleteUser(String uid) =>
      _db.collection('users').doc(uid).delete();

  // Doctors
  Future<void> addDoctor(String uid, Map<String, dynamic> data) =>
      _db.collection('doctors').doc(uid).set(data);

  Future<Doctor?> getDoctor(String uid) async {
    final doc = await _db.collection('doctors').doc(uid).get();
    if (doc.exists) {
      return Doctor.fromMap({...doc.data()!, 'id': doc.id});
    }
    return null;
  }

  Future<void> updateDoctor(String uid, Map<String, dynamic> data) =>
      _db.collection('doctors').doc(uid).update(data);

  Future<void> deleteDoctor(String uid) =>
      _db.collection('doctors').doc(uid).delete();

  Future<List<Doctor>> getTopDoctors() async {
    final querySnapshot =
        await _db
            .collection('doctors')
            .where('isApproved', isEqualTo: true)
            .where('isAvailable', isEqualTo: true)
            .limit(10)
            .get();

    return querySnapshot.docs.map((doc) {
      return Doctor.fromMap({...doc.data(), 'id': doc.id});
    }).toList();
  }

  // Appointments
  Future<void> addAppointment(String id, Map<String, dynamic> data) =>
      _db.collection('appointments').doc(id).set(data);
  Future<DocumentSnapshot> getAppointment(String id) =>
      _db.collection('appointments').doc(id).get();

  // Products
  Future<void> addProduct(String id, Map<String, dynamic> data) =>
      _db.collection('products').doc(id).set(data);
  Future<DocumentSnapshot> getProduct(String id) =>
      _db.collection('products').doc(id).get();

  // Orders
  Future<void> addOrder(String id, Map<String, dynamic> data) =>
      _db.collection('orders').doc(id).set(data);
  Future<DocumentSnapshot> getOrder(String id) =>
      _db.collection('orders').doc(id).get();

  // Reports
  Future<void> addReport(String id, Map<String, dynamic> data) =>
      _db.collection('reports').doc(id).set(data);
  Future<DocumentSnapshot> getReport(String id) =>
      _db.collection('reports').doc(id).get();

  // Admin Config
  Future<void> setAdminConfig(String id, Map<String, dynamic> data) =>
      _db.collection('admin_config').doc(id).set(data);
  Future<DocumentSnapshot> getAdminConfig(String id) =>
      _db.collection('admin_config').doc(id).get();

  // Doctor Schedules
  Future<void> setDoctorSchedule(
    String doctorId,
    Map<String, dynamic> scheduleData,
  ) => _db
      .collection('doctors')
      .doc(doctorId)
      .collection('schedules')
      .doc('current')
      .set(scheduleData);

  Future<Map<String, dynamic>?> getDoctorSchedule(String doctorId) async {
    final doc =
        await _db
            .collection('doctors')
            .doc(doctorId)
            .collection('schedules')
            .doc('current')
            .get();
    if (doc.exists) {
      return doc.data();
    }
    return null;
  }

  Stream<Map<String, dynamic>?> streamDoctorSchedule(String doctorId) {
    return _db
        .collection('doctors')
        .doc(doctorId)
        .collection('schedules')
        .doc('current')
        .snapshots()
        .map((doc) => doc.data());
  }

  Future<void> bookSlot({
    required String doctorId,
    required String day,
    required String time,
    required String userId,
    required String userName,
  }) async {
    final scheduleRef = _db
        .collection('doctors')
        .doc(doctorId)
        .collection('schedules')
        .doc('current');
    final doc = await scheduleRef.get();
    if (!doc.exists) return;
    final data = doc.data()!;
    final slots = List<Map<String, dynamic>>.from(data[day] ?? []);
    for (var slot in slots) {
      if (slot['time'] == time) {
        slot['status'] = 'booked';
        slot['bookedBy'] = userId;
        slot['bookedUserName'] = userName;
      }
    }
    data[day] = slots;
    await scheduleRef.set(data);
  }

  // Notifications
  Future<void> addDoctorNotification(
    String doctorId,
    Map<String, dynamic> data,
  ) async {
    final notifRef =
        _db
            .collection('doctors')
            .doc(doctorId)
            .collection('notifications')
            .doc();
    await notifRef.set({
      ...data,
      'id': notifRef.id,
      'createdAt': DateTime.now(),
      'read': false,
    });
  }

  Stream<List<Map<String, dynamic>>> getDoctorNotifications(String doctorId) {
    return _db
        .collection('doctors')
        .doc(doctorId)
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  Future<void> markDoctorNotificationRead(
    String doctorId,
    String notificationId,
  ) async {
    await _db
        .collection('doctors')
        .doc(doctorId)
        .collection('notifications')
        .doc(notificationId)
        .update({'read': true});
  }
}
