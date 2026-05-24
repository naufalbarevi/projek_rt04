# 🚀 Panduan Lengkap: Cara Run Aplikasi RT Management

## 📋 Ringkasan

Aplikasi ini terdiri dari 2 bagian:
1. **Backend (Next.js)** - API server di port 3000
2. **Mobile (Flutter)** - Aplikasi Android

## ⚙️ Setup Backend (Next.js)

### Langkah 1: Buat Database PostgreSQL

**Cara termudah:**

1. Buka **SQL Shell (psql)** dari Start Menu
2. Login dengan kredensial:
   - Server: `localhost` (tekan Enter)
   - Database: `postgres` (tekan Enter)
   - Port: **5433** (ketik 5433, bukan 5432!)
   - Username: `postgres` (tekan Enter)
   - Password: **postgres** (ketik password Anda)

3. Setelah login, ketik command ini:
   ```sql
   CREATE DATABASE rt_management;
   ```

4. Verifikasi database sudah dibuat:
   ```sql
   \l
   ```
   Anda akan lihat `rt_management` di list.

5. Keluar dari psql:
   ```sql
   \q
   ```

**Alternatif:** Gunakan pgAdmin atau DBeaver untuk buat database secara visual.

### Langkah 2: Install Dependencies

Buka terminal di folder `rt-management-backend`:

```bash
cd rt-management-backend
npm install
```

### Langkah 3: Jalankan Migration

```bash
npm run db:migrate
```

Ini akan membuat semua tabel di database (users, jadwal_ronda, pengumuman, kas, dll).

**Output yang diharapkan:**
```
Applying migration `20260523102210_initial_schema`
The following migration(s) have been applied:

migrations/
  └─ 20260523102210_initial_schema/
    └─ migration.sql

✔ Generated Prisma Client
```

### Langkah 4: Seed Data Test (Optional)

```bash
npm run db:seed
```

Ini akan isi database dengan data test:
- 3 user (1 pengurus, 2 warga)
- 2 jenis kas
- 2 jadwal ronda
- 2 pengumuman
- 2 transaksi kas

**Test credentials:**
- Pengurus: `noRumah=001`, `password=password123`
- Warga 1: `noRumah=002`, `password=password123`
- Warga 2: `noRumah=003`, `password=password123`

### Langkah 5: Jalankan Backend

```bash
npm run dev
```

**Output yang diharapkan:**
```
▲ Next.js 15.1.6
- Local:        http://localhost:3000
- Environments: .env

✓ Starting...
✓ Ready in 2.5s
```

### Langkah 6: Test Backend

Buka browser, kunjungi:

**Test 1 - Health Check:**
```
http://localhost:3000/api/health
```

**Response yang diharapkan:**
```json
{
  "success": true,
  "data": {
    "status": "healthy",
    "database": "connected",
    "version": "1.0.0",
    "timestamp": "2026-05-25T..."
  }
}
```

**Test 2 - API Info:**
```
http://localhost:3000/api/v1
```

**Response yang diharapkan:**
```json
{
  "success": true,
  "data": {
    "version": "v1",
    "message": "RT Management API v1",
    "endpoints": {
      "auth": "/api/v1/auth",
      "users": "/api/v1/users",
      "jadwalRonda": "/api/v1/jadwal-ronda",
      "pengumuman": "/api/v1/pengumuman",
      "kas": "/api/v1/kas"
    }
  }
}
```

✅ **Backend sudah running!**

---

## 📱 Setup Mobile (Flutter)

### Langkah 1: Buka Project di Android Studio

1. Buka **Android Studio**
2. Klik **Open**
3. Pilih folder: `rt_management_mobile`
4. Tunggu Android Studio selesai indexing dan download dependencies

### Langkah 2: Setup Emulator atau Device

**Opsi A - Pakai Emulator:**
1. Klik **Device Manager** di Android Studio
2. Klik **Create Device**
3. Pilih device (misal: Pixel 5)
4. Pilih system image (misal: Android 13 / API 33)
5. Klik **Finish**
6. Start emulator

**Opsi B - Pakai HP Android:**
1. Aktifkan **Developer Options** di HP
2. Aktifkan **USB Debugging**
3. Sambungkan HP ke komputer via USB
4. Izinkan USB debugging di HP

### Langkah 3: Update API Base URL (Jika Perlu)

Buka file: `rt_management_mobile/lib/config/app_config.dart`

```dart
class AppConfig {
  // Untuk emulator, pakai 10.0.2.2
  // Untuk HP fisik, pakai IP komputer (misal: 192.168.1.100)
  static const String apiBaseUrl = 'http://10.0.2.2:3000';
  
  // ...
}
```

