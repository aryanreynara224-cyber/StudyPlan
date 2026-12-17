import 'dart:convert';
import '../../data/repositories/user_data_repository.dart';

class BackupService {
  BackupService(this._repo);

  final UserDataRepository _repo;

  Future<String> exportUserBackupJson(String uid) async {
    final snapshot = await _repo.exportAllUserData(uid);
    return const JsonEncoder.withIndent('  ').convert(snapshot);
  }

  Future<void> restoreUserBackupJson(String uid, String rawJson) async {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Format file backup tidak valid.');
    }
    await _repo.importUserData(uid, decoded);
  }
}
