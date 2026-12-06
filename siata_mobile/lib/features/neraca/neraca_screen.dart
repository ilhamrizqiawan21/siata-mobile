import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format/money.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
import 'neraca_service.dart';

/// Static Garuda Neraca Keuangan view displaying `AMAN`, `DEFISIT`, or
/// `SURPLUS` status cleanly without flashing/blinking animations.
class NeracaScreen extends ConsumerWidget {
  const NeracaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = SiataTokens.of(context);
    final data = ref.watch(neracaDataProvider);

    final (
      SiataStatusTone tone,
      Color bannerBg,
      Color bannerFg,
      IconData icon,
    ) = switch (data.status) {
      NeracaStatus.aman => (
        SiataStatusTone.success,
        tokens.successSoft,
        tokens.success,
        Icons.verified_outlined,
      ),
      NeracaStatus.defisit => (
        SiataStatusTone.danger,
        tokens.dangerSoft,
        tokens.danger,
        Icons.warning_amber_rounded,
      ),
      NeracaStatus.surplus => (
        SiataStatusTone.info,
        tokens.infoSoft,
        tokens.info,
        Icons.trending_up_rounded,
      ),
    };

    return AppScaffold(
      title: 'Neraca Keuangan',
      subtitle: 'Operasional / Balance',
      maxBodyWidth: 680,
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(SiataSpacing.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(SiataSpacing.s4),
                decoration: BoxDecoration(
                  color: bannerBg,
                  borderRadius: BorderRadius.circular(SiataRadius.card),
                  border: Border.all(
                    color: bannerFg.withValues(alpha: 0.45),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  children: <Widget>[
                    SiataStatusChip(
                      label: switch (data.status) {
                        NeracaStatus.aman => 'Aman',
                        NeracaStatus.defisit => 'Defisit',
                        NeracaStatus.surplus => 'Surplus',
                      },
                      tone: tone,
                      icon: icon,
                    ),
                    const SizedBox(height: SiataSpacing.s2),
                    Text(
                      data.statusText,
                      textAlign: TextAlign.center,
                      style: SiataTypography.xl.copyWith(color: bannerFg),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: SiataSpacing.s4),
              SiataSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      'Saldo',
                      style: SiataTypography.base.copyWith(
                        color: tokens.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: SiataSpacing.s3),
                    _valueRow(tokens, 'Tabungan', data.tabungan),
                    const SizedBox(height: SiataSpacing.s2),
                    _valueRow(tokens, 'Bank', data.bank),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: SiataSpacing.s3),
                      child: Divider(),
                    ),
                    _valueRow(tokens, 'Selisih', data.selisih, emphasize: true),
                  ],
                ),
              ),
              const SizedBox(height: SiataSpacing.s4),
              SiataSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      'Pinjaman',
                      style: SiataTypography.base.copyWith(
                        color: tokens.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: SiataSpacing.s3),
                    _valueRow(tokens, 'Total', data.totalPinjam),
                    const SizedBox(height: SiataSpacing.s2),
                    _valueRow(tokens, 'Terbayar', data.terbayar),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: SiataSpacing.s3),
                      child: Divider(),
                    ),
                    _valueRow(
                      tokens,
                      'Tunggakan',
                      data.tunggakan,
                      emphasize: true,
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

  Widget _valueRow(
    SiataTokens tokens,
    String label,
    int value, {
    bool emphasize = false,
  }) {
    final text = value < 0 ? '-${fmtRp(value.abs())}' : fmtRp(value);
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: SiataTypography.sm.copyWith(
              color: emphasize ? tokens.text : tokens.textMuted,
              fontWeight: emphasize ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: SiataSpacing.s3),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: SiataSpacing.s3,
            vertical: SiataSpacing.s2,
          ),
          decoration: BoxDecoration(
            color: tokens.cardSubtle,
            borderRadius: BorderRadius.circular(SiataRadius.control),
            border: Border.all(color: tokens.border),
          ),
          child: Text(
            text,
            style: SiataTypography.base.copyWith(
              color: emphasize ? tokens.primary : tokens.text,
              fontWeight: FontWeight.w700,
              fontFeatures: SiataTypography.tabularFeatures,
            ),
          ),
        ),
      ],
    );
  }
}
