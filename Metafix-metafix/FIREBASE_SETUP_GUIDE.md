# Firebase Setup Guide for MetaFix Doctor Scheduling

## 1. Firebase Project Setup

### Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Create a project"
3. Name it "metafix-ortho" or your preferred name
4. Enable Google Analytics (optional)
5. Click "Create project"

### Add Android App
1. In Firebase Console, click the Android icon
2. Package name: `com.example.metafix_ortho`
3. App nickname: "MetaFix Ortho"
4. Download `google-services.json` and place it in `android/app/`
5. Click "Register app"

### Add iOS App (if needed)
1. Click the iOS icon
2. Bundle ID: `com.example.metafixOrtho`
3. Download `GoogleService-Info.plist` and add to iOS project
4. Click "Register app"

## 2. Firebase Services Setup

### Authentication
1. Go to Authentication > Sign-in method
2. Enable Email/Password
3. Enable Google Sign-in
4. Add your domain to authorized domains

### Firestore Database
1. Go to Firestore Database
2. Click "Create database"
3. Start in test mode (for development)
4. Choose a location close to your users

### Realtime Database
1. Go to Realtime Database
2. Click "Create database"
3. Start in test mode (for development)
4. Choose a location close to your users

## 3. Realtime Database Rules

Add these rules to your Realtime Database:

```json
{
  "rules": {
    "schedules": {
      "$doctorId": {
        ".read": "auth != null && (auth.uid == $doctorId || root.child('users').child(auth.uid).child('role').val() == 'admin')",
        ".write": "auth != null && (auth.uid == $doctorId || root.child('users').child(auth.uid).child('role').val() == 'admin')",
        "$dayOfWeek": {
          ".validate": "newData.isArray() && newData.hasChildren()"
        }
      }
    },
    "appointments": {
      "$appointmentId": {
        ".read": "auth != null && (data.child('doctorId').val() == auth.uid || data.child('userId').val() == auth.uid || root.child('users').child(auth.uid).child('role').val() == 'admin')",
        ".write": "auth != null && (data.child('doctorId').val() == auth.uid || data.child('userId').val() == auth.uid || root.child('users').child(auth.uid).child('role').val() == 'admin')",
        ".validate": "newData.hasChildren(['doctorId', 'userId', 'date', 'time', 'status'])"
      }
    },
    "users": {
      "$userId": {
        ".read": "auth != null && (auth.uid == $userId || root.child('users').child(auth.uid).child('role').val() == 'admin')",
        ".write": "auth != null && (auth.uid == $userId || root.child('users').child(auth.uid).child('role').val() == 'admin')"
      }
    }
  }
}
```

## 4. Firestore Database Rules

