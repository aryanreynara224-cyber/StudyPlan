import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kebijakan Privasi StudyPlan')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          Text(
            'Kebijakan Privasi & Keamanan Data StudyPlan',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 12),
          Text(
            '1. Data yang Dikumpulkan\n'
            'StudyPlan menyimpan informasi profil (nama, username, email, kategori pengguna, dan foto profil opsional) serta data aktivitas produktivitas pribadi Anda (jadwal, tugas, catatan, kalender, target belajar, progress kebun virtual, dan inventory).\n\n'
            '2. Tujuan Penggunaan\n'
            'Seluruh data digunakan murni untuk menyediakan fitur perencanaan belajar, sinkronisasi lintas perangkat, notifikasi pengingat lokal, dan sistem gamifikasi kebun virtual. StudyPlan 100% gratis, bebas iklan, dan tidak menjual atau membagikan data pribadi ke pihak ketiga.\n\n'
            '3. Penyimpanan & Isolasi Data\n'
            'Setiap pengguna memiliki Firebase UID unik. Data lokal (SQLite) dan data cloud (Cloud Firestore) diisolasi secara ketat berdasarkan UID pengguna dan dilindungi Firebase Security Rules sehingga hanya pemilik akun yang dapat membaca dan mengubah datanya sendiri. Password dikelola secara aman oleh Firebase Authentication.\n\n'
            '4. Penghapusan Akun & Data\n'
            'Anda memiliki kendali penuh atas data Anda. Anda dapat mengekspor backup data kapan saja atau menghapus akun beserta seluruh data cloud dan lokal secara permanen melalui menu Pengaturan > Hapus Akun & Data.',
            style: TextStyle(height: 1.55, fontSize: 13.5),
          ),
        ],
      ),
    );
  }
}
