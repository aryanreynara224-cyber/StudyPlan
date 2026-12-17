import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/user_data_repository.dart';

enum AuthFlowStatus {
  initializing,
  unauthenticated,
  needsEmailVerification,
  needsCategorySelection,
  authenticated,
}

class AuthViewModel extends ChangeNotifier {
  AuthViewModel({
    required AuthRepository authRepo,
    required UserDataRepository dataRepo,
  })  : _authRepo = authRepo,
        _dataRepo = dataRepo;

  final AuthRepository _authRepo;
  final UserDataRepository _dataRepo;

  AuthFlowStatus _status = AuthFlowStatus.initializing;
  UserProfile? _currentUser;
  bool _isLoading = false;
  bool _rememberSession = true;
  String? _errorMessage;
  int _cloudSyncVersion = 0;

  AuthFlowStatus get status => _status;
  UserProfile? get currentUser => _currentUser;
  String? get currentUid => _currentUser?.uid;
  bool get isLoading => _isLoading;
  bool get rememberSession => _rememberSession;
  String? get errorMessage => _errorMessage;
  bool get isFirebaseActive => _authRepo.isFirebaseActive;
  int get cloudSyncVersion => _cloudSyncVersion;

  Future<void> initializeSession() async {
    _status = AuthFlowStatus.initializing;
    notifyListeners();

    try {
      _rememberSession = await _authRepo.getRememberSession();

      final session = await _authRepo.restoreSession();
      if (session == null) {
        _currentUser = null;
        _status = AuthFlowStatus.unauthenticated;
        notifyListeners();
        return;
      }

      if (session.isFirebaseBacked && !session.emailVerified) {
        _currentUser = await _dataRepo.getProfile(session.uid);
        _status = AuthFlowStatus.needsEmailVerification;
        notifyListeners();
        return;
      }

      _currentUser = await _dataRepo.getProfile(session.uid);
      if (_currentUser == null) {
        await _dataRepo.pullCloudToLocal(session.uid);
        _currentUser = await _dataRepo.getProfile(session.uid);
      } else {
        _syncCloudInBackground(session.uid);
      }

      if (_currentUser == null) {
        _status = AuthFlowStatus.unauthenticated;
      } else {
        _status = AuthFlowStatus.authenticated;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _status = AuthFlowStatus.unauthenticated;
    }
    notifyListeners();
  }

  void _syncCloudInBackground(String uid) {
    if (!_authRepo.isFirebaseActive) return;
    unawaited(() async {
      final pulled = await _dataRepo.pullCloudToLocal(uid);
      if (!pulled || _currentUser?.uid != uid) return;
      final refreshed = await _dataRepo.getProfile(uid);
      if (refreshed != null) {
        _currentUser = refreshed;
      }
      _cloudSyncVersion++;
      notifyListeners();
    }());
  }

  Future<void> setRememberSession(bool value) async {
    _rememberSession = value;
    await _authRepo.setRememberSession(value);
    notifyListeners();
  }

  Future<bool> loginWithEmail({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final profile = await _authRepo.signInWithEmail(
        email: email,
        password: password,
      );
      _currentUser = await _dataRepo.getProfile(profile.uid) ?? profile;
      final verified = await _authRepo.refreshEmailVerified();
      _status = verified
          ? AuthFlowStatus.authenticated
          : AuthFlowStatus.needsEmailVerification;
      if (verified) {
        _syncCloudInBackground(profile.uid);
      }
      return true;
    } catch (e) {
      _errorMessage = _cleanError(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> registerWithEmail({
    required String fullName,
    required String username,
    required String email,
    required String password,
    required String category,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final profile = await _authRepo.registerWithEmail(
        fullName: fullName,
        username: username,
        email: email,
        password: password,
        category: category,
      );
      _currentUser = profile;
      _status = _authRepo.isFirebaseActive
          ? AuthFlowStatus.needsEmailVerification
          : AuthFlowStatus.authenticated;
      return true;
    } catch (e) {
      _errorMessage = _cleanError(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> loginWithGoogle() async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final res = await _authRepo.signInWithGoogle();
      if (res == null) {
        // User cancelled the Google account picker.
        return false;
      }
      _currentUser = await _dataRepo.getProfile(res.profile.uid) ?? res.profile;
      _status = res.isNewAccount
          ? AuthFlowStatus.needsCategorySelection
          : AuthFlowStatus.authenticated;
      _syncCloudInBackground(res.profile.uid);
      return true;
    } catch (e) {
      _errorMessage = _cleanError(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> completeCategorySelection(String category) async {
    if (_currentUser == null) return;
    final updated = _currentUser!.copyWith(category: category);
    await _dataRepo.saveProfile(updated);
    _currentUser = updated;
    _status = AuthFlowStatus.authenticated;
    notifyListeners();
  }

  Future<bool> checkEmailVerified() async {
    _setLoading(true);
    try {
      final ok = await _authRepo.refreshEmailVerified();
      if (ok) {
        _status = AuthFlowStatus.authenticated;
      }
      _setLoading(false);
      return ok;
    } catch (e) {
      _errorMessage = _cleanError(e);
      _setLoading(false);
      return false;
    }
  }

  Future<void> resendVerification() async {
    await _authRepo.resendEmailVerification();
  }

  Future<bool> sendPasswordReset(String email) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _authRepo.sendPasswordReset(email);
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = _cleanError(e);
      _setLoading(false);
      return false;
    }
  }

  void updateCachedProfile(UserProfile profile) {
    if (_currentUser?.uid == profile.uid) {
      _currentUser = profile;
      notifyListeners();
    }
  }

  /// Clears active session state without deleting database records.
  Future<void> logout() async {
    _setLoading(true);
    try {
      await _authRepo.signOut();
    } finally {
      _currentUser = null;
      _errorMessage = null;
      _isLoading = false;
      _status = AuthFlowStatus.unauthenticated;
      notifyListeners();
    }
  }

  /// Permanently removes both Firebase Auth user and all local+cloud user data.
  Future<bool> deleteAccountAndAllData() async {
    final uid = _currentUser?.uid;
    if (uid == null) return false;
    _setLoading(true);
    _errorMessage = null;
    try {
      await _dataRepo.deleteAllAccountData(uid);
      await _authRepo.deleteAuthAccount();
      _currentUser = null;
      _status = AuthFlowStatus.unauthenticated;
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = _cleanError(e);
      _setLoading(false);
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  String _cleanError(Object e) {
    final raw = e.toString();
    return raw.replaceFirst('Exception: ', '');
  }
}