Add these rules to your Firestore Database:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read, write: if request.auth != null && (request.auth.uid == userId || get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin');
    }
    
    // Doctors collection
    match /doctors/{doctorId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && (request.auth.uid == doctorId || get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin');
      
      // Doctor schedules subcollection
      match /schedules/{scheduleId} {
        allow read, write: if request.auth != null && (request.auth.uid == doctorId || get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin');
      }
      
      // Doctor notifications subcollection
      match /notifications/{notificationId} {
        allow read, write: if request.auth != null && request.auth.uid == doctorId;
      }
    }
    
    // Appointments collection
    match /appointments/{appointmentId} {
      allow read, write: if request.auth != null && (resource.data.doctorId == request.auth.uid || resource.data.userId == request.auth.uid || get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin');
    }
    
    // Products collection
    match /products/{productId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Orders collection
    match /orders/{orderId} {
      allow read, write: if request.auth != null && (resource.data.userId == request.auth.uid || get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin');
    }
    
    // Reports collection
    match /reports/{reportId} {
      allow read, write: if request.auth != null && (resource.data.doctorId == request.auth.uid || resource.data.userId == request.auth.uid || get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin');
    }
  }
}
```

## 5. Data Structure

### Realtime Database Structure
```
{
  "Monday": [
    {
      "time": "08:00 AM",
      "status": "available",
      "bookedBy": null,
      "bookedUserName": null
    },
    {
      "time": "09:00 AM",
      "status": "booked",
      "bookedBy": "user123",
      "bookedUserName": "John Doe"
    }
  ],
  "Tuesday": [
    {
      "time": "08:00 AM",
      "status": "available",
      "bookedBy": null,
      "bookedUserName": null
    },
    {
      "time": "09:00 AM",
      "status": "available",
      "bookedBy": null,
      "bookedUserName": null
    }
  ],
  "Wednesday": [
    {
      "time": "08:00 AM",
      "status": "booked",
      "bookedBy": "user456",
      "bookedUserName": "Jane Smith"
    },
    {
      "time": "09:00 AM",
      "status": "available",
      "bookedBy": null,
      "bookedUserName": null
    }
  ],
  "Thursday": [
    {
      "time": "08:00 AM",
      "status": "available",
      "bookedBy": null,
      "bookedUserName": null
    },
    {
      "time": "09:00 AM",
      "status": "available",
      "bookedBy": null,
      "bookedUserName": null
    }
  ],
  "Friday": [
    {
      "time": "08:00 AM",
      "status": "available",
      "bookedBy": null,
      "bookedUserName": null
    },
    {
      "time": "09:00 AM",
      "status": "booked",
      "bookedBy": "user789",
      "bookedUserName": "Michael Lee"
    }
  ],
  "Saturday": [
    {
      "time": "08:00 AM",
      "status": "available",
      "bookedBy": null,
      "bookedUserName": null
    },
    {
      "time": "09:00 AM",
      "status": "available",
      "bookedBy": null,
      "bookedUserName": null
    }
  ],
  "Sunday": [
    {
      "time": "08:00 AM",
      "status": "available",
      "bookedBy": null,
      "bookedUserName": null
    },
    {
      "time": "09:00 AM",
      "status": "available",
      "bookedBy": null,
      "bookedUserName": null
    }
  ]
}


appointments/
  {appointmentId}/
    {
      "doctorId": "doctor123",
      "userId": "user123", 
      "date": "2024-01-15",
      "time": "09:00 AM",
      "status": "pending",
      "notes": "Patient notes"
    }
```

### Firestore Database Structure
```
users/
  {userId}/
    {
      "id": "user123",
      "name": "John Doe",
      "email": "john@example.com",
      "role": "user", // user, doctor, admin
      "phoneNumber": "+1234567890",
      "createdAt": timestamp,
      "updatedAt": timestamp
    }

doctors/
  {doctorId}/
    {
      "id": "doctor123",
      "name": "Dr. Smith",
      "email": "smith@metafix.com",
      "specialization": "Orthopedics",
      "clinicName": "MetaFix Clinic",
      "clinicAddress": "123 Main St",
      "isApproved": true,
      "isAvailable": true,
      "createdAt": timestamp,
      "updatedAt": timestamp
    }
    schedules/
      current/
        {
          "Monday": [...],
          "Tuesday": [...],
          // ... other days
        }
    notifications/
      {notificationId}/
        {
          "title": "New Appointment",
          "body": "John Doe booked an appointment",
          "type": "booking",
          "createdAt": timestamp,
          "read": false
        }
```

## 6. Flutter Configuration

### Add Dependencies
Make sure these are in your `pubspec.yaml`:

```yaml
dependencies:
  firebase_core: ^2.24.2
  firebase_auth: ^4.15.3
  cloud_firestore: ^4.13.6
  firebase_database: ^10.4.0
  firebase_storage: ^11.5.6
  google_sign_in: ^6.1.6
```

### Initialize Firebase
In your `main.dart`:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MetaFixApp());
}
```

## 7. Testing the Setup

### Test Doctor Schedule
1. Create a doctor account
2. Navigate to the schedule screen
3. You should see an empty schedule grid
4. Tap on time slots to toggle availability
5. Check Firebase Realtime Database to see the data

### Test Appointment Booking
1. Create a user account
2. Browse doctors
3. Book an appointment
4. Check both Realtime Database and Firestore

## 8. Common Issues and Solutions

### Issue: "No host specified in URI file:///"
**Solution**: This is usually caused by missing Firebase configuration. Make sure:
- `google-services.json` is in `android/app/`
- `GoogleService-Info.plist` is in iOS project
- Firebase is properly initialized

### Issue: Permission denied
**Solution**: Check your Firebase rules and make sure:
- User is authenticated
- User has proper role permissions
- Rules are properly configured

### Issue: Infinite loop in rendering
**Solution**: This was fixed in the code by:
- Simplifying the layout structure
- Adding proper error handling
- Using proper state management

### Issue: Schedule not loading
**Solution**: 
1. Check Firebase connection
2. Verify Realtime Database rules
3. Check console for errors
4. Ensure doctor ID is correct

## 9. Production Considerations

### Security
1. Change rules from "test mode" to production
2. Add proper authentication checks
3. Implement rate limiting
4. Add data validation

### Performance
1. Use proper indexing
2. Implement pagination for large datasets
3. Cache frequently accessed data
4. Optimize queries

### Monitoring
1. Set up Firebase Analytics
2. Monitor database usage
3. Set up alerts for errors
4. Track user engagement

## 10. Next Steps

1. Test all features thoroughly
2. Add error handling for edge cases
3. Implement offline support
4. Add push notifications
5. Set up automated testing
6. Deploy to production

This setup should resolve the infinite loop issue and provide a working doctor scheduling system connected to Firebase. 