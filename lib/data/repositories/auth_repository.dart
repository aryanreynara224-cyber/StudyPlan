import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../../core/services/firebase_bootstrap.dart';
import '../database/firestore_schema.dart';
import '../database/local_database.dart';
import '../models/user_profile.dart';
import '../models/user_settings.dart';

class AuthSession {
  const AuthSession({
    required this.uid,
    required this.email,
    required this.emailVerified,
    required this.isFirebaseBacked,
  });

  final String uid;
  final String email;
  final bool emailVerified;
  final bool isFirebaseBacked;
}

class AuthRepository {
  AuthRepository({required LocalDatabase localDb}) : _localDb = localDb;

  final LocalDatabase _localDb;
  static const _activeUidKey = 'studyplan_active_local_uid';
  static const _rememberSessionKey = 'studyplan_remember_session';
  final _uuid = const Uuid();

  bool get isFirebaseActive => FirebaseBootstrap.isFirebaseReady;

  Future<AuthSession?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final remember = prefs.getBool(_rememberSessionKey) ?? true;
    if (!remember) {
      await signOut();
      return null;
    }

    if (isFirebaseActive) {
      final fbUser = FirebaseAuth.instance.currentUser;
      if (fbUser != null) {
        return AuthSession(
          uid: fbUser.uid,
          email: fbUser.email ?? '',
          emailVerified: fbUser.emailVerified,
          isFirebaseBacked: true,
        );
      }
    }

    final localUid = prefs.getString(_activeUidKey);
    if (localUid == null || localUid.isEmpty) return null;
    final db = await _localDb.database;
    final rows = await db.query(
      'user_profiles',
      where: 'uid = ?',
      whereArgs: [localUid],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AuthSession(
      uid: localUid,
      email: (rows.first['email'] as String?) ?? '',
      emailVerified: true,
      isFirebaseBacked: false,
    );
  }

