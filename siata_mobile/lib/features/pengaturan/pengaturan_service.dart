import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/db/app_database.dart';
import '../../core/db/password_hasher.dart';
import '../../core/result.dart';

final Provider<PengaturanService> pengaturanServiceProvider =
    Provider<PengaturanService>((Ref ref) {
      return PengaturanService(ref.watch(databaseProvider));
    });

/// Business rules for Setting (Instansi, Logo, ADM, Skin, Password) — §7.13.
class PengaturanService {
  PengaturanService(this._db, {this.resolveDocsDir, this.decodeImage});

  final AppDatabase _db;
  final Future<Directory> Function()? resolveDocsDir;
  final Future<bool> Function(Uint8List bytes)? decodeImage;

  Future<SettingRow?> currentSetting() async {
    final rows = await _db.settingDao.getAll();
    return rows.isEmpty ? null : rows.first;
  }

  Future<Result<void>> saveProfile({
    required String instansi,
    required String alamat,
    required String telpon,
    required int adm,
    required String skin,
  }) async {
    final row = await currentSetting();
    if (row == null) {
      // TODO(spec): conservative guard when SETTING table is empty.
      return const Err<void>('ERROR', 'Data setting tidak ditemukan!');
    }
    final cleanAdm = adm < 0 ? 0 : adm;
    await (_db.update(
      _db.settingTable,
    )..where((t) => t.username.equals(row.username))).write(
      SettingTableCompanion(
        instansi: Value<String>(instansi.trim()),
        alamat: Value<String>(alamat.trim()),
        telpon: Value<String>(telpon.trim()),
        adm: Value<int>(cleanAdm),
        skin: Value<String>(skin),
      ),
    );
    return const Ok<void>(null);
  }

  Future<Result<void>> updateSkin(String skin) async {
    final row = await currentSetting();
    if (row == null) {
      // TODO(spec): conservative guard when SETTING table is empty.
      return const Err<void>('ERROR', 'Data setting tidak ditemukan!');
    }
    await (_db.update(_db.settingTable)
          ..where((t) => t.username.equals(row.username)))
        .write(SettingTableCompanion(skin: Value<String>(skin)));
    return const Ok<void>(null);
  }

  Future<Result<String>> saveLogoBytes(
    Uint8List bytes, {
    required String extension,
  }) async {
    final valid = await _isValidImage(bytes);
    if (!valid) {
      return const Err<String>('Logo Gagal', 'Maaf file gambar tidak cocok!');
    }
    final docsDir =
        await (resolveDocsDir?.call() ?? getApplicationDocumentsDirectory());
    final cleanExt = extension.startsWith('.') ? extension : '.$extension';
    final target = File(p.join(docsDir.path, 'logo$cleanExt'));
    await target.writeAsBytes(bytes, flush: true);

    final row = await currentSetting();
    if (row != null) {
      await (_db.update(_db.settingTable)
            ..where((t) => t.username.equals(row.username)))
          .write(SettingTableCompanion(logo: Value<String>(target.path)));
    }
    return Ok<String>(target.path);
  }

  Future<Result<String>?> pickAndSaveLogo() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return null;
    try {
      final bytes = await picked.readAsBytes();
      final ext = p.extension(picked.path).isEmpty
          ? '.png'
          : p.extension(picked.path);
      return await saveLogoBytes(bytes, extension: ext);
    } catch (_) {
      return const Err<String>('Logo Gagal', 'Maaf file gambar tidak cocok!');
    }
  }

  Future<bool> _isValidImage(Uint8List bytes) async {
    if (decodeImage != null) {
      return decodeImage!(bytes);
    }
    if (bytes.isEmpty) return false;
    try {
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      frame.image.dispose();
      codec.dispose();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Result<void>> changePassword({
    required String username,
    required String oldPassword,
    required String newPassword,
    required String repeatPassword,
  }) async {
    if (oldPassword.isEmpty || newPassword.isEmpty || repeatPassword.isEmpty) {
      return const Err<void>('Password di isi', 'Maaf Password harus di isi');
    }
    if (newPassword != repeatPassword) {
      return const Err<void>(
        'GAGAL',
        'Password baru tidak sama dengan ulang password baru!',
      );
    }

    final rows = await _db.settingDao.getAll();
    SettingRow? target;
    final upperUser = username.trim().toUpperCase();
    for (final r in rows) {
      if (r.username.toUpperCase() == upperUser) {
        target = r;
        break;
      }
    }
    if (target == null) {
      return const Err<void>('ERROR', 'Maaf, Username tidak ditemukan!');
    }

    final oldHash = PasswordHasher.hash(oldPassword, target.passwordSalt);
    if (oldHash != target.passwordHash) {
      return const Err<void>('GAGAL', 'Password lama salah!');
    }

    final newSalt = PasswordHasher.generateSalt();
    final newHash = PasswordHasher.hash(newPassword, newSalt);
    await (_db.update(
      _db.settingTable,
    )..where((t) => t.username.equals(target!.username))).write(
      SettingTableCompanion(
        passwordSalt: Value<String>(newSalt),
        passwordHash: Value<String>(newHash),
      ),
    );
    return const Ok<void>(null);
  }
}
