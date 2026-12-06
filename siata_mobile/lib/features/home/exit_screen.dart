import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/result.dart';
import '../../core/session.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
import '../../core/widgets/siata_dialogs.dart';
import '../backup/backup_service.dart';

class ExitScreen extends ConsumerStatefulWidget {
  const ExitScreen({super.key, this.onExit});

  /// Optional override for testing exit without terminating the test process.
  final Future<void> Function()? onExit;

  @override
  ConsumerState<ExitScreen> createState() => _ExitScreenState();
}

class _ExitScreenState extends ConsumerState<ExitScreen> {
  bool _busy = false;

  Future<void> _exitApp() async {
    if (widget.onExit != null) {
      await widget.onExit!();
    } else {
      await SystemNavigator.pop();
    }
  }

  Future<void> _backupAndExit() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final res = await ref.read(backupServiceProvider).backupAndShare();
      if (!mounted) return;
      if (res case Err<Object>(:final judul, :final pesan)) {
        setState(() => _busy = false);
        await showError(context, judul, pesan);
        return;
      }
      await _exitApp();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    final teller = ref.watch(sessionProvider).teller ?? '';

    return AppScaffold(
      title: 'Apa yang akan anda lakukan?',
      subtitle: 'Operasional / Sesi',
      showBackButton: false,
      maxBodyWidth: 520,
      body: SafeArea(
        top: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(SiataSpacing.s4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Selesaikan sesi',
                  textAlign: TextAlign.center,
                  style: SiataTypography.xl.copyWith(color: tokens.text),
                ),
                if (teller.isNotEmpty) ...<Widget>[
                  const SizedBox(height: SiataSpacing.s1),
                  Text(
                    'Teller: $teller',
                    textAlign: TextAlign.center,
                    style: SiataTypography.xs.copyWith(color: tokens.textMuted),
                  ),
                ],
                const SizedBox(height: SiataSpacing.s5),
                SiataSectionCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: <Widget>[
                      _ExitChoiceRow(
                        assetPath: 'assets/images/FRMEXIT_Image1_047.gif',
                        label: 'Keluar dan backup database',
                        subtitle: 'Simpan cadangan ZIP terlebih dahulu',
                        onTap: _busy ? null : _backupAndExit,
                      ),
                      const Divider(),
                      _ExitChoiceRow(
                        assetPath: 'assets/images/FRMEXIT_Image2_046.gif',
                        label: 'Keluar',
                        subtitle: 'Tutup aplikasi SIATA Garuda',
                        onTap: _busy ? null : _exitApp,
                      ),
                      const Divider(),
                      _ExitChoiceRow(
                        assetPath: 'assets/images/FRMEXIT_Image3_045.gif',
                        label: 'Kembali ke Siata',
                        subtitle: 'Batalkan dan lanjutkan sesi',
                        onTap: _busy ? null : () => context.pop(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExitChoiceRow extends StatelessWidget {
  const _ExitChoiceRow({
    required this.assetPath,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  final String assetPath;
  final String label;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 68),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SiataSpacing.s4,
            vertical: SiataSpacing.s3,
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: tokens.cardSubtle,
                  borderRadius: BorderRadius.circular(SiataRadius.control),
                  border: Border.all(color: tokens.border),
                ),
                child: Image.asset(
                  assetPath,
                  fit: BoxFit.contain,
                  errorBuilder: (BuildContext _, Object _, StackTrace? _) =>
                      Icon(Icons.exit_to_app_rounded, color: tokens.primary),
                ),
              ),
              const SizedBox(width: SiataSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      label,
                      style: SiataTypography.sm.copyWith(
                        color: tokens.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: SiataTypography.xs.copyWith(
                        color: tokens.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: tokens.textSubtle),
            ],
          ),
        ),
      ),
    );
  }
}
