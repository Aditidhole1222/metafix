import 'package:cloud_firestore/cloud_firestore.dart';

class User {
  final String id;
  final String name;
  final String email;
  final String? photoUrl;
  final String? bio;
  final String? sex;
  final int? age;
  final String? city;
  final double? latitude;
  final double? longitude;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> appointments;
  final List<String> orders;
  final List<String> reports;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    this.bio,
    this.sex,
    this.age,
    this.city,
    this.latitude,
    this.longitude,
    required this.createdAt,
    required this.updatedAt,
    this.appointments = const [],
    this.orders = const [],
    this.reports = const [],
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      photoUrl: map['photoUrl']?.toString(),
      bio: map['bio']?.toString(),
      sex: map['sex']?.toString(),
      age: _parseInt(map['age']),
      city: map['city']?.toString(),
      latitude: _parseDouble(map['latitude']),
      longitude: _parseDouble(map['longitude']),
      createdAt: _parseDateTime(map['createdAt']),
      updatedAt: _parseDateTime(map['updatedAt']),
      appointments: _parseStringList(map['appointments']),
      orders: _parseStringList(map['orders']),
      reports: _parseStringList(map['reports']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'bio': bio,
      'sex': sex,
      'age': age,
      'city': city,
      'latitude': latitude,
      'longitude': longitude,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'appointments': appointments,
      'orders': orders,
      'reports': reports,
    };
  }

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? photoUrl,
    String? bio,
    String? sex,
    int? age,
    String? city,
    double? latitude,
    double? longitude,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? appointments,
    List<String>? orders,
    List<String>? reports,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      bio: bio ?? this.bio,
      sex: sex ?? this.sex,
      age: age ?? this.age,
      city: city ?? this.city,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      appointments: appointments ?? this.appointments,
      orders: orders ?? this.orders,
      reports: reports ?? this.reports,
    );
  }

  /// Helper method to safely parse integer values
  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      return int.tryParse(value);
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
}
