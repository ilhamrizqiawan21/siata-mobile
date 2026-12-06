import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/result.dart';
import '../../core/session.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gradient_header.dart';
import '../../core/widgets/lv_button.dart';
import '../../core/widgets/siata_dialogs.dart';
import '../nasabah/nasabah_service.dart';
import '../tabungan/transaksi_service.dart';
import 'backup_service.dart';

const String _backupRestoreConfirmMessage =
    'Proses ini akan menutup form aktif.\n'
    'Anda yakin untuk melakukan backup atau restore database ??';

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _busy = false;

  Future<void> _backup() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final res = await ref.read(backupServiceProvider).backupAndShare();
      // Reopen DB provider after backup closes it.
      ref.invalidate(databaseProvider);
      if (!mounted) return;
      if (res case Err<Object>(:final judul, :final pesan)) {
        await showError(context, judul, pesan);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    if (_busy) return;
    final svc = ref.read(backupServiceProvider);
    final zipFile = await svc.pickBackupZip();
    if (!mounted || zipFile == null) return;

    setState(() => _busy = true);
    try {
      final validation = await svc.validateBackupZip(zipFile);
      if (!mounted) return;
      if (validation case Err<void>(:final judul, :final pesan)) {
        await showError(context, judul, pesan);
        return;
      }

      final confirmed = await showConfirm(
        context,
        'Backup Restore',
        _backupRestoreConfirmMessage,
      );
      if (!confirmed || !mounted) return;

      final res = await svc.applyRestoreZip(zipFile);
      if (!mounted) return;
      if (res case Err<void>(:final judul, :final pesan)) {
        ref.invalidate(databaseProvider);
        await showError(context, judul, pesan);
        return;
      }

      // Reopen DB, invalidate cached providers, and return to /login.
      ref.invalidate(databaseProvider);
      ref.invalidate(settingRowProvider);
      ref.invalidate(nasabahListProvider);
      ref.invalidate(kelasListProvider);
      ref.invalidate(transaksiAllProvider);
      ref.read(sessionProvider.notifier).logout();
      if (mounted) {
        context.go('/login');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = SiataColors.of(context);
    return Scaffold(
      appBar: AppBar(
        foregroundColor: colors.foreColor,
        flexibleSpace: const GradientHeader(height: double.infinity),
        title: const Text('Backup Restore'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Card(
              child: Padding(
                padding: EdgeInsets.all(14),
                child: Text(
                  'Untuk buat file cadangan & mengembalikannya',
                  style: TextStyle(fontSize: 14),
                ),
              ),
            ),
            const SizedBox(height: 16),
            LvButton(
              caption: 'Backup Database',
              icon: Icons.backup,
              onPressed: _busy ? null : _backup,
            ),
            const SizedBox(height: 12),
            LvButton(
              caption: 'Restore Database',
              icon: Icons.restore,
              onPressed: _busy ? null : _restore,
            ),
            if (_busy) ...<Widget>[
              const SizedBox(height: 20),
              const Center(child: CircularProgressIndicator()),
            ],
          ],
        ),
      ),
    );
  }
}
