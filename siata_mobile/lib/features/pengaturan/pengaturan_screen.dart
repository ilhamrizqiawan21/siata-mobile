import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format/money.dart';
import '../../core/prefs/theme_mode_pref.dart';
import '../../core/result.dart';
import '../../core/session.dart';
import '../../core/theme/aura_themes.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
import '../../core/widgets/enter_next_form.dart';
import '../../core/widgets/money_field.dart';
import '../../core/widgets/number_field.dart';
import '../../core/widgets/siata_dialogs.dart';
import 'ganti_password.dart';
import 'pengaturan_service.dart';

class PengaturanScreen extends ConsumerStatefulWidget {
  const PengaturanScreen({super.key});

  @override
  ConsumerState<PengaturanScreen> createState() => _PengaturanScreenState();
}

class _PengaturanScreenState extends ConsumerState<PengaturanScreen> {
  final TextEditingController _instansiCtrl = TextEditingController();
  final TextEditingController _alamatCtrl = TextEditingController();
  final TextEditingController _telponCtrl = TextEditingController();
  final TextEditingController _admCtrl = TextEditingController(text: '5');
  final TextEditingController _simSaldoCtrl = TextEditingController(
    text: '100.000',
  );

  final TextEditingController _userCtrl = TextEditingController();
  final TextEditingController _oldPassCtrl = TextEditingController();
  final TextEditingController _newPassCtrl = TextEditingController();
  final TextEditingController _repeatPassCtrl = TextEditingController();

