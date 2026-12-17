# Panduan Konfigurasi Firebase & Rilis Google Play Store – StudyPlan

## 1. Konfigurasi Firebase Authentication & Cloud Firestore (Manual oleh Pemilik Project)
1. Buka **Firebase Console** (`https://console.firebase.google.com`) lalu buat project baru bernama `StudyPlan`.
2. Tambahkan aplikasi Android dengan **Application ID**: `com.studyplan.app`.
3. Unduh `google-services.json` dan simpan di:
   `D:\StudyPlan\android\app\google-services.json`
4. Ambil **SHA-1** & **SHA-256** fingerprint lokal untuk mengaktifkan Google Sign-In:
   ```powershell
   cd D:\StudyPlan\android
   .\gradlew signingReport
   ```
   Masukkan SHA-1 tersebut di Firebase Console > Project Settings > Your Apps > Add Fingerprint.
5. Di Firebase Console > **Authentication** > **Sign-in method**, aktifkan:
   - **Email/Password** (termasuk verifikasi email & reset password)
   - **Google** (pilih support email project)
6. Di Firebase Console > **Firestore Database**, buat database (mode production), lalu deploy aturan keamanan dari file `D:\StudyPlan\firestore.rules`:
   ```powershell
   firebase deploy --only firestore:rules
   ```
   Aturan tersebut memastikan setiap pengguna hanya dapat membaca dan mengubah dokumen di bawah `users/{uid}/...` miliknya sendiri.

## 2. Konfigurasi Release Signing (Wajib Sebelum Upload ke Play Store)
1. Buat keystore produksi (simpan rahasia, jangan pernah commit ke git):
   ```powershell
   keytool -genkey -v -keystore D:\studyplan-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias studyplan
   ```
2. Buat file `D:\StudyPlan\android\key.properties` berisi:
   ```properties
   storePassword=PASSWORD_KEYSTORE_ANDA
   keyPassword=PASSWORD_KEY_ANDA
   keyAlias=studyplan
   storeFile=D:\\studyplan-release.jks
   ```
   File `android/app/build.gradle.kts` sudah dikonfigurasi untuk otomatis membaca `key.properties` saat `flutter build appbundle --release`.

## 3. Perintah Build APK & AAB Produksi
```powershell
cd D:\StudyPlan
flutter pub get
flutter analyze
flutter test
flutter build apk --release
flutter build appbundle --release
```
Output:
- APK: `D:\StudyPlan\build\app\outputs\flutter-apk\app-release.apk`
- AAB (untuk Google Play Console): `D:\StudyPlan\build\app\outputs\bundle\release\app-release.aab`

## 4. Checklist Google Play Console
- **Model Bisnis**: 100% Gratis, Tanpa Iklan, Tanpa Langganan, Tanpa Pembelian Dalam Aplikasi.
- **Privacy Policy**: Tautkan halaman kebijakan privasi (isi tersedia di menu Pengaturan > Kebijakan Privasi).
- **Data Safety**: Deklarasikan pengumpulan Nama, Email, dan data produktivitas pengguna untuk fungsi aplikasi & sinkronisasi akun (terenkripsi in-transit melalui HTTPS/Firebase; tidak dibagikan ke pihak ketiga; mendukung penghapusan akun & data penuh).
- **Content Rating**: Cocok untuk semua umur (Produktivitas & Edukasi).
- **Aset Toko**: Siapkan ikon 512x512, Feature Graphic 1024x500, dan minimal 4 screenshot (Home Dashboard, Academic Planner, Virtual Garden, Inventory).
