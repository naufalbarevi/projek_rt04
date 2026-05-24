# 🚀 Cara Run Mobile App Flutter di Android Studio

Panduan lengkap untuk menjalankan RT Management Mobile App di Android Studio.

## ✅ Yang Sudah Dibuat

- ✅ Flutter project lengkap (`rt_management_mobile/`)
- ✅ Semua dependencies terinstall
- ✅ Android configuration siap
- ✅ Project structure terorganisir
- ✅ Splash screen sudah ada

## 📋 Prerequisites

Pastikan sudah terinstall:
- ✅ Flutter SDK (3.0+)
- ✅ Android Studio
- ✅ Android SDK (API 23+)
- ✅ Java JDK 11+

## 🎯 Langkah-Langkah Run di Android Studio

### Step 1: Buka Project di Android Studio

1. Buka Android Studio
2. Klik **File** → **Open**
3. Pilih folder **`rt_management_mobile`**
4. Klik **OK**
5. Tunggu Android Studio load project (1-2 menit)

### Step 2: Install Flutter Dependencies

Di terminal Android Studio (bagian bawah), jalankan:

```bash
flutter pub get
```

Tunggu sampai selesai download dependencies.

### Step 3: Setup Android Emulator

#### Opsi A: Buat Emulator Baru

1. Klik icon **Device Manager** (di toolbar atas)
2. Klik **Create Device**
3. Pilih **Phone** → **Pixel 5** (atau device lain)
4. Klik **Next**
5. Pilih **System Image**: **API 33** (Android 13) atau lebih tinggi
6. Download jika belum ada
7. Klik **Next** → **Finish**

#### Opsi B: Pakai Physical Device

1. Aktifkan **Developer Options** di HP Android
2. Aktifkan **USB Debugging**
3. Sambungkan HP ke komputer via USB
4. Izinkan USB debugging di HP

### Step 4: Pilih Device

Di toolbar atas Android Studio:
- Klik dropdown device
- Pilih emulator atau physical device yang sudah siap

### Step 5: Configure Backend URL

Buka file `lib/config/app_config.dart` dan update:

```dart
// Untuk Android Emulator
static const String API_BASE_URL = 'http://10.0.2.2:3000';

// Untuk Physical Device (ganti dengan IP komputer Anda)
static const String API_BASE_URL = 'http://192.168.1.100:3000';
```

**Cara cek IP komputer:**
```bash
# Windows
ipconfig

# Mac/Linux
ifconfig
```

Cari IP address di network yang sama dengan HP (biasanya 192.168.x.x).

### Step 6: Start Backend Server

**PENTING:** Backend harus running sebelum test mobile app!

Buka terminal baru, jalankan:

```bash
cd rt-management-backend
npm run dev
```

Pastikan backend running di `http://localhost:3000`

### Step 7: Run Mobile App

Di Android Studio:

1. **Klik tombol Run** (▶️ hijau) di toolbar atas
2. Atau tekan **Shift + F10**
3. Atau di terminal: `flutter run`

Tunggu proses build (pertama kali bisa 2-5 menit).

### Step 8: Test App

Setelah app terbuka di emulator/device:

1. **Splash Screen** akan muncul dengan:
   - Logo RT Management
   - Loading indicator
   - Version number

2. **Login Screen** (jika sudah dibuat):
   - Username: `001` (house number)
   - Password: `password123`

## 🔧 Troubleshooting

### Error: "Flutter SDK not found"

**Fix:**
1. File → Settings → Languages & Frameworks → Flutter
2. Set Flutter SDK path (misalnya: `C:\flutter`)
3. Klik Apply → OK

### Error: "Gradle build failed"

**Fix:**
```bash
cd rt_management_mobile/android
./gradlew clean
cd ../..
flutter clean
flutter pub get
flutter run
```

### Error: "Cannot connect to backend"

**Fix:**
1. Pastikan backend running: `http://localhost:3000/api/health`
2. Untuk emulator, gunakan `10.0.2.2` bukan `localhost`
3. Untuk physical device, pastikan HP dan komputer di network yang sama
4. Check firewall tidak block port 3000

### Error: "Device not found"

**Fix:**
- Untuk emulator: Start emulator dari Device Manager
- Untuk physical device: 
  - Check USB debugging enabled
  - Coba cabut-pasang USB
  - Izinkan USB debugging di HP

### Error: "Dependencies conflict"

**Fix:**
```bash
flutter clean
flutter pub get
```

### Build terlalu lama

**Normal!** Build pertama kali bisa 2-5 menit. Build selanjutnya lebih cepat (30 detik - 1 menit).

## 🎨 Hot Reload & Hot Restart

Setelah app running:

- **Hot Reload** (r): Update UI tanpa restart app
- **Hot Restart** (R): Restart app dengan state baru
- **Stop** (q): Stop app

Di Android Studio:
- Hot Reload: ⚡ icon atau Ctrl+\
- Hot Restart: 🔄 icon atau Ctrl+Shift+\

## 📱 Build APK untuk Install di HP

Jika mau install APK di HP tanpa Android Studio:

```bash
cd rt_management_mobile
flutter build apk --release
```

APK akan ada di:
```
build/app/outputs/flutter-apk/app-release.apk
```

Copy APK ke HP dan install.

## 🔍 Debug Mode

Untuk lihat logs dan debug:

1. **Android Studio**: Buka tab **Run** atau **Logcat** di bawah
2. **Terminal**: Logs akan muncul otomatis saat `flutter run`
3. **Flutter DevTools**: Jalankan `flutter pub global activate devtools` lalu `flutter pub global run devtools`

## 📊 Struktur Project

```
rt_management_mobile/
├── lib/
│   ├── config/       # Configuration (API URL, constants)
│   ├── models/       # Data models (User, JadwalRonda, dll)
│   ├── providers/    # State management (Riverpod)
│   ├── repositories/ # Data access (API + cache)
│   ├── screens/      # UI screens
│   ├── services/     # Services (HTTP, auth, sync)
│   └── main.dart     # App entry point
├── android/          # Android configuration
├── test/             # Unit tests
└── pubspec.yaml      # Dependencies
```

## 🎯 Next Steps

Setelah app running:

1. **Test splash screen** - Pastikan muncul dengan benar
2. **Connect ke backend** - Update API_BASE_URL
3. **Test login** (jika sudah dibuat) - Pakai credentials test
4. **Explore features** - Lihat screens yang sudah dibuat

## 📚 Resources

- [Flutter Docs](https://flutter.dev/docs)
- [Android Studio Guide](https://developer.android.com/studio/intro)
- [Riverpod Docs](https://riverpod.dev)
- Project README: `rt_management_mobile/README.md`
- Quick Start: `rt_management_mobile/QUICK_START.md`

## 🆘 Butuh Bantuan?

Jika ada error atau masalah:

1. Check error message di terminal/logcat
2. Lihat troubleshooting di atas
3. Check `rt_management_mobile/README.md` untuk detail lebih lengkap
4. Tanya saya untuk bantuan spesifik

---

**Status:** ✅ Mobile app ready to run!  
**Platform:** Android (API 23+)  
**Framework:** Flutter 3.35.5  
**Package:** com.rt.management.rt_management_mobile