  Future<void> setRememberSession(bool remember) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_rememberSessionKey, remember);
  }

  Future<bool> getRememberSession() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_rememberSessionKey) ?? true;
  }

  Future<UserProfile> registerWithEmail({
    required String fullName,
    required String username,
    required String email,
    required String password,
    required String category,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (isFirebaseActive) {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      final user = cred.user!;
      await user.updateDisplayName(fullName.trim());
      await user.sendEmailVerification();
      final profile = await _createOrLoadProfile(
        uid: user.uid,
        fullName: fullName.trim(),
        username: username.trim(),
        email: normalizedEmail,
        photoUrl: user.photoURL,
        category: category,
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_activeUidKey, profile.uid);
      return profile;
    }

    // Local salted-hash registration fallback (when google-services.json not yet attached)
    final db = await _localDb.database;
    final existing = await db.query(
      'local_auth_accounts',
      where: 'email = ?',
      whereArgs: [normalizedEmail],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      throw Exception('Email sudah terdaftar. Silakan login.');
    }

    final uid = 'local_${_uuid.v4()}';
    final salt = _generateSalt();
    final hash = _hashPassword(password, salt);
    await db.insert('local_auth_accounts', {
      'uid': uid,
      'email': normalizedEmail,
      'passwordHash': hash,
      'salt': salt,
      'emailVerified': 1,
      'createdAt': DateTime.now().toIso8601String(),
    });

    final profile = await _createOrLoadProfile(
      uid: uid,
      fullName: fullName.trim(),
      username: username.trim(),
      email: normalizedEmail,
      photoUrl: null,
      category: category,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeUidKey, uid);
    return profile;
  }

  Future<UserProfile> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (isFirebaseActive) {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      final user = cred.user!;
      final profile = await _createOrLoadProfile(
        uid: user.uid,
        fullName: user.displayName ?? normalizedEmail.split('@').first,
        username: normalizedEmail.split('@').first,
        email: user.email ?? normalizedEmail,
        photoUrl: user.photoURL,
        category: 'Mahasiswa',
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_activeUidKey, profile.uid);
      return profile;
    }

    final db = await _localDb.database;
    final rows = await db.query(
      'local_auth_accounts',
      where: 'email = ?',
      whereArgs: [normalizedEmail],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw Exception('Akun dengan email ini belum terdaftar.');
    }
    final row = rows.first;
    final salt = row['salt'] as String;
    final expectedHash = row['passwordHash'] as String;
    if (_hashPassword(password, salt) != expectedHash) {
      throw Exception('Password salah. Silakan coba lagi.');
    }
    final uid = row['uid'] as String;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeUidKey, uid);

    final profile = await _createOrLoadProfile(
      uid: uid,
      fullName: normalizedEmail.split('@').first,
      username: normalizedEmail.split('@').first,
      email: normalizedEmail,
      photoUrl: null,
      category: 'Mahasiswa',
    );
    return profile;
  }

  /// Signs in with Google on Android and links the account to Firebase Auth + local storage.
  /// Returns `null` when the user cancels the Google account picker.
  Future<({UserProfile profile, bool isNewAccount})?> signInWithGoogle() async {
    // Pastikan Firebase sudah aktif.
    if (!isFirebaseActive) {
      throw Exception(
        'Google Sign-In belum dapat digunakan karena Firebase belum aktif. '
        'Pasang android/app/google-services.json, aktifkan Google Authentication, '
        'dan daftarkan SHA-1 aplikasi.',
      );
    }

    try {
      // 1. Tampilkan pemilihan akun Google.
      final GoogleSignInAccount googleAccount = await GoogleSignIn.instance
          .authenticate();

      // 2. Ambil ID Token Google.
      final googleAuth = googleAccount.authentication;
      final idToken = googleAuth.idToken;

      if (idToken == null || idToken.isEmpty) {
        throw Exception(
          'Token ID Google tidak ditemukan. Periksa konfigurasi OAuth / default_web_client_id di google-services.json.',
        );
      }

      // 3. Buat Firebase credential.
      final credential = GoogleAuthProvider.credential(idToken: idToken);

      // 4. Autentikasi menggunakan Firebase.
      final userCred = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );

      final user = userCred.user;

      if (user == null) {
        throw Exception('Firebase gagal mendapatkan data pengguna.');
      }

      // 5. Periksa apakah akun merupakan pengguna baru.
      final isNew = userCred.additionalUserInfo?.isNewUser ?? false;

      // 6. Ambil profil lokal jika sudah pernah digunakan.
      final existingLocal = await _loadLocalProfile(user.uid);

      final email = user.email ?? googleAccount.email;

      final displayName =
          user.displayName ?? googleAccount.displayName ?? email.split('@').first;

      // 7. Buat atau muat profil pengguna.
      // Data pengguna lama tetap dipertahankan.
      final profile = await _createOrLoadProfile(
        uid: user.uid,
        fullName: displayName,
        username: email
            .split('@')
            .first
            .replaceAll(RegExp(r'[^a-zA-Z0-9._]'), ''),
        email: email,
        photoUrl: user.photoURL ?? googleAccount.photoUrl,
        category: existingLocal?.category ?? 'Mahasiswa',
      );

      // 8. Simpan sesi login lokal.
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_activeUidKey, profile.uid);

      // 9. Kembalikan hasil autentikasi.
      return (profile: profile, isNewAccount: isNew && existingLocal == null);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }
      throw Exception(_mapGoogleSignInException(e));
    } on PlatformException catch (e) {
      final raw = '${e.code} ${e.message ?? ''} ${e.details ?? ''}';
      if (raw.contains('sign_in_canceled') || raw.contains('12501')) {
        return null;
      }
      throw Exception(_mapGoogleSignInErrorText(raw));
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapFirebaseAuthException(e));
    } catch (e) {
      if (e is Exception) rethrow;

      throw Exception('Terjadi kesalahan saat login menggunakan Google: $e');
    }
  }

  String _mapGoogleSignInException(GoogleSignInException e) {
    final raw = '${e.description ?? ''} ${e.details ?? ''}';
    switch (e.code) {
      case GoogleSignInExceptionCode.canceled:
        return '';
      case GoogleSignInExceptionCode.clientConfigurationError:
        return 'Konfigurasi Google Sign-In belum sesuai (ApiException 10 / clientConfigurationError). '
            'Pastikan SHA-1 debug/release sudah didaftarkan di Firebase Console dan '
            'android/app/google-services.json terbaru sudah dipasang.';
      case GoogleSignInExceptionCode.providerConfigurationError:
        return 'Layanan Google Play Services tidak tersedia atau perlu diperbarui di perangkat ini.';
      case GoogleSignInExceptionCode.interrupted:
        return 'Proses login Google terhenti. Silakan coba lagi.';
      case GoogleSignInExceptionCode.uiUnavailable:
        return 'Layar pemilihan akun Google tidak dapat ditampilkan saat ini.';
      case GoogleSignInExceptionCode.userMismatch:
        return 'Akun Google yang dipilih tidak cocok dengan sesi aktif. Silakan coba lagi.';
      case GoogleSignInExceptionCode.unknownError:
        return _mapGoogleSignInErrorText(raw);
    }
  }

  String _mapGoogleSignInErrorText(String raw) {
    final lower = raw.toLowerCase();
    if (raw.contains('10') &&
        (lower.contains('apiexception') || lower.contains('developer_error'))) {
      return 'Konfigurasi Google Sign-In belum sesuai (ApiException: 10). '
          'Pastikan SHA-1 debug/release sudah didaftarkan di Firebase Console dan '
          'google-services.json terbaru sudah dipasang.';
    }
    if (raw.contains('12500')) {
      return 'Login Google gagal (ApiException: 12500). '
          'Periksa Support Email di Firebase Console, OAuth Consent Screen, '
          'serta pastikan Google Play Services perangkat aktif.';
    }
    if (lower.contains('network') ||
        (raw.contains('7') && lower.contains('apiexception'))) {
      return 'Koneksi internet bermasalah saat menghubungi Google. '
          'Periksa jaringan Anda lalu coba lagi.';
    }
    return 'Login Google gagal. Pastikan SHA-1, google-services.json, dan koneksi internet sudah sesuai.';
  }

  String _mapFirebaseAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'network-request-failed':
        return 'Koneksi internet bermasalah saat autentikasi ke Firebase. Silakan coba lagi.';
      case 'invalid-credential':
        return 'Kredensial Google tidak valid atau tidak cocok dengan proyek Firebase (periksa google-services.json).';
      case 'account-exists-with-different-credential':
        return 'Email ini sudah terdaftar menggunakan metode login lain.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      default:
        return e.message ?? 'Autentikasi Google melalui Firebase gagal.';
    }
  }

  Future<void> sendPasswordReset(String email) async {
    final normalized = email.trim().toLowerCase();
    if (isFirebaseActive) {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: normalized);
      return;
    }
    throw Exception(
      'Reset password via email aktif setelah Firebase project (google-services.json) terhubung.',
    );
  }

  Future<void> resendEmailVerification() async {
    if (!isFirebaseActive) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  Future<bool> refreshEmailVerified() async {
    if (!isFirebaseActive) return true;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    await user.reload();
    return FirebaseAuth.instance.currentUser?.emailVerified ?? false;
  }

  /// Signs out without deleting ANY user data from SQLite or Firestore.
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_activeUidKey);
    if (isFirebaseActive) {
      try {
        await GoogleSignIn.instance
            .signOut()
            .timeout(const Duration(seconds: 3));
      } catch (_) {}
      try {
        await FirebaseAuth.instance
            .signOut()
            .timeout(const Duration(seconds: 3));
      } catch (_) {}
    }
  }

  /// Permanently deletes the FirebaseAuth account (if active) and local session.
  Future<void> deleteAuthAccount() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_activeUidKey);
    if (isFirebaseActive) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.delete();
      }
      try {
        await GoogleSignIn.instance.disconnect();
      } catch (_) {}
    }
  }

  Future<UserProfile?> _loadLocalProfile(String uid) async {
    final db = await _localDb.database;
    final rows = await db.query(
      'user_profiles',
      where: 'uid = ?',
      whereArgs: [uid],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserProfile.fromMap(rows.first);
  }

  /// Loads existing user profile (preserving all XP, streak, level, etc.)
  /// OR initializes a strictly empty profile for a brand-new UID.
  Future<UserProfile> _createOrLoadProfile({
    required String uid,
    required String fullName,
    required String username,
    required String email,
    required String? photoUrl,
    required String category,
  }) async {
    // 1. Check local SQLite first for instant offline-first startup/login
    final existing = await _loadLocalProfile(uid);
    if (existing != null) {
      return existing;
    }

    // 2. Check Cloud Firestore if Firebase is active (for returning users on a new device)
    if (isFirebaseActive) {
      try {
        final doc = await FirestoreSchema.userDoc(FirebaseFirestore.instance, uid)
            .get()
            .timeout(const Duration(seconds: 3));
        if (doc.exists && doc.data() != null) {
          final cloudProfile = UserProfile.fromMap(doc.data()!);
          final db = await _localDb.database;
          await db.insert(
            'user_profiles',
            cloudProfile.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
          return cloudProfile;
        }
      } catch (_) {
        // Offline or slow network: proceed to brand-new local profile initialization
      }
    }

    // 3. Brand new account -> zero XP, Level 1, Streak 0, empty data
    final now = DateTime.now();
    final fresh = UserProfile(
      uid: uid,
      fullName: fullName,
      username: username.isEmpty ? 'user_${uid.substring(0, 5)}' : username,
      email: email,
      photoUrl: photoUrl,
      category: category,
      xp: 0,
      level: 1,
      dailyStreak: 0,
      weeklyStreak: 0,
      unlockedPlots: 6,
      harvestedCount: 0,
      createdAt: now,
    );

    final db = await _localDb.database;
    await db.insert('user_profiles', fresh.toMap());
    await db.insert(
      'user_settings',
      UserSettings(uid: uid, updatedAt: now).toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );

    if (isFirebaseActive) {
      unawaited(() async {
        try {
          await Future.wait([
            FirestoreSchema.userDoc(FirebaseFirestore.instance, uid)
                .set(fresh.toMap()),
            FirestoreSchema.settingsDoc(FirebaseFirestore.instance, uid)
                .set(UserSettings(uid: uid, updatedAt: now).toMap()),
          ]).timeout(const Duration(seconds: 3));
        } catch (_) {}
      }());
    }

    return fresh;
  }

  String _generateSalt() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _hashPassword(String password, String salt) {
    final bytes = utf8.encode('$salt::$password');
    return sha256.convert(bytes).toString();
  }
}
