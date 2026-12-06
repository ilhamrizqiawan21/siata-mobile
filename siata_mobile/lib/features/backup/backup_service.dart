import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show TableUpdate;
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/db/app_database.dart';
import '../../core/result.dart';

final Provider<BackupService> backupServiceProvider = Provider<BackupService>((
  Ref ref,
) {
  return BackupService(ref.watch(databaseProvider));
});

/// Database + logo + SharedPreferences backup & restore (ARCHITECTURE §7.14).
class BackupService {
  BackupService(
    this._db, {
    this.resolveDbFile,
    this.resolveTempDir,
    this.resolveDocsDir,
    this.resolvePrefs,
  });

  final AppDatabase _db;
  final Future<File> Function()? resolveDbFile;
  final Future<Directory> Function()? resolveTempDir;
  final Future<Directory> Function()? resolveDocsDir;
  final Future<SharedPreferences> Function()? resolvePrefs;

  static const String dbEntryName = 'siata.sqlite';
  static const String prefsEntryName = 'prefs.json';
  static const String logoDirPrefix = 'logo/';

  Future<Directory> _docsDir() async {
    return resolveDocsDir?.call() ?? getApplicationDocumentsDirectory();
  }

  Future<Directory> _tempDir() async {
    return resolveTempDir?.call() ?? getTemporaryDirectory();
  }

  Future<SharedPreferences> _prefs() async {
    return resolvePrefs?.call() ?? SharedPreferences.getInstance();
  }

  /// Creates `SIATA_Backup_yyyyMMdd_HHmmss.zip` in temp directory.
  ///
  /// Packs a `VACUUM INTO` snapshot as `siata.sqlite`, custom logo (if
  /// present), and `prefs.json` without closing the active connection.
  Future<Result<File>> createBackupZip({DateTime? now}) async {
    try {
      final settingRows = await _db.settingDao.getAll();
      final logoPath = settingRows.isEmpty ? '' : settingRows.first.logo.trim();

      // Consistent snapshot from the live connection; the DB stays open so
      // screens listening to it keep working (closing it could hang/break).
      final tempDir = await _tempDir();
      final snapshot = File(
        p.join(
          tempDir.path,
          'siata_snapshot_${DateTime.now().microsecondsSinceEpoch}.sqlite',
        ),
      );
      if (await snapshot.exists()) await snapshot.delete();
      final archive = Archive();
      try {
        await _db.customStatement('VACUUM INTO ?', <Object>[snapshot.path]);
        final dbBytes = await snapshot.readAsBytes();
        archive.addFile(ArchiveFile(dbEntryName, dbBytes.length, dbBytes));
      } finally {
        if (await snapshot.exists()) await snapshot.delete();
      }

      if (logoPath.isNotEmpty && !logoPath.startsWith('assets/')) {
        final logoFile = File(logoPath);
        if (await logoFile.exists()) {
          final logoBytes = await logoFile.readAsBytes();
          final entryName = '$logoDirPrefix${p.basename(logoFile.path)}';
          archive.addFile(ArchiveFile(entryName, logoBytes.length, logoBytes));
        }
      }

      final prefs = await _prefs();
      final prefsMap = <String, Object?>{};
      for (final key in prefs.getKeys()) {
        prefsMap[key] = prefs.get(key);
      }
      final prefsBytes = utf8.encode(jsonEncode(prefsMap));
      archive.addFile(
        ArchiveFile(prefsEntryName, prefsBytes.length, prefsBytes),
      );

      final encoded = ZipEncoder().encode(archive);
      if (encoded == null) {
        // TODO(spec): conservative error when zip encoding returns null.
        return const Err<File>('Backup Gagal', 'Gagal membuat file backup.');
      }

      final stamp = DateFormat('yyyyMMdd_HHmmss').format(now ?? DateTime.now());
      final outFile = File(p.join(tempDir.path, 'SIATA_Backup_$stamp.zip'));
      await outFile.writeAsBytes(encoded, flush: true);
      return Ok<File>(outFile);
    } catch (_) {
      // TODO(spec): conservative error when backup fails unexpectedly.
      return const Err<File>('Backup Gagal', 'Gagal membuat file backup.');
    }
  }

  /// Creates a backup zip and shares it via the OS share sheet.
  Future<Result<File>> backupAndShare({DateTime? now}) async {
    final res = await createBackupZip(now: now);
    if (res case Ok<File>(:final value)) {
      await SharePlus.instance.share(
        ShareParams(files: <XFile>[XFile(value.path)]),
      );
    }
    return res;
  }

