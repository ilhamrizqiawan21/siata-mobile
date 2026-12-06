import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gradient_header.dart';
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
      ref.invalidate(databaseProvider);
      if (!mounted) return;
      if (res case Err<Object>(:final judul, :final pesan)) {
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
    final colors = SiataColors.of(context);
    return Scaffold(
      appBar: AppBar(
        foregroundColor: colors.foreColor,
        flexibleSpace: const GradientHeader(height: double.infinity),
        automaticallyImplyLeading: false,
        title: const Text('Apa yang akan anda lakukan?'),
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  alignment: WrapAlignment.center,
                  children: <Widget>[
                    _ExitChoiceCard(
                      assetPath: 'assets/images/FRMEXIT_Image1_047.gif',
                      label: 'Keluar dan backup database',
                      onTap: _busy ? null : _backupAndExit,
                    ),
                    _ExitChoiceCard(
                      assetPath: 'assets/images/FRMEXIT_Image2_046.gif',
                      label: 'Keluar',
                      onTap: _busy ? null : _exitApp,
                    ),
                    _ExitChoiceCard(
                      assetPath: 'assets/images/FRMEXIT_Image3_045.gif',
                      label: 'Kembali ke Siata',
                      onTap: _busy ? null : () => context.pop(),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            color: const Color(0xFF000080),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: const Text(
              'SIATA Garuda',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExitChoiceCard extends StatelessWidget {
  const _ExitChoiceCard({
    required this.assetPath,
    required this.label,
    required this.onTap,
  });

  final String assetPath;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Card(
        elevation: 2,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Image.asset(
                  assetPath,
                  width: 56,
                  height: 56,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 10),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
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
