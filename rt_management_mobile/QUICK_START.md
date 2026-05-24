# Quick Start Guide - RT Management Mobile

Get the RT Management Mobile app running in 5 minutes!

## Prerequisites

- Flutter SDK installed
- Android Studio or VS Code
- Android device or emulator

## Quick Setup

### 1. Install Dependencies (1 minute)

```bash
cd rt_management_mobile
flutter pub get
```

### 2. Configure Backend URL (30 seconds)

Edit `lib/config/app_config.dart`:

```dart
// For Android Emulator
static const String API_BASE_URL = 'http://10.0.2.2:3000';

// For Physical Device (use your computer's IP)
static const String API_BASE_URL = 'http://192.168.1.100:3000';
```

### 3. Start Backend Server (if not running)

```bash
cd ../rt-management-backend
npm run dev
```

### 4. Run the App (1 minute)

```bash
# Start emulator (if not running)
flutter emulators --launch <emulator_id>

# Run app
flutter run
```

That's it! The app should now be running.

## Testing the App

### Default Test Credentials

Once the backend is seeded with test data, you can login with:

**Admin Account:**
- Username: `001` (house number)
- Password: `password123`
- Role: Pengurus (Administrator)

**Resident Account:**
- Username: `002` (house number)
- Password: `password123`
- Role: Warga (Resident)

### Features to Test

1. **Login**: Use test credentials above
2. **View Announcements**: See community announcements
3. **View Patrol Schedule**: Check assigned patrol duties
4. **View Cash Transactions**: See payment history
5. **Offline Mode**: Turn off WiFi/data and verify app still works

## Common Issues

### Cannot connect to backend

**Problem**: App shows connection error

**Solution**:
1. Check backend is running: `http://localhost:3000/api/health`
2. For emulator, use `10.0.2.2` instead of `localhost`
3. For physical device, ensure device and computer are on same network
4. Check firewall isn't blocking port 3000

### Dependencies error

**Problem**: `flutter pub get` fails

**Solution**:
```bash
flutter clean
flutter pub get
```

### Build fails

**Problem**: Android build fails

**Solution**:
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

## Next Steps

### Enable Firebase (Optional)

For push notifications:

1. Create Firebase project
2. Download `google-services.json`
3. Place in `android/app/`
4. Uncomment Firebase initialization in `main.dart`

See full setup in [README.md](README.md#3-firebase-setup-for-push-notifications)

### Development Workflow

1. **Make changes** to code
2. **Hot reload**: Press `r` in terminal or save file
3. **Hot restart**: Press `R` for full restart
4. **Run tests**: `flutter test`

### Project Structure

```
lib/
├── config/       # Configuration (API URL, constants)
├── models/       # Data models
├── providers/    # State management (Riverpod)
├── repositories/ # Data access (API + cache)
├── screens/      # UI screens
├── services/     # Services (HTTP, auth, sync)
└── main.dart     # App entry point
```

### Building for Production

```bash
# Build release APK
flutter build apk --release

# APK location:
# build/app/outputs/flutter-apk/app-release.apk
```

## Resources

- [Full README](README.md) - Complete documentation
- [Flutter Docs](https://flutter.dev/docs) - Flutter documentation
- [Riverpod Docs](https://riverpod.dev) - State management
- [Dio Docs](https://pub.dev/packages/dio) - HTTP client

## Support

For issues or questions:
1. Check [README.md](README.md) troubleshooting section
2. Review backend API documentation
3. Contact development team

---

**Happy Coding!** 🚀
