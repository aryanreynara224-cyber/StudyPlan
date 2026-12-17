# StudyPlan – Asisten Mahasiswa

> **"Study Smart. Grow Your Garden."**

Aplikasi produktivitas Android berbasis Flutter dengan konsep *Modern Nature Productivity* yang memadukan manajemen jadwal, tugas, catatan belajar, kalender akademik, target belajar, dan kebun virtual real-time (gamifikasi bebas iklan, 100% gratis selamanya).

## Fitur Utama
- **Autentikasi & Isolasi Multi-User (`users/{uid}`)**: Login/registrasi email pribadi bebas (Gmail, Yahoo, Outlook, dll.) & Google Sign-In via Firebase Authentication, serta dukungan offline SQLite terisolasi per `uid`.
- **Home Dashboard**: Ringkasan harian real-time (*Due Today*, *Aktif*, *Selesai*), XP & Level, Daily Streak, deadline terdekat, jadwal hari ini, ringkasan kebun, dan kutipan motivasi.
- **Academic Planner (Schedule)**: Timeline per jam dan tampilan mingguan dengan status kehadiran per tanggal.
- **Task Management & Random Rewards**: Checklist sub-tugas, filter, pencarian, pengingat deadline, mekanisme anti-farming hadiah, serta drop item acak (`Common` – `Legendary`).
- **Study Notes & Academic Calendar**: Catatan materi offline-first & kalender bulanan/mingguan (`table_calendar`).
- **Study Goals & Productivity Stats**: Timer fokus belajar dan grafik 7 hari terakhir (`fl_chart`).
- **Virtual Garden & Inventory**: Kebun virtual 2.5D/isometrik dengan 6 tahap pertumbuhan tanaman + kondisi layu berbasis timestamp real-time (`PlantSimulationEngine`), pot, pupuk, alat siram, dekorasi, dan koleksi panen.
- **Profile & Settings**: Statistik produktivitas, pencapaian (achievements), tema Terang / Gelap (Forest), pengaturan notifikasi lokal, backup/restore JSON, dan penghapusan akun & data.

## Arsitektur
Menggunakan pola **MVVM** dengan struktur modular di `lib/core`, `lib/data`, `lib/features`, dan `lib/shared`.

## Menjalankan Proyek
```powershell
flutter pub get
flutter analyze
flutter test
flutter run
```

Lihat [docs/FIREBASE_AND_PLAYSTORE_GUIDE.md](docs/FIREBASE_AND_PLAYSTORE_GUIDE.md) untuk panduan menghubungkan `google-services.json`, SHA-1 fingerprint, Firestore Security Rules (`firestore.rules`), dan release signing Google Play Console.
