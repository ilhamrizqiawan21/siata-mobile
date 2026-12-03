import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/db/daos.dart';
import '../../core/db/password_hasher.dart';
import '../../core/result.dart';

class AuthService {
  AuthService(this._settings);

  final SettingDao _settings;

  /// Validates credentials. Returns the canonical username on success.
  Future<Result<String>> login(String username, String password) async {
    if (username.trim().isEmpty) {
      return const Err<String>('Login', 'Username harus di isi!');
    }
    final rows = await _settings.getAll();
    SettingRow? row;
    for (final r in rows) {
      if (r.username.toUpperCase() == username.trim().toUpperCase()) {
        row = r;
        break;
      }
    }
    if (row == null) {
      return const Err<String>('ERROR', 'Maaf, Username tidak ditemukan!');
    }
    if (PasswordHasher.hash(password, row.passwordSalt) != row.passwordHash) {
      return const Err<String>('ERROR', 'Maaf, Password anda salah!');
    }
    return Ok<String>(row.username);
  }

  /// Validates the teller name (§7.2). Returns the trimmed name.
  Result<String> validateTeller(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return const Err<String>('Teller', 'Nama Teller wajib di isi');
    }
    return Ok<String>(trimmed);
  }

  /// School name shown on the login screen (INSTANSI).
  Future<String> instansi() async {
    final rows = await _settings.getAll();
    return rows.isEmpty ? '' : rows.first.instansi;
  }
}

final Provider<AuthService> authServiceProvider = Provider<AuthService>(
  (Ref ref) => AuthService(ref.watch(databaseProvider).settingDao),
);

final FutureProvider<String> instansiProvider = FutureProvider<String>(
  (Ref ref) => ref.watch(authServiceProvider).instansi(),
);
