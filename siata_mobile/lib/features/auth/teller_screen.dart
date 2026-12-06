import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/result.dart';
import '../../core/session.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/enter_next_form.dart';
import '../../core/widgets/gradient_header.dart';
import '../../core/widgets/lv_button.dart';
import '../../core/widgets/number_field.dart';
import '../../core/widgets/siata_dialogs.dart';
import 'auth_service.dart';

class TellerScreen extends ConsumerStatefulWidget {
  const TellerScreen({super.key});

  @override
  ConsumerState<TellerScreen> createState() => _TellerScreenState();
}

class _TellerScreenState extends ConsumerState<TellerScreen> {
  final TextEditingController _name = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    attachSelectAll(_focus, _name);
    SessionNotifier.loadLastTeller().then((String last) {
      if (mounted) _name.text = last;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _ok() async {
    final result = ref.read(authServiceProvider).validateTeller(_name.text);
    switch (result) {
      case Ok<String>(:final value):
        await ref.read(sessionProvider.notifier).setTeller(value);
        if (mounted) context.go('/splash');
      case Err<String>(:final judul, :final pesan):
        await showError(context, judul, pesan);
        if (mounted) _focus.requestFocus();
    }
  }

  void _close() {
    ref.read(sessionProvider.notifier).logout();
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final colors = SiataColors.of(context);
    return Scaffold(
      appBar: AppBar(
        foregroundColor: colors.foreColor,
        flexibleSpace: const GradientHeader(height: double.infinity),
        title: const Text('Teller'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Image.asset(
                  'assets/images/FRMTELLER_Picture1_031.jpg',
                  width: 105,
                  height: 105,
                  fit: BoxFit.cover,
                  errorBuilder: (BuildContext c, Object e, StackTrace? s) =>
                      const SizedBox(width: 105, height: 105),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 190,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const Text('Nama Teller/Petugas'),
                      const SizedBox(height: 8),
                      EnterSubmitShortcut(
                        onEnter: _ok,
                        child: TextField(
                          controller: _name,
                          focusNode: _focus,
                          autofocus: true,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (String _) => _ok(),
                          style: const TextStyle(color: Colors.black),
                          cursorColor: Colors.black,
                          decoration: const InputDecoration(
                            isDense: true,
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: LvButton(
                              caption: '&O K',
                              height: 38,
                              onPressed: _ok,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: LvButton(
                              caption: '&Close',
                              height: 38,
                              onPressed: _close,
                            ),
                          ),
                        ],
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
