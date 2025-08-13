# Firebase Scheduling Troubleshooting Guide

## Issues Identified

### 1. Package Name Mismatch
**Problem**: The `google-services.json` file has package name `com.metafix.app` but your app uses `com.example.metafix_ortho`.

**Solution**: 
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project "metafix-2"
3. Go to Project Settings > General
4. In the "Your apps" section, click "Add app" > Android
5. Use package name: `com.example.metafix_ortho`
6. Download the new `google-services.json`
7. Replace the existing file in `android/app/`

### 2. Firebase Realtime Database Rules
**Problem**: The database might not have proper rules set up.

**Solution**: Add these rules to your Realtime Database:

```json
{
  "rules": {
    "schedules": {
      "$doctorId": {
        ".read": "auth != null",
        ".write": "auth != null && auth.uid == $doctorId",
        "$dayOfWeek": {
          ".validate": "newData.isArray()"
        }
      }
    },
    "appointments": {
      "$appointmentId": {
        ".read": "auth != null",
        ".write": "auth != null",
        ".validate": "newData.hasChildren(['doctorId', 'userId', 'date', 'time', 'status'])"
      }
    },
    "users": {
      "$userId": {
        ".read": "auth != null && (auth.uid == $userId)",
        ".write": "auth != null && auth.uid == $userId"
      }
    }
  }
}
```

### 3. Missing Firebase Services
**Problem**: Some Firebase services might not be enabled.

**Solution**: Enable these services in Firebase Console:
1. **Authentication**: Go to Authentication > Sign-in method
   - Enable Email/Password
   - Enable Google Sign-in
2. **Realtime Database**: Go to Realtime Database
   - Create database if not exists
   - Start in test mode for development
3. **Firestore**: Go to Firestore Database
   - Create database if not exists
   - Start in test mode for development

## Testing Steps

### Step 1: Test Firebase Connection
1. Add this route to your `main.dart`:
```dart
'/firebase-test': (context) => const FirebaseTestScreen(),
```

2. Run the app and navigate to `/firebase-test`
3. Check if all Firebase services are connected

### Step 2: Test Doctor Schedule
1. Create a doctor account
2. Navigate to the schedule screen
3. Check console for errors
4. Try toggling time slots

### Step 3: Check Firebase Console
1. Go to Firebase Console > Realtime Database
2. Check if data is being written when you toggle slots
3. Look for any permission errors

## Common Error Messages and Solutions

### "No host specified in URI file:///"
**Cause**: Missing or incorrect Firebase configuration
**Solution**: 
1. Ensure `google-services.json` is in `android/app/`
2. Verify package name matches
3. Check Firebase initialization in `main.dart`

### "Permission denied"
**Cause**: Firebase security rules blocking access
**Solution**:
1. Check Realtime Database rules
2. Ensure user is authenticated
3. Verify user has proper permissions

### "Invalid argument(s): No host specified in URI file:///"
**Cause**: Firebase project configuration issue
**Solution**:
1. Regenerate `google-services.json` with correct package name
2. Check Firebase project settings
3. Verify API keys are correct

## Debugging Steps

### 1. Check Firebase Initialization
Add this to your `main.dart`:
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    print('✅ Firebase initialized successfully');
  } catch (e) {
    print('❌ Firebase initialization failed: $e');
  }
  runApp(const MetaFixApp());
}
```

### 2. Test Realtime Database Connection
Add this to your doctor schedule screen:
```dart
void _testRealtimeDb() async {
  try {
    final database = FirebaseDatabase.instance;
    final ref = database.ref();
    await ref.child('test').set({'test': 'value'});
    print('✅ Realtime Database write successful');
    
    final snapshot = await ref.child('test').get();
    print('✅ Realtime Database read successful: ${snapshot.value}');
    
    await ref.child('test').remove();
  } catch (e) {
    print('❌ Realtime Database error: $e');
  }
}
```

### 3. Check Authentication
Add this to test authentication:
```dart
void _testAuth() async {
  try {
    final auth = FirebaseAuth.instance;
    print('✅ Firebase Auth initialized');
    
    // Test anonymous sign-in
    final userCredential = await auth.signInAnonymously();
    print('✅ Anonymous sign-in successful: ${userCredential.user?.uid}');
  } catch (e) {
    print('❌ Firebase Auth error: $e');
  }
}
```

## Quick Fix Checklist

- [ ] Update `google-services.json` with correct package name
- [ ] Enable Firebase Authentication
- [ ] Enable Realtime Database
- [ ] Set up proper security rules
- [ ] Test Firebase connection
- [ ] Test doctor schedule functionality
- [ ] Check console for errors
- [ ] Verify data is being written to Firebase

## Firebase Project Configuration

### Required Services:
1. **Authentication**: For user login/signup
2. **Realtime Database**: For doctor schedules and appointments
3. **Firestore**: For user profiles and doctor information

### Security Rules:
Make sure your rules allow:
- Authenticated users to read/write their own data
- Doctors to manage their schedules
- Users to book appointments
- Admins to access all data

### Data Structure:
Ensure your Firebase data follows this structure:
```
schedules/
  {doctorId}/
    Monday/
      [
        {
          "time": "08:00 AM",
          "status": "available"
        }
      ]
```

## Next Steps After Fixing

1. **Test the scheduling feature**:
   - Create a doctor account
   - Navigate to schedule screen
   - Toggle time slots
   - Check Firebase Console for data

2. **Test appointment booking**:
   - Create a user account
   - Browse doctors
   - Book an appointment
   - Verify data in Firebase

3. **Monitor for errors**:
   - Check console logs
   - Monitor Firebase Console
   - Test on different devices

## Support

If you're still having issues:
1. Run the Firebase test screen
2. Check the console output
3. Verify Firebase project settings
4. Ensure all dependencies are up to date
5. Try cleaning and rebuilding the project

The main issue is likely the package name mismatch in the Firebase configuration. Fix that first, then test the scheduling functionality. 