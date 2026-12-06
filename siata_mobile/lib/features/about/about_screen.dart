import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/session.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = SiataTokens.of(context);
    final setting = ref.watch(settingRowProvider).value;
    final instansi = (setting?.instansi ?? '').trim().isNotEmpty
        ? setting!.instansi
        : 'SIATA';
    final teller = ref.watch(sessionProvider).teller ?? '-';

    return AppScaffold(
      title: 'About',
      subtitle: 'Operasional / Informasi',
      maxBodyWidth: 520,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(SiataSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SiataSectionCard(
              padding: const EdgeInsets.all(SiataSpacing.s6),
              child: Column(
                children: <Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(SiataRadius.card),
                    child: Image.asset(
                      'assets/images/LOGO SIATA.jpg',
                      width: 96,
                      height: 96,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: SiataSpacing.s4),
                  Text(
                    'SIATA Garuda',
                    style: SiataTypography.xl.copyWith(color: tokens.text),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'About SIATA ver. 1.0.0',
                    style: SiataTypography.sm.copyWith(
                      color: tokens.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: SiataSpacing.s3),
                  Text(
                    'Sebuah aplikasi yang berfungsi membantu pengelolaan tabungan sekolah',
                    textAlign: TextAlign.center,
                    style: SiataTypography.sm.copyWith(color: tokens.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: SiataSpacing.s4),
            SiataSectionCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: const <Widget>[
                  _InfoRow(
                    label: 'Platform',
                    value: 'Android & iOS · Penyimpanan lokal',
                  ),
                  Divider(),
                  _InfoRow(label: 'Versi', value: '1.0.0'),
                ],
              ),
            ),
            const SizedBox(height: SiataSpacing.s3),
            SiataSectionCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: <Widget>[
                  _InfoRow(label: 'Instansi', value: instansi),
                  const Divider(),
                  _InfoRow(label: 'Teller', value: teller),
                ],
              ),
            ),
            const SizedBox(height: SiataSpacing.s5),
            SiataButton(
              label: 'Close',
              variant: SiataButtonVariant.secondary,
              icon: Icons.close_rounded,
              fullWidth: true,
              onPressed: () => context.pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SiataSpacing.s4,
        vertical: SiataSpacing.s3,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: SiataTypography.xs.copyWith(
                color: tokens.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: SiataTypography.sm.copyWith(
                color: tokens.text,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
