import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format/dates.dart';
import '../../core/result.dart';
import '../../core/session.dart';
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

  @override
  void initState() {
    super.initState();
    _userFocus.addListener(() => _selectAllOnFocus(_userFocus, _user));
    _passFocus.addListener(() => _selectAllOnFocus(_passFocus, _pass));
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer _) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  void _selectAllOnFocus(FocusNode node, TextEditingController c) {
    if (node.hasFocus) {
      c.selection = TextSelection(baseOffset: 0, extentOffset: c.text.length);
    }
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
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final instansi = ref.watch(instansiProvider).value ?? '';
    final time = '${_two(_now.hour)}:${_two(_now.minute)}:${_two(_now.second)}';
    const white = TextStyle(color: Colors.white, fontSize: 13);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Image.asset(
            'assets/images/frmLogin1_frmLogin1_004.jpg',
            fit: BoxFit.cover,
            errorBuilder: (BuildContext c, Object e, StackTrace? s) =>
                const ColoredBox(color: Colors.black),
          ),
          SafeArea(
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Text(fmtTglPanjang(_now), style: white),
                        Text(time, style: white),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            Image.asset(
                              'assets/images/frmLogin1_Image1_008.gif',
                              width: 90,
                              errorBuilder: (
                                BuildContext c,
                                Object e,
                                StackTrace? s,
                              ) => const SizedBox(width: 90),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: _form(context)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                  width: double.infinity,
                  color: const Color(0xFFC00000),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: Text(
                    instansi,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: Color(0xFFFFFF00),
                      fontWeight: FontWeight.bold,
                      fontStyle: FontStyle.italic,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _form(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _field(
          controller: _user,
          focus: _userFocus,
          hint: 'Username',
          icon: Icons.person,
          action: TextInputAction.next,
          onSubmitted: (String _) => _passFocus.requestFocus(),
        ),
        const SizedBox(height: 12),
        _field(
          controller: _pass,
          focus: _passFocus,
          hint: 'Password',
          icon: Icons.lock,
          obscure: true,
          action: TextInputAction.done,
          onSubmitted: (String _) => _login(),
        ),
        const SizedBox(height: 16),
        Row(
          children: <Widget>[
            Expanded(
              child: ElevatedButton(
                onPressed: _login,
                child: const Text('Login'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                onPressed: () => SystemNavigator.pop(),
                child: const Text('Cancel'),
              ),
            ),
            IconButton(
              tooltip: 'Bantuan',
              icon: const Icon(Icons.help_outline, color: Colors.white),
              onPressed: () => showInfo(
                context,
                'Login',
                'Username : admin\nPassword : admin\nuntuk ganti Password\nubah di PENGATURAN',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _field({
    required TextEditingController controller,
    required FocusNode focus,
    required String hint,
    required IconData icon,
    required TextInputAction action,
    required ValueChanged<String> onSubmitted,
    bool obscure = false,
  }) {
    return TextField(
      controller: controller,
      focusNode: focus,
      obscureText: obscure,
      textInputAction: action,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xFFC00000)),
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        border: InputBorder.none,
      ),
    );
  }
}
