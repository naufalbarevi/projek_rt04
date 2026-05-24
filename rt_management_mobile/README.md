# RT Management Mobile Application

A Flutter-based mobile application for Indonesian RT (Rukun Tetangga) neighborhood association management. This app provides offline-first functionality for managing patrol schedules, announcements, and cash transactions.

## Features

- **Offline-First Architecture**: Works without internet connectivity, syncs when online
- **User Authentication**: Secure JWT-based authentication with role-based access control
- **Patrol Schedule Management**: View and confirm patrol duty assignments
- **Announcements**: View community announcements with push notifications
- **Cash Transaction Tracking**: View payment history and dues
- **Push Notifications**: Real-time updates via Firebase Cloud Messaging
- **Role-Based Access**: Different features for residents (warga) and administrators (pengurus)

## Technology Stack

- **Framework**: Flutter 3.x
- **State Management**: Riverpod
- **HTTP Client**: Dio with interceptors
- **Local Storage**: Hive (offline-first caching)
- **Secure Storage**: flutter_secure_storage (JWT tokens)
- **Push Notifications**: Firebase Cloud Messaging
- **Connectivity**: connectivity_plus

## Prerequisites

Before you begin, ensure you have the following installed:

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (3.0 or higher)
- [Android Studio](https://developer.android.com/studio) or [VS Code](https://code.visualstudio.com/)
- Android SDK (API level 23 or higher)
- Java Development Kit (JDK) 11 or higher

## Project Structure

```
lib/
├── config/          # App configuration (API URLs, constants)
├── models/          # Data models (User, JadwalRonda, Pengumuman, etc.)
├── providers/       # Riverpod state providers
├── repositories/    # Data repositories (API + local cache)
├── screens/         # UI screens
├── services/        # Services (HTTP client, auth, notifications, sync)
└── main.dart        # App entry point
```

## Setup Instructions

### 1. Clone and Install Dependencies

```bash
# Navigate to the project directory
cd rt_management_mobile

# Install Flutter dependencies
flutter pub get
```

### 2. Configure Backend API URL

Edit `lib/config/app_config.dart` and update the API base URL:

```dart
static const String API_BASE_URL = 'http://your-backend-url:3000';
```

For local development:
- **Android Emulator**: Use `http://10.0.2.2:3000`
- **Physical Device**: Use your computer's local IP (e.g., `http://192.168.1.100:3000`)
- **Production**: Use your deployed backend URL

### 3. Firebase Setup (for Push Notifications)

1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
2. Add an Android app to your Firebase project
3. Download `google-services.json`
4. Place it in `android/app/google-services.json`
5. Update `android/build.gradle.kts` to include Firebase plugin:

```kotlin
// In android/build.gradle.kts
dependencies {
    classpath("com.google.gms:google-services:4.4.0")
}
```

6. Update `android/app/build.gradle.kts`:

```kotlin
plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")  // Add this line
}
```

7. Uncomment Firebase initialization in `lib/main.dart`:

```dart
// Uncomment this line:
await Firebase.initializeApp();
```

### 4. Android Configuration

The Android configuration is already set up with:
- **Package Name**: `com.rt.management.rt_management_mobile`
- **Min SDK**: 23 (Android 6.0)
- **Permissions**: Internet, Network State, Push Notifications

### 5. Run the Application

#### Using Android Emulator

```bash
# Start an Android emulator
flutter emulators --launch <emulator_id>

# Run the app
flutter run
```

#### Using Physical Device

1. Enable Developer Options on your Android device
2. Enable USB Debugging
3. Connect device via USB
4. Run:

```bash
flutter run
```

### 6. Build APK for Distribution

```bash
# Build debug APK
flutter build apk --debug

# Build release APK (for production)
flutter build apk --release

# APK will be located at:
# build/app/outputs/flutter-apk/app-release.apk
```

## Development Workflow

### Running Tests

```bash
# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage
```

### Code Generation

This project uses code generation for Riverpod providers and JSON serialization:

```bash
# Run code generation once
flutter pub run build_runner build

# Watch for changes and regenerate automatically
flutter pub run build_runner watch

# Clean and rebuild
flutter pub run build_runner build --delete-conflicting-outputs
```

### Linting

```bash
# Analyze code for issues
flutter analyze

# Format code
flutter format lib/
```

## Configuration

### Environment-Specific Configuration

For different environments (development, staging, production), update `lib/config/app_config.dart`:

```dart
// Development
static const String API_BASE_URL = 'http://10.0.2.2:3000';
static const bool IS_DEBUG = true;

// Production
static const String API_BASE_URL = 'https://api.yourapp.com';
static const bool IS_DEBUG = false;
```

### Secure Storage

JWT tokens are stored securely using `flutter_secure_storage`. No additional configuration needed.

### Local Cache

Hive is used for offline caching. Cache boxes are automatically initialized in `main.dart`.

## Backend Integration

This mobile app connects to the RT Management Backend API. Ensure the backend is running and accessible:

1. Backend should be running at the configured `API_BASE_URL`
2. API endpoints should be available at `/api/v1/*`
3. Backend should support JWT authentication
4. Backend should have Firebase Admin SDK configured for push notifications

See the backend repository for setup instructions: `../rt-management-backend/`

## Troubleshooting

### Common Issues

**1. Dependencies conflict**
```bash
flutter pub get
# If issues persist:
flutter clean
flutter pub get
```

**2. Android build fails**
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

**3. Cannot connect to backend**
- Check API_BASE_URL in `app_config.dart`
- For emulator, use `10.0.2.2` instead of `localhost`
- For physical device, ensure device and computer are on same network
- Check backend is running and accessible

**4. Firebase not working**
- Ensure `google-services.json` is in `android/app/`
- Verify Firebase plugin is added to gradle files
- Check Firebase project configuration in Firebase Console

**5. Hive initialization error**
```dart
// Ensure Hive is initialized before opening boxes
await Hive.initFlutter();
await Hive.openBox('box_name');
```

## Features Roadmap

### Phase 1 (Current)
- [x] Project setup and dependencies
- [x] Folder structure
- [x] Configuration files
- [ ] Authentication screens
- [ ] HTTP client with JWT interceptor

### Phase 2
- [ ] Data models
- [ ] Repositories with caching
- [ ] Patrol schedule screens
- [ ] Announcement screens

### Phase 3
- [ ] Cash transaction screens
- [ ] User management (admin only)
- [ ] Offline sync engine
- [ ] Push notifications

### Phase 4
- [ ] Testing and bug fixes
- [ ] Performance optimization
- [ ] Production deployment

## Contributing

This is a private project for RT community management. For questions or issues, contact the development team.

## License

Proprietary - All rights reserved

## Support

For technical support or questions:
- Check the troubleshooting section above
- Review the backend API documentation
- Contact the development team

---

**Version**: 1.0.0  
**Last Updated**: 2026-05-25  
**Minimum Flutter Version**: 3.0.0  
**Target Android Version**: API 23+ (Android 6.0+)