  /// Picks a `.zip` file using the platform file picker.
  Future<File?> pickBackupZip() async {
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: <String>['zip'],
    );
    if (picked.isEmpty) return null;
    final path = picked.single.path;
    if (path == null || path.isEmpty) return null;
    return File(path);
  }

  /// Validates that [zipFile] contains `siata.sqlite` with matching
  /// `PRAGMA user_version` without modifying the active database.
  Future<Result<void>> validateBackupZip(File zipFile) async {
    File? tempCheckFile;
    AppDatabase? checkDb;
    try {
      if (!await zipFile.exists()) {
        // TODO(spec): conservative error when selected zip does not exist.
        return const Err<void>('Restore Gagal', 'File backup tidak ditemukan.');
      }
      final bytes = await zipFile.readAsBytes();
      final archive = ZipDecoder().decodeBytes(bytes);
      final dbEntry = _findEntry(archive, dbEntryName);
      if (dbEntry == null || !dbEntry.isFile) {
        // TODO(spec): conservative error when zip does not contain siata.sqlite.
        return const Err<void>(
          'Restore Gagal',
          'File backup tidak valid (siata.sqlite tidak ditemukan).',
        );
      }

      final tempDir = await _tempDir();
      tempCheckFile = File(
        p.join(
          tempDir.path,
          'siata_validate_${DateTime.now().microsecondsSinceEpoch}.sqlite',
        ),
      );
      await tempCheckFile.writeAsBytes(
        dbEntry.content as List<int>,
        flush: true,
      );

      checkDb = AppDatabase.file(tempCheckFile);
      final rows = await checkDb.customSelect('PRAGMA user_version').get();
      final version = rows.isEmpty
          ? -1
          : (rows.first.data['user_version'] as int? ?? -1);
      if (version != _db.schemaVersion) {
        // TODO(spec): conservative error when PRAGMA user_version mismatches.
        return const Err<void>(
          'Restore Gagal',
          'Versi database backup tidak cocok.',
        );
      }
      return const Ok<void>(null);
    } catch (_) {
      // TODO(spec): conservative error when zip or SQLite header is corrupt.
      return const Err<void>(
        'Restore Gagal',
        'File backup tidak valid atau rusak.',
      );
    } finally {
      await checkDb?.close();
      if (tempCheckFile != null && await tempCheckFile.exists()) {
        try {
          await tempCheckFile.delete();
        } catch (_) {}
      }
    }
  }

  /// Overwrites `siata.sqlite`, logo, and `SharedPreferences` from [zipFile].
  ///
  /// Caller should validate via [validateBackupZip] and confirm with the user
  /// before calling this method, then invalidate `databaseProvider`.
  Future<Result<void>> applyRestoreZip(File zipFile) async {
    final validation = await validateBackupZip(zipFile);
    if (validation is Err<void>) {
      return validation;
    }

    try {
      final bytes = await zipFile.readAsBytes();
      final archive = ZipDecoder().decodeBytes(bytes);
      final dbEntry = _findEntry(archive, dbEntryName);
      if (dbEntry == null) {
        // TODO(spec): conservative guard.
        return const Err<void>(
          'Restore Gagal',
          'File backup tidak valid (siata.sqlite tidak ditemukan).',
        );
      }

      // Copy every table from the backup into the live connection inside one
      // transaction: atomic, no file swap, and open streams refresh at once.
      final tempDir = await _tempDir();
      final source = File(
        p.join(
          tempDir.path,
          'siata_restore_${DateTime.now().microsecondsSinceEpoch}.sqlite',
        ),
      );
      await source.writeAsBytes(dbEntry.content as List<int>, flush: true);
      try {
        await _db.customStatement('ATTACH DATABASE ? AS src', <Object>[
          source.path,
        ]);
        try {
          final tables = await _db
              .customSelect(
                "SELECT name FROM src.sqlite_master WHERE type = 'table' "
                "AND name NOT LIKE 'sqlite_%'",
              )
              .get();
          final names = tables.map((r) => r.read<String>('name')).toList();
          await _db.transaction(() async {
            for (final t in names) {
              await _db.customStatement('DELETE FROM main."$t"');
              await _db.customStatement(
                'INSERT INTO main."$t" SELECT * FROM src."$t"',
              );
            }
          });
        } finally {
          await _db.customStatement('DETACH DATABASE src');
        }
      } finally {
        if (await source.exists()) await source.delete();
      }
      _db.notifyUpdates(<TableUpdate>{
        for (final t in _db.allTables) TableUpdate.onTable(t),
      });

      // Restore logo if present in zip.
      final docsDir = await _docsDir();
      for (final entry in archive.files) {
        if (entry.isFile && entry.name.startsWith(logoDirPrefix)) {
          final fileName = p.basename(entry.name);
          if (fileName.isNotEmpty) {
            final target = File(p.join(docsDir.path, fileName));
            await target.writeAsBytes(entry.content as List<int>, flush: true);
          }
        }
      }

      // Restore prefs.json if present in zip.
      final prefsEntry = _findEntry(archive, prefsEntryName);
      if (prefsEntry != null && prefsEntry.isFile) {
        final raw = utf8.decode(prefsEntry.content as List<int>);
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          final prefs = await _prefs();
          await prefs.clear();
          for (final e in decoded.entries) {
            final v = e.value;
            if (v is bool) {
              await prefs.setBool(e.key, v);
            } else if (v is int) {
              await prefs.setInt(e.key, v);
            } else if (v is double) {
              await prefs.setDouble(e.key, v);
            } else if (v is String) {
              await prefs.setString(e.key, v);
            } else if (v is List) {
              await prefs.setStringList(
                e.key,
                v.map((Object? item) => '$item').toList(),
              );
            }
          }
        }
      }

      return const Ok<void>(null);
    } catch (_) {
      // TODO(spec): conservative error when restore write fails.
      return const Err<void>(
        'Restore Gagal',
        'Gagal memulihkan database dari backup.',
      );
    }
  }

  static ArchiveFile? _findEntry(Archive archive, String name) {
    for (final file in archive.files) {
      if (file.name == name) return file;
    }
    return null;
  }
}
