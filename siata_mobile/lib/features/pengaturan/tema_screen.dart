import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/prefs/theme_mode_pref.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/aura_themes.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
import '../tabungan/tampilan_panel.dart';
import '../tabungan/transaksi_service.dart';
import 'pengaturan_service.dart';

class TemaScreen extends ConsumerWidget {
  const TemaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = SiataTokens.of(context);
    final setting = ref.watch(settingRowProvider).value;
    final currentPreset = auraByName(setting?.skin);
    final themeMode = ref.watch(themeModeProvider);
    final hasCustom = hasCustomLegacyColors(setting);

    return AppScaffold(
      title: 'Thema',
      subtitle: 'Operasional / Pengaturan',
      maxBodyWidth: 680,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(SiataSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Mode tampilan',
              style: SiataTypography.sm.copyWith(
                color: tokens.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: SiataSpacing.s2),
            SiataSectionCard(
              padding: const EdgeInsets.all(SiataSpacing.s2),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: _ModeChoice(
                      label: 'Sistem',
                      icon: Icons.brightness_auto_outlined,
                      selected: themeMode == ThemeMode.system,
                      onTap: () => ref
                          .read(themeModeProvider.notifier)
                          .setMode(ThemeMode.system),
                    ),
                  ),
                  const SizedBox(width: SiataSpacing.s2),
                  Expanded(
                    child: _ModeChoice(
                      label: 'Terang',
                      icon: Icons.light_mode_outlined,
                      selected: themeMode == ThemeMode.light,
                      onTap: () => ref
                          .read(themeModeProvider.notifier)
                          .setMode(ThemeMode.light),
                    ),
                  ),
                  const SizedBox(width: SiataSpacing.s2),
                  Expanded(
                    child: _ModeChoice(
                      label: 'Gelap',
                      icon: Icons.dark_mode_outlined,
                      selected: themeMode == ThemeMode.dark,
                      onTap: () => ref
                          .read(themeModeProvider.notifier)
                          .setMode(ThemeMode.dark),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: SiataSpacing.s5),
            Text(
              'Preset aktif',
              style: SiataTypography.sm.copyWith(
                color: tokens.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: SiataSpacing.s2),
            SiataSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: currentPreset.primary,
                          borderRadius: BorderRadius.circular(
                            SiataRadius.control,
                          ),
                        ),
                      ),
                      const SizedBox(width: SiataSpacing.s3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              currentPreset.name,
                              style: SiataTypography.lg.copyWith(
                                color: tokens.text,
                              ),
                            ),
                            Text(
                              currentPreset.name == defaultSkin
                                  ? 'Identitas SIATA Garuda (Default)'
                                  : 'Preset klasik Aura',
                              style: SiataTypography.xs.copyWith(
                                color: tokens.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (currentPreset.name == defaultSkin)
                        const SiataStatusChip(
                          label: 'Default',
                          tone: SiataStatusTone.info,
                        ),
                    ],
                  ),
                  const SizedBox(height: SiataSpacing.s4),
                  Text(
                    'Skin',
                    style: SiataTypography.xs.copyWith(
                      color: tokens.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: SiataSpacing.s2),
                  Wrap(
                    spacing: SiataSpacing.s2,
                    runSpacing: SiataSpacing.s2,
                    children: <Widget>[
                      for (final preset in allSkinPresets)
                        _SkinChip(
                          preset: preset,
                          selected: preset.name == currentPreset.name,
                          onTap: () => ref
                              .read(pengaturanServiceProvider)
                              .updateSkin(preset.name),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: SiataSpacing.s5),
            Text(
              'Warna identitas & Kontras',
              style: SiataTypography.sm.copyWith(
                color: tokens.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: SiataSpacing.s2),
            SiataSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _ColorInfoRow(
                    swatch: tokens.primary,
                    label: 'Primary',
                    detail: currentPreset.name == defaultSkin
                        ? 'Merah Garuda · #${tokens.primary.toARGB32().toRadixString(16).substring(2).toUpperCase()}'
                        : '${currentPreset.name} · #${tokens.primary.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
                  ),
                  const SizedBox(height: SiataSpacing.s3),
                  _ColorInfoRow(
                    swatch: tokens.text,
                    label: 'Kontras teks',
                    detail: 'Warna teks dan permukaan diturunkan dari tema.',
                  ),
                  if (hasCustom) ...<Widget>[
                    const SizedBox(height: SiataSpacing.s4),
                    const SiataStatusChip(
                      label: 'Warna kustom aktif dipertahankan',
                      tone: SiataStatusTone.warning,
                    ),
                    const SizedBox(height: SiataSpacing.s2),
                    SiataButton(
                      label: 'Reset ke Bawaan Skin',
                      variant: SiataButtonVariant.secondary,
                      minHeight: SiataSizes.compactButtonHeight,
                      onPressed: () async {
                        await ref
                            .read(transaksiServiceProvider)
                            .resetTampilan();
                        if (context.mounted) {
                          await showSiataToast(
                            context,
                            'Warna dikembalikan ke preset ${currentPreset.name}',
                            tone: SiataStatusTone.success,
                          );
                        }
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: SiataSpacing.s5),
            SiataSectionCard(
              padding: EdgeInsets.zero,
              child: Theme(
                data: Theme.of(context)
                    .copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  title: Text(
                    'Kustomisasi warna lanjutan',
                    style: SiataTypography.sm.copyWith(
                      color: tokens.text,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'BGCOLOR, GRACOLOR, FORMCOLOR & animasi legacy',
                    style: SiataTypography.xs.copyWith(color: tokens.textMuted),
                  ),
                  children: const <Widget>[
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        SiataSpacing.s3,
                        0,
                        SiataSpacing.s3,
                        SiataSpacing.s3,
                      ),
                      child: TampilanPanel(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeChoice extends StatelessWidget {
  const _ModeChoice({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(SiataRadius.control),
      child: AnimatedContainer(
        duration: SiataMotion.duration(context),
        constraints: const BoxConstraints(minHeight: SiataSizes.touchTarget),
        padding: const EdgeInsets.symmetric(
          horizontal: SiataSpacing.s2,
          vertical: SiataSpacing.s2,
        ),
        decoration: BoxDecoration(
          color: selected ? tokens.primarySoft : Colors.transparent,
          borderRadius: BorderRadius.circular(SiataRadius.control),
          border: Border.all(
            color: selected ? tokens.primary : Colors.transparent,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              icon,
              size: 18,
              color: selected ? tokens.primary : tokens.textMuted,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SiataTypography.xs.copyWith(
                color: selected ? tokens.primary : tokens.text,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkinChip extends StatelessWidget {
  const _SkinChip({
    required this.preset,
    required this.selected,
    required this.onTap,
  });

  final AuraTheme preset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(SiataRadius.control),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: SiataSpacing.s3,
          vertical: SiataSpacing.s2,
        ),
        decoration: BoxDecoration(
          color: selected ? tokens.primarySoft : tokens.cardSubtle,
          borderRadius: BorderRadius.circular(SiataRadius.control),
          border: Border.all(
            color: selected ? tokens.primary : tokens.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: preset.primary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: SiataSpacing.s2),
            Text(
              preset.name,
              style: SiataTypography.xs.copyWith(
                color: selected ? tokens.primary : tokens.text,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorInfoRow extends StatelessWidget {
  const _ColorInfoRow({
    required this.swatch,
    required this.label,
    required this.detail,
  });

  final Color swatch;
  final String label;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    return Row(
      children: <Widget>[
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: swatch,
            borderRadius: BorderRadius.circular(SiataRadius.control),
            border: Border.all(color: tokens.border),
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
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                detail,
                style: SiataTypography.xs.copyWith(color: tokens.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
