import 'package:cloud_firestore/cloud_firestore.dart';

class Doctor {
  final String id;
  final String name;
  final String email;
  final String? photoUrl;
  final String? bio;
  final String? specialization;
  final String? clinicName;
  final String? clinicAddress;
  final double? latitude;
  final double? longitude;
  final String? phoneNumber;
  final String? passkey;
  final bool isApproved;
  final bool isAvailable;
  final Map<String, List<String>> availability; // day -> [startTime, endTime]
  final List<String> appointments;
  final List<String> patients;
  final List<String> reports;
  final DateTime createdAt;
  final DateTime updatedAt;

  Doctor({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    this.bio,
    this.specialization,
    this.clinicName,
    this.clinicAddress,
    this.latitude,
    this.longitude,
    this.phoneNumber,
    this.passkey,
    this.isApproved = false,
    this.isAvailable = true,
    this.availability = const {},
    this.appointments = const [],
    this.patients = const [],
    this.reports = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory Doctor.fromMap(Map<String, dynamic> map) {
    return Doctor(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      photoUrl: map['photoUrl']?.toString(),
      bio: map['bio']?.toString(),
      specialization: map['specialization']?.toString(),
      clinicName: map['clinicName']?.toString(),
      clinicAddress: map['clinicAddress']?.toString(),
      latitude: _parseDouble(map['latitude']),
      longitude: _parseDouble(map['longitude']),
      phoneNumber: map['phoneNumber']?.toString(),
      passkey: map['passkey']?.toString(),
      isApproved: _parseBool(map['isApproved']) ?? false,
      isAvailable: _parseBool(map['isAvailable']) ?? true,
      availability: _parseAvailability(map['availability']),
      appointments: _parseStringList(map['appointments']),
      patients: _parseStringList(map['patients']),
      reports: _parseStringList(map['reports']),
      createdAt: _parseDateTime(map['createdAt']),
      updatedAt: _parseDateTime(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'bio': bio,
      'specialization': specialization,
      'clinicName': clinicName,
      'clinicAddress': clinicAddress,
      'latitude': latitude,
      'longitude': longitude,
      'phoneNumber': phoneNumber,
      'passkey': passkey,
      'isApproved': isApproved,
      'isAvailable': isAvailable,
      'availability': availability,
      'appointments': appointments,
      'patients': patients,
      'reports': reports,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  Doctor copyWith({
    String? id,
    String? name,
    String? email,
    String? photoUrl,
    String? bio,
    String? specialization,
    String? clinicName,
    String? clinicAddress,
    double? latitude,
    double? longitude,
    String? phoneNumber,
    String? passkey,
    bool? isApproved,
    bool? isAvailable,
    Map<String, List<String>>? availability,
    List<String>? appointments,
    List<String>? patients,
    List<String>? reports,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Doctor(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      bio: bio ?? this.bio,
      specialization: specialization ?? this.specialization,
      clinicName: clinicName ?? this.clinicName,
      clinicAddress: clinicAddress ?? this.clinicAddress,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      passkey: passkey ?? this.passkey,
      isApproved: isApproved ?? this.isApproved,
      isAvailable: isAvailable ?? this.isAvailable,
      availability: availability ?? this.availability,
      appointments: appointments ?? this.appointments,
      patients: patients ?? this.patients,
      reports: reports ?? this.reports,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Helper method to safely parse boolean values from various types
  static bool? _parseBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is String) {
      final lowerValue = value.toLowerCase();
      return lowerValue == 'true' || lowerValue == '1';
    }
    if (value is int) {
      return value == 1;
    }
    if (value is double) {
      return value == 1.0;
    }
    return null;
  }

  /// Helper method to safely parse double values
  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value);
    }
    return null;
  }

  /// Helper method to safely parse DateTime values
  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is Timestamp) return value.toDate();
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    return DateTime.now();
  }

  /// Helper method to safely parse string lists
  static List<String> _parseStringList(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.map((item) => item?.toString() ?? '').toList();
    }
    return [];
  }

  /// Helper method to safely parse availability map
  static Map<String, List<String>> _parseAvailability(dynamic value) {
    if (value == null) return {};
    if (value is Map) {
      final result = <String, List<String>>{};
      value.forEach((key, value) {
        if (key is String && value is List) {
          result[key] = value.map((item) => item?.toString() ?? '').toList();
        }
      });
      return result;
    }
    return {};
  }
}

// Slot status enum
enum SlotStatus { available, unavailable, booked }

class Slot {
  final String time;
  final SlotStatus status;
  final String? bookedBy;
  final String? bookedUserName;

  Slot({
    required this.time,
    this.status = SlotStatus.unavailable,
    this.bookedBy,
    this.bookedUserName,
  });

  factory Slot.fromMap(Map<String, dynamic> map) {
    return Slot(
      time: map['time']?.toString() ?? '',
      status: SlotStatus.values.firstWhere(
        (e) => e.toString() == 'SlotStatus.${map['status']}',
        orElse: () => SlotStatus.unavailable,
      ),
      bookedBy: map['bookedBy']?.toString(),
      bookedUserName: map['bookedUserName']?.toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'time': time,
      'status': status.toString().split('.').last,
      'bookedBy': bookedBy,
      'bookedUserName': bookedUserName,
    };
  }
}

class DoctorSchedule {
  final String doctorId;
  final Map<String, List<Slot>> weekSlots; // day -> slots

  DoctorSchedule({required this.doctorId, required this.weekSlots});

  factory DoctorSchedule.fromMap(String doctorId, Map<String, dynamic> map) {
    final weekSlots = <String, List<Slot>>{};
    map.forEach((day, slotsList) {
      if (slotsList is List) {
        weekSlots[day] = slotsList
            .map((slotMap) => Slot.fromMap(Map<String, dynamic>.from(slotMap)))
            .toList();
      }
    });
    return DoctorSchedule(doctorId: doctorId, weekSlots: weekSlots);
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{};
    weekSlots.forEach((day, slots) {
      map[day] = slots.map((slot) => slot.toMap()).toList();
    });
    return map;
  }
}
