import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool _initialized = false;
  static bool _firebaseReady = false;
  static String? _errorMessage;

  static bool get isFirebaseReady => _firebaseReady;
  static String? get statusError => _errorMessage;

  static const String _optionalServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  static Future<void> initialize() async {
    if (_initialized) return;

    try {
      // Initialize Firebase (reads google-services.json on Android)
      await Firebase.initializeApp();

      // Configure Firestore
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );

      // Initialize Google Sign-In (uses default_web_client_id from google-services.json when serverClientId is null)
      await GoogleSignIn.instance.initialize(
        serverClientId:
            _optionalServerClientId.isEmpty ? null : _optionalServerClientId,
      );

      _firebaseReady = true;
      _errorMessage = null;
      _initialized = true;

      debugPrint('StudyPlan: Firebase berhasil diinisialisasi.');
      debugPrint('StudyPlan: Google Sign-In siap digunakan.');
    } catch (e, stackTrace) {
      _firebaseReady = false;
      _errorMessage = e.toString();
      _initialized = true;

      debugPrint('StudyPlan: Firebase belum aktif.');
      debugPrint('Penyebab: $_errorMessage');
      debugPrintStack(stackTrace: stackTrace);
      debugPrint('StudyPlan: Aplikasi berjalan menggunakan database lokal.');
    }
  }
}
