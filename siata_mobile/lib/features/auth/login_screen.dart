import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format/dates.dart';
import '../../core/prefs/theme_mode_pref.dart';
import '../../core/result.dart';
import '../../core/session.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
import '../../core/widgets/enter_next_form.dart';
import '../../core/widgets/number_field.dart';
import '../../core/widgets/siata_dialogs.dart';
import 'auth_service.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _user = TextEditingController();
  final TextEditingController _pass = TextEditingController();
  final FocusNode _userFocus = FocusNode();
  final FocusNode _passFocus = FocusNode();
  late final Timer _timer;
  DateTime _now = DateTime.now();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    attachSelectAll(_userFocus, _user);
    attachSelectAll(_passFocus, _pass);
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer _) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _user.dispose();
    _pass.dispose();
    _userFocus.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      final result = await ref
          .read(authServiceProvider)
          .login(_user.text, _pass.text);
      if (!mounted) return;
      switch (result) {
        case Ok<String>(:final value):
          ref.read(sessionProvider.notifier).login(value);
          context.go('/teller');
        case Err<String>(:final judul, :final pesan):
          await showError(context, judul, pesan);
          if (!mounted) return;
          if (pesan == 'Maaf, Password anda salah!') {
            _passFocus.requestFocus();
            _pass.selection = TextSelection(
              baseOffset: 0,
              extentOffset: _pass.text.length,
            );
          } else {
            _userFocus.requestFocus();
          }
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  Future<void> _cycleThemeMode() async {
    final cur = ref.read(themeModeProvider);
    final next = switch (cur) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    await ref.read(themeModeProvider.notifier).setMode(next);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    final instansi = ref.watch(instansiProvider).value ?? '';
    final subtitleInstansi = instansi.trim().isNotEmpty
        ? '$instansi · Sistem Informasi Administrasi Tabungan'
        : 'Sistem Informasi Administrasi Tabungan';
    final time = '${_two(_now.hour)}:${_two(_now.minute)}:${_two(_now.second)}';
    final themeMode = ref.watch(themeModeProvider);
    final themeIcon = switch (themeMode) {
      ThemeMode.light => Icons.light_mode_outlined,
      ThemeMode.dark => Icons.dark_mode_outlined,
      ThemeMode.system => Icons.brightness_auto_outlined,
    };

    return AppScaffold(
      title: 'SIATA Garuda',
      subtitle: 'Operasional / Akses',
      showBackButton: false,
      actions: <Widget>[
        IconButton(
          tooltip: 'Mode tema: ${ThemeModePref.label(themeMode)}',
          icon: Icon(themeIcon, color: tokens.text),
          onPressed: _cycleThemeMode,
        ),
      ],
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(SiataSpacing.s4),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (box.maxHeight - SiataSpacing.s8).clamp(
                  0,
                  double.infinity,
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: SiataBreakpoints.authMaxWidth,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      SiataSectionCard(
                        padding: const EdgeInsets.all(SiataSpacing.s6),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    SiataRadius.control,
                                  ),
                                  child: Image.asset(
                                    'assets/images/LOGO SIATA.jpg',
                                    width: 48,
                                    height: 48,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (
                                          BuildContext c,
                                          Object e,
                                          StackTrace? s,
                                        ) => Container(
                                          width: 48,
                                          height: 48,
                                          color: tokens.primarySoft,
                                          child: Icon(
                                            Icons.account_balance_rounded,
                                            color: tokens.primary,
                                          ),
                                        ),
                                  ),
                                ),
                                const SizedBox(width: SiataSpacing.s3),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        'Selamat datang',
                                        style: SiataTypography.display2xl
                                            .copyWith(color: tokens.text),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        subtitleInstansi,
                                        style: SiataTypography.xs.copyWith(
                                          color: tokens.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: SiataSpacing.s6),
                            EnterSubmitShortcut(
                              onEnter: () => _passFocus.requestFocus(),
                              child: SiataTextField(
                                label: 'Username',
                                controller: _user,
                                focusNode: _userFocus,
                                hintText: 'ADMIN',
                                textInputAction: TextInputAction.next,
                                onSubmitted: (String _) =>
                                    _passFocus.requestFocus(),
                              ),
                            ),
                            const SizedBox(height: SiataSpacing.s4),
                            EnterSubmitShortcut(
                              onEnter: _login,
                              child: SiataTextField(
                                label: 'Password',
                                controller: _pass,
                                focusNode: _passFocus,
                                hintText: '••••••',
                                obscureText: true,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (String _) => _login(),
                              ),
                            ),
                            const SizedBox(height: SiataSpacing.s5),
                            SiataButton(
                              label: 'Login',
                              fullWidth: true,
                              loading: _submitting,
                              onPressed: _login,
                            ),
                            const SizedBox(height: SiataSpacing.s3),
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: SiataSpacing.s2,
                              runSpacing: SiataSpacing.s2,
                              children: <Widget>[
                                SiataButton(
                                  label: 'Bantuan login',
                                  variant: SiataButtonVariant.ghost,
                                  icon: Icons.help_outline_rounded,
                                  minHeight: SiataSizes.compactButtonHeight,
                                  onPressed: () => showInfo(
                                    context,
                                    'Login',
                                    'Username : admin\nPassword : admin\nuntuk ganti Password\nubah di PENGATURAN',
                                  ),
                                ),
                                SiataButton(
                                  label: 'Cancel',
                                  variant: SiataButtonVariant.secondary,
                                  minHeight: SiataSizes.compactButtonHeight,
                                  onPressed: () => SystemNavigator.pop(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: SiataSpacing.s3),
                      Text(
                        '${fmtTglPanjang(_now)} · $time',
                        textAlign: TextAlign.center,
                        style: SiataTypography.xs.copyWith(
                          color: tokens.textMuted,
                          fontFeatures: SiataTypography.tabularFeatures,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