**Catatan:**
- **Emulator**: Pakai `http://10.0.2.2:3000` (10.0.2.2 = localhost dari emulator)
- **HP Fisik**: Pakai IP komputer Anda (misal: `http://192.168.1.100:3000`)

Cara cek IP komputer:
```bash
ipconfig
```
Lihat **IPv4 Address** di bagian WiFi/Ethernet.

### Langkah 4: Run Flutter App

1. Pastikan device/emulator sudah terdeteksi (lihat di toolbar atas)
2. Klik tombol **Run** (▶️) atau tekan **Shift + F10**
3. Tunggu build selesai (pertama kali bisa 5-10 menit)

**Output yang diharapkan:**
- App terbuka di emulator/HP
- Menampilkan splash screen dengan logo RT Management

✅ **Mobile app sudah running!**

---

## 🎯 Status Implementasi

### ✅ Yang Sudah Selesai

**Backend:**
- ✅ Next.js project setup
- ✅ Database schema (7 models)
- ✅ Migration ready
- ✅ Seed data
- ✅ Health check endpoint
- ✅ API v1 structure

**Mobile:**
- ✅ Flutter project setup
- ✅ Dependencies installed
- ✅ Android configuration
- ✅ App config
- ✅ Splash screen

### ⏳ Yang Belum Diimplementasi

**Backend:**
- ⏳ Authentication endpoints (login, register)
- ⏳ User management endpoints
- ⏳ Jadwal ronda endpoints
- ⏳ Pengumuman endpoints
- ⏳ Kas endpoints
- ⏳ Push notification service

**Mobile:**
- ⏳ Login screen
- ⏳ Home screen
- ⏳ Jadwal ronda screen
- ⏳ Pengumuman screen
- ⏳ Kas screen
- ⏳ Profile screen
- ⏳ HTTP client dengan JWT
- ⏳ State management
- ⏳ Offline storage

---

## 🔧 Troubleshooting

### Backend Issues

**Error: "database disconnected"**
- PostgreSQL belum running
- Fix: Start PostgreSQL service dari services.msc

**Error: "Port 3000 already in use"**
- Port sudah dipakai aplikasi lain
- Fix: Matikan aplikasi yang pakai port 3000, atau ganti port di Next.js

**Error: "Prisma Client not generated"**
- Prisma Client belum di-generate
- Fix: `npm run db:generate`

**Error: "Migration failed"**
- Database connection error atau schema error
- Fix: Cek DATABASE_URL di `.env`, pastikan database sudah dibuat

### Mobile Issues

**Error: "Gradle build failed"**
- Dependencies belum terinstall atau Android SDK issue
- Fix: `flutter clean && flutter pub get`

**Error: "Unable to connect to API"**
- Backend belum running atau URL salah
- Fix: Pastikan backend running di `http://localhost:3000`, update `apiBaseUrl` di `app_config.dart`

**Error: "Device not detected"**
- Emulator belum start atau USB debugging belum aktif
- Fix: Start emulator atau aktifkan USB debugging di HP

---

## 📊 Cara Lihat Database

Ingin lihat isi database secara visual?

```bash
cd rt-management-backend
npm run db:studio
```

Ini akan buka **Prisma Studio** di browser untuk explore database.

---

## 🎉 Next Steps

Setelah backend dan mobile running:

1. **Test API** dengan Postman atau curl
2. **Lihat database** dengan Prisma Studio
3. **Lanjutkan development**:
   - Implementasi authentication endpoints
   - Implementasi feature endpoints
   - Implementasi mobile screens
   - Integrasi mobile dengan backend

---

## 📚 File Dokumentasi

- `PANDUAN-LENGKAP-RUN-APLIKASI.md` - File ini
- `rt-management-backend/CARA-SETUP-DATABASE.md` - Detail setup database
- `rt-management-backend/RUN-NOW.md` - Quick start backend
- `HOW-TO-RUN-MOBILE-APP.md` - Quick start mobile
- `rt-management-backend/README.md` - Backend overview
- `rt_management_mobile/README.md` - Mobile overview

---

## ⚠️ Catatan Penting

- **PostgreSQL Port**: 5433 (bukan 5432!)
- **Backend Port**: 3000
- **Emulator API URL**: `http://10.0.2.2:3000`
- **HP Fisik API URL**: `http://<IP_KOMPUTER>:3000`
- **Test credentials**: noRumah=001, password=password123

---

**Status:** ✅ Siap untuk development!
**Estimasi waktu setup:** 10-15 menit
