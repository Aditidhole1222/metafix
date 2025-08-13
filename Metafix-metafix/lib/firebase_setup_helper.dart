import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseSetupHelper {
  static final DatabaseReference _db = FirebaseDatabase.instance.ref();

  /// Test Firebase connection and set up initial data
  static Future<void> setupDatabase() async {
    try {
      print('🔧 Setting up Firebase database...');

      // Test connection
      await _db.child('test').set({
        'timestamp': DateTime.now().toIso8601String(),
      });
      print('✅ Firebase connection successful');

      // Clean up test data
      await _db.child('test').remove();

      // Set up sample doctor schedule
      await setupSampleDoctorSchedule();
    } catch (e) {
      print('❌ Firebase setup error: $e');
      rethrow;
    }
  }

  /// Set up sample doctor schedule data
  static Future<void> setupSampleDoctorSchedule() async {
    try {
      // Create a sample doctor ID (you can change this)
      const String sampleDoctorId = 'doctor123';

      // Sample schedule data
      final scheduleData = {
        'Monday': [
          {
            'time': '08:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '09:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '10:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '11:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '12:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '02:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '03:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '04:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '05:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '06:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
        ],
        'Tuesday': [
          {
            'time': '08:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '09:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '10:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '11:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '12:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '02:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '03:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '04:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '05:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '06:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
        ],
        'Wednesday': [
          {
            'time': '08:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '09:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '10:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '11:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '12:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '02:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '03:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '04:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '05:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '06:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
        ],
        'Thursday': [
          {
            'time': '08:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '09:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '10:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '11:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '12:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '02:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '03:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '04:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '05:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '06:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
        ],
        'Friday': [
          {
            'time': '08:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '09:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '10:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '11:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '12:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '02:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '03:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '04:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '05:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '06:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
        ],
        'Saturday': [
          {
            'time': '08:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '09:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '10:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '11:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '12:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '02:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '03:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '04:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '05:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '06:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
        ],
        'Sunday': [
          {
            'time': '08:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '09:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '10:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '11:00 AM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '12:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '02:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '03:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '04:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '05:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
          {
            'time': '06:00 PM',
            'status': 'available',
            'bookedBy': null,
            'bookedUserName': null,
          },
        ],
      };

      // Write the schedule data to Firebase
      await _db.child('schedules/$sampleDoctorId').set(scheduleData);
      print('✅ Sample doctor schedule created for doctor: $sampleDoctorId');
      print(
        '📝 You can use this doctor ID to test the schedule: $sampleDoctorId',
      );
    } catch (e) {
      print('❌ Error setting up sample schedule: $e');
      rethrow;
    }
  }

  /// Test reading schedule data
  static Future<void> testReadSchedule(String doctorId) async {
    try {
      print('🔍 Testing read schedule for doctor: $doctorId');
      final snapshot = await _db.child('schedules/$doctorId').get();

      if (snapshot.exists) {
        print('✅ Schedule data found: ${snapshot.value}');
      } else {
        print('❌ No schedule data found for doctor: $doctorId');
      }
    } catch (e) {
      print('❌ Error reading schedule: $e');
    }
  }

  /// Get the current Firebase database URL
  static String getDatabaseUrl() {
    return FirebaseDatabase.instance.databaseURL ?? 'No URL configured';
  }
}