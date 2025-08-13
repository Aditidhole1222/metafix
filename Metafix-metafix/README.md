# MetaFix Ortho

MetaFix Ortho is a Flutter application designed for managing and streamlining orthopaedic clinic operations, including user, doctor, and admin roles. It leverages Firebase for authentication, data storage, and other backend services.

## Features
- User, Doctor, and Admin dashboards
- Appointment booking and management
- Doctor registration and profile management
- Product shop and order management
- Google Sign-In and Email/Password authentication
- PDF generation and QR code support
- Location and map integration

## Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (version 3.7.2 or higher recommended)
- [Dart SDK](https://dart.dev/get-dart) (comes with Flutter)
- [Android Studio](https://developer.android.com/studio) or [Xcode](https://developer.apple.com/xcode/) for mobile development
- A Firebase project (for backend services)

## Getting Started

### 1. Clone the Repository
```sh
git clone <repo-url>
cd metafix_ortho
```

### 2. Install Dependencies
```sh
flutter pub get
```

### 3. Firebase Setup
This project uses Firebase for authentication, Firestore, storage, and more. You must set up your own Firebase project to run the app with full functionality.

#### a. Create a Firebase Project
- Go to [Firebase Console](https://console.firebase.google.com/)
- Create a new project

#### b. Add Android and iOS Apps
- Register your Android and iOS apps in the Firebase console
- Download the `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) files
- Place `google-services.json` in `android/app/`
- Place `GoogleService-Info.plist` in `ios/Runner/`

#### c. Generate `firebase_options.dart`
This project uses the [FlutterFire CLI](https://firebase.flutter.dev/docs/cli/) to generate `lib/firebase_options.dart`.
If you change Firebase projects, run:
```sh
flutter pub global activate flutterfire_cli
flutterfire configure
```
This will update `lib/firebase_options.dart` with your Firebase project settings.

### 4. Run the App
- For Android:
  ```sh
  flutter run -d android
  ```
- For iOS:
  ```sh
  flutter run -d ios
  ```
- For Web:
  ```sh
  flutter run -d chrome
  ```

## Usage
- Register or log in as a user, doctor, or admin
- Explore the dashboard and features based on your role

## Common Commands
- Run tests:
  ```sh
  flutter test
  ```
- Analyze code:
  ```sh
  flutter analyze
  ```
- Build APK:
  ```sh
  flutter build apk
  ```

## Troubleshooting
- If you encounter issues with Firebase, ensure your configuration files are correct and match your Firebase project.
- For more help, see the [Flutter documentation](https://docs.flutter.dev/) and [Firebase documentation](https://firebase.google.com/docs/).

## Contributing
Pull requests are welcome! For major changes, please open an issue first to discuss what you would like to change.

## License
This project is licensed under the terms of the LICENSE file in this repo.
