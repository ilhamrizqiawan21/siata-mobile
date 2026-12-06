import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/result.dart';
import '../../core/session.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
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
      if (!mounted) return;
      if (res case Err<Object>(:final judul, :final pesan)) {
        setState(() => _busy = false);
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
        setState(() => _busy = false);
        await showError(context, judul, pesan);
        return;
      }

      setState(() => _busy = false);
      final confirmed = await showConfirm(
        context,
        'Backup Restore',
        _backupRestoreConfirmMessage,
      );
      if (!confirmed || !mounted) return;

      setState(() => _busy = true);
      final res = await svc.applyRestoreZip(zipFile);
      if (!mounted) return;
      if (res case Err<void>(:final judul, :final pesan)) {
        setState(() => _busy = false);
        await showError(context, judul, pesan);
        return;
      }

      // Data was copied into the live DB; refresh caches and return to /login.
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
    final tokens = SiataTokens.of(context);
    return AppScaffold(
      title: 'Backup Restore',
      subtitle: 'Operasional / Perangkat',
      maxBodyWidth: 520,
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(SiataSpacing.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SiataStateView(
                kind: SiataEmptyKind.localStorage,
                title: 'Penyimpanan lokal',
                message: 'Untuk buat file cadangan & mengembalikannya. Cadangan dibuat sebagai file ZIP.',
              ),
              const SizedBox(height: SiataSpacing.s4),
              SiataSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      'Database, logo, dan preferensi',
                      style: SiataTypography.xs.copyWith(
                        color: tokens.textMuted,
                      ),
                    ),
                    const SizedBox(height: SiataSpacing.s3),
                    SiataButton(
                      label: 'Backup Database',
                      icon: Icons.backup_outlined,
                      loading: _busy,
                      fullWidth: true,
                      onPressed: _busy ? null : _backup,
                    ),
                    const SizedBox(height: SiataSpacing.s3),
                    SiataButton(
                      label: 'Restore Database',
                      variant: SiataButtonVariant.secondary,
                      icon: Icons.restore_rounded,
                      fullWidth: true,
                      onPressed: _busy ? null : _restore,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