  String _skin = defaultSkin;
  String _logoPath = '';
  bool _loaded = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final row = await ref.read(pengaturanServiceProvider).currentSetting();
    final sessionUser = ref.read(sessionProvider).username ?? 'ADMIN';
    if (!mounted) return;
    setState(() {
      _instansiCtrl.text = row?.instansi ?? 'SIATA';
      _alamatCtrl.text = row?.alamat ?? '';
      _telponCtrl.text = row?.telpon ?? '';
      _admCtrl.text = '${row?.adm ?? 5}';
      _logoPath = row?.logo ?? '';
      _skin = auraByName(row?.skin).name;
      _userCtrl.text = sessionUser;
      _loaded = true;
    });
  }

  @override
  void dispose() {
    _instansiCtrl.dispose();
    _alamatCtrl.dispose();
    _telponCtrl.dispose();
    _admCtrl.dispose();
    _simSaldoCtrl.dispose();
    _userCtrl.dispose();
    _oldPassCtrl.dispose();
    _newPassCtrl.dispose();
    _repeatPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _gantiLogo() async {
    final res = await ref.read(pengaturanServiceProvider).pickAndSaveLogo();
    if (!mounted || res == null) return;
    switch (res) {
      case Err<String>(:final judul, :final pesan):
        await showError(context, judul, pesan);
      case Ok<String>(:final value):
        setState(() => _logoPath = value);
        await showSiataToast(
          context,
          'Logo berhasil diperbarui',
          tone: SiataStatusTone.success,
        );
    }
  }

  Future<void> _save({required bool closeAfter}) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final svc = ref.read(pengaturanServiceProvider);

      final hasPassInput =
          _oldPassCtrl.text.isNotEmpty ||
          _newPassCtrl.text.isNotEmpty ||
          _repeatPassCtrl.text.isNotEmpty;
      if (hasPassInput) {
        final passRes = await svc.changePassword(
          username: _userCtrl.text,
          oldPassword: _oldPassCtrl.text,
          newPassword: _newPassCtrl.text,
          repeatPassword: _repeatPassCtrl.text,
        );
        if (!mounted) return;
        switch (passRes) {
          case Err<void>(:final judul, :final pesan):
            await showError(context, judul, pesan);
            return;
          case Ok<void>():
            _oldPassCtrl.clear();
            _newPassCtrl.clear();
            _repeatPassCtrl.clear();
            await showInfo(context, 'Sukses', 'Password berhasil diganti');
        }
      }

      final adm = int.tryParse(_admCtrl.text.trim()) ?? 0;
      final res = await svc.saveProfile(
        instansi: _instansiCtrl.text,
        alamat: _alamatCtrl.text,
        telpon: _telponCtrl.text,
        adm: adm,
        skin: _skin,
      );
      if (!mounted) return;
      switch (res) {
        case Err<void>(:final judul, :final pesan):
          await showError(context, judul, pesan);
          return;
        case Ok<void>():
          if (closeAfter && mounted) {
            context.pop();
          } else if (mounted) {
            await showSiataToast(
              context,
              'Pengaturan tersimpan',
              tone: SiataStatusTone.success,
            );
          }
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _openChangePasswordDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: const Text('Ganti Password'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SingleChildScrollView(
              child: GantiPasswordFields(
                usernameController: _userCtrl,
                oldPasswordController: _oldPassCtrl,
                newPasswordController: _newPassCtrl,
                repeatPasswordController: _repeatPassCtrl,
              ),
            ),
          ),
          actions: <Widget>[
            SiataButton(
              label: 'Batal',
              variant: SiataButtonVariant.secondary,
              onPressed: () {
                _oldPassCtrl.clear();
                _newPassCtrl.clear();
                _repeatPassCtrl.clear();
                Navigator.of(ctx).pop();
              },
            ),
            SiataButton(
              label: 'Simpan',
              onPressed: () async {
                final passRes = await ref
                    .read(pengaturanServiceProvider)
                    .changePassword(
                      username: _userCtrl.text,
                      oldPassword: _oldPassCtrl.text,
                      newPassword: _newPassCtrl.text,
                      repeatPassword: _repeatPassCtrl.text,
                    );
                if (!ctx.mounted) return;
                switch (passRes) {
                  case Err<void>(:final judul, :final pesan):
                    await showError(ctx, judul, pesan);
                  case Ok<void>():
                    _oldPassCtrl.clear();
                    _newPassCtrl.clear();
                    _repeatPassCtrl.clear();
                    await showInfo(ctx, 'Sukses', 'Password berhasil diganti');
                    if (ctx.mounted) Navigator.of(ctx).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    final themeMode = ref.watch(themeModeProvider);
    final hasFileLogo = _logoPath.isNotEmpty && File(_logoPath).existsSync();
    final adm = int.tryParse(_admCtrl.text.trim()) ?? 0;
    final saldo = parseRp(_simSaldoCtrl.text);
    // TODO(spec): FrmOptions simulation computes percentage while
    // TransaksiService deducts SETTING.ADM as fixed rupiah on full withdrawal.
    final potongan = (saldo * adm) ~/ 100;
    final saldoAkhir = saldo - potongan;

    return AppScaffold(
      title: 'Pengaturan',
      subtitle: 'Operasional / Pengaturan',
      maxBodyWidth: 680,
      body: !_loaded
          ? const Padding(
              padding: EdgeInsets.all(SiataSpacing.s4),
              child: SiataStateView(
                kind: SiataEmptyKind.loading,
                title: 'Memuat pengaturan...',
              ),
            )
          : EnterNextForm(
              onSubmit: () => _save(closeAfter: false),
              child: Column(
                children: <Widget>[
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(SiataSpacing.s4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            'Identitas instansi',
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
                                      width: 72,
                                      height: 72,
                                      decoration: BoxDecoration(
                                        color: tokens.cardSubtle,
                                        border: Border.all(
                                          color: tokens.border,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          SiataRadius.control,
                                        ),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: hasFileLogo
                                          ? Image.file(
                                              File(_logoPath),
                                              fit: BoxFit.contain,
                                            )
                                          : Image.asset(
                                              'assets/images/LOGO SIATA.jpg',
                                              fit: BoxFit.contain,
                                            ),
                                    ),
                                    const SizedBox(width: SiataSpacing.s4),
                                    Expanded(
                                      child: SiataButton(
                                        label: 'Ganti Logo',
                                        variant: SiataButtonVariant.secondary,
                                        icon: Icons.image_outlined,
                                        onPressed: _gantiLogo,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: SiataSpacing.s4),
                                SiataTextField(
                                  label: 'INSTANSI',
                                  controller: _instansiCtrl,
                                  textInputAction: TextInputAction.next,
                                ),
                                const SizedBox(height: SiataSpacing.s3),
                                SiataTextField(
                                  label: 'ALAMAT',
                                  controller: _alamatCtrl,
                                  textInputAction: TextInputAction.next,
                                ),
                                const SizedBox(height: SiataSpacing.s3),
                                SiataTextField(
                                  label: 'Telpon',
                                  controller: _telponCtrl,
                                  textInputAction: TextInputAction.next,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: SiataSpacing.s5),
                          Text(
                            'Administrasi & Potongan',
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
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: <Widget>[
                                    Expanded(
                                      child: NumberField(
                                        controller: _admCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'ADM',
                                          isDense: true,
                                        ),
                                        textInputAction: TextInputAction.next,
                                        onChanged: (_) => setState(() {}),
                                      ),
                                    ),
                                    const SizedBox(width: SiataSpacing.s2),
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      child: Text(
                                        '%',
                                        style: SiataTypography.base.copyWith(
                                          color: tokens.text,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: SiataSpacing.s2),
                                Text(
                                  'Biaya administrasi saat pengambilan/penarikan tabungan. Jika tidak ada biaya isi potongan dengan 0 (nol)',
                                  style: SiataTypography.xs.copyWith(
                                    color: tokens.textMuted,
                                  ),
                                ),
                                const SizedBox(height: SiataSpacing.s4),
                                Text(
                                  'Simulasi/Contoh Potongan',
                                  style: SiataTypography.sm.copyWith(
                                    color: tokens.text,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: SiataSpacing.s2),
                                MoneyField(
                                  controller: _simSaldoCtrl,
                                  labelText: 'Saldo Tabungan',
                                  onChanged: (_) => setState(() {}),
                                ),
                                const SizedBox(height: SiataSpacing.s3),
                                Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        'Besar Potongan',
                                        style: SiataTypography.xs.copyWith(
                                          color: tokens.textMuted,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: SiataSpacing.s2),
                                    Text(
                                      'Rp ${fmtRp(potongan)}',
                                      style: SiataTypography.sm.copyWith(
                                        color: tokens.text,
                                        fontFeatures:
                                            SiataTypography.tabularFeatures,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: SiataSpacing.s1),
                                Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        'Saldo Akhir',
                                        style: SiataTypography.sm.copyWith(
                                          color: tokens.text,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: SiataSpacing.s2),
                                    Text(
                                      'Rp ${fmtRp(saldoAkhir)}',
                                      style: SiataTypography.sm.copyWith(
                                        color: tokens.primary,
                                        fontWeight: FontWeight.w700,
                                        fontFeatures:
                                            SiataTypography.tabularFeatures,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: SiataSpacing.s5),
                          Text(
                            'Keamanan & Tampilan',
                            style: SiataTypography.sm.copyWith(
                              color: tokens.textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: SiataSpacing.s2),
                          SiataSectionCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: <Widget>[
                                SiataMenuTile(
                                  title: 'Ganti Password',
                                  subtitle: 'Akun aktif: ${_userCtrl.text}',
                                  icon: Icons.lock_outline_rounded,
                                  onTap: _openChangePasswordDialog,
                                ),
                                const Divider(),
                                SiataMenuTile(
                                  title: 'Thema / Skin',
                                  subtitle:
                                      '$_skin · ${ThemeModePref.label(themeMode)}',
                                  icon: Icons.palette_outlined,
                                  onTap: () => context.push('/tema'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: tokens.card,
                      border: Border(top: BorderSide(color: tokens.border)),
                    ),
                    padding: const EdgeInsets.all(SiataSpacing.s3),
                    child: SafeArea(
                      top: false,
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: SiataButton(
                              label: 'Apply',
                              variant: SiataButtonVariant.secondary,
                              onPressed: _saving
                                  ? null
                                  : () => _save(closeAfter: false),
                            ),
                          ),
                          const SizedBox(width: SiataSpacing.s3),
                          Expanded(
                            child: SiataButton(
                              label: 'OK',
                              loading: _saving,
                              onPressed: _saving
                                  ? null
                                  : () => _save(closeAfter: true),
                            ),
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
