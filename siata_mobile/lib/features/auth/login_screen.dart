import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format/dates.dart';
import '../../core/result.dart';
import '../../core/session.dart';
import '../../core/widgets/enter_next_form.dart';
import '../../core/widgets/lv_button.dart';
import '../../core/widgets/number_field.dart';
import '../../core/widgets/siata_dialogs.dart';
import 'auth_service.dart';

// Original form size in twips (frmLogin1.frm.txt ClientWidth/ClientHeight).
const double _formW = 6000;
const double _formH = 4530;
const double _bgW = 400;
const double _bgH = 303;
const Color _red = Color(0xFFC00000);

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
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            // Render the background with BoxFit.contain semantics.
            final scale = (box.maxWidth / _bgW) < (box.maxHeight / _bgH)
                ? box.maxWidth / _bgW
                : box.maxHeight / _bgH;
            final w = _bgW * scale;
            final h = _bgH * scale;
            final sx = w / _formW;
            final sy = h / _formH;
            Widget at(
              double l,
              double t,
              double width,
              double height,
              Widget child,
            ) => Positioned(
              left: l * sx,
              top: t * sy,
              width: width * sx,
              height: height * sy,
              child: child,
            );
            final fieldFont = (375 * sy * 0.55).clamp(10.0, 18.0);
            final btnH = 465 * sy;
            final labelStyle = TextStyle(
              color: Colors.white,
              fontSize: (h * 0.035).clamp(10.0, 14.0),
            );
            return Center(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: Center(
                    child: SizedBox(
                      width: w,
                      height: h,
                      child: Stack(
                        clipBehavior: Clip.hardEdge,
                        children: <Widget>[
                          Positioned.fill(
                            child: Image.asset(
                              'assets/images/frmLogin1_frmLogin1_004.jpg',
                              fit: BoxFit.fill,
                              errorBuilder: (
                                BuildContext c,
                                Object e,
                                StackTrace? s,
                              ) => const ColoredBox(color: Colors.black),
                            ),
                          ),
                          at(
                            165,
                            0,
                            480,
                            480,
                            Image.asset(
                              'assets/images/frmLogin1_Image1_008.gif',
                              fit: BoxFit.fill,
                              errorBuilder: (
                                BuildContext c,
                                Object e,
                                StackTrace? s,
                              ) => const SizedBox.shrink(),
                            ),
                          ),
                          at(
                            700,
                            15,
                            3600,
                            450,
                            Align(
                              alignment: Alignment.centerRight,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: <Widget>[
                                    Text(
                                      fmtTglPanjang(_now),
                                      style: labelStyle,
                                    ),
                                    Text(time, style: labelStyle),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          at(
                            3600,
                            1800,
                            2055,
                            375,
                            _field(
                              controller: _user,
                              focus: _userFocus,
                              tip: 'Username',
                              font: fieldFont,
                              action: TextInputAction.next,
                              onSubmitted: (String _) =>
                                  _passFocus.requestFocus(),
                            ),
                          ),
                          at(
                            3600,
                            2539,
                            2055,
                            360,
                            _field(
                              controller: _pass,
                              focus: _passFocus,
                              tip: 'Password',
                              font: fieldFont,
                              obscure: true,
                              action: TextInputAction.done,
                              onSubmitted: (String _) => _login(),
                            ),
                          ),
                          at(
                            3240,
                            3120,
                            1095,
                            465,
                            LvButton(
                              caption: '&Login',
                              height: btnH,
                              fontSize: (btnH * 0.45).clamp(10.0, 14.0),
                              onPressed: _login,
                            ),
                          ),
                          at(
                            4560,
                            3120,
                            1095,
                            465,
                            LvButton(
                              caption: '&Cancel',
                              height: btnH,
                              fontSize: (btnH * 0.45).clamp(10.0, 14.0),
                              onPressed: () => SystemNavigator.pop(),
                            ),
                          ),
                          Positioned(
                            right: 8 + 0.0,
                            top: 3680 * sy,
                            child: Tooltip(
                              message: 'Bantuan',
                              child: GestureDetector(
                                onTap: () => showInfo(
                                  context,
                                  'Login',
                                  'Username : admin\nPassword : admin\nuntuk ganti Password\nubah di PENGATURAN',
                                ),
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: const BoxDecoration(
                                    color: _red,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.question_mark,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          at(
                            0,
                            4200,
                            _formW,
                            300,
                            Container(
                              color: _red,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              alignment: Alignment.centerRight,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  instansi,
                                  style: const TextStyle(
                                    color: Color(0xFFFFFF00),
                                    fontWeight: FontWeight.w900,
                                    fontStyle: FontStyle.italic,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required FocusNode focus,
    required String tip,
    required double font,
    required TextInputAction action,
    required ValueChanged<String> onSubmitted,
    bool obscure = false,
  }) {
    return Tooltip(
      message: tip,
      child: ColoredBox(
        color: Colors.white,
        child: Align(
          alignment: Alignment.center,
          child: EnterSubmitShortcut(
            onEnter: () => onSubmitted(controller.text),
            child: TextField(
              controller: controller,
              focusNode: focus,
              obscureText: obscure,
              textInputAction: action,
              onSubmitted: onSubmitted,
              style: TextStyle(color: Colors.black, fontSize: font),
              cursorColor: Colors.black,
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 4),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
