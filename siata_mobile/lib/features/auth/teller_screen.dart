import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/result.dart';
import '../../core/session.dart';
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
    _focus.addListener(() {
      if (_focus.hasFocus) {
        _name.selection = TextSelection(
          baseOffset: 0,
          extentOffset: _name.text.length,
        );
      }
    });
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
    return Scaffold(
      appBar: AppBar(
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
                  width: 180,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const Text('Nama Teller/Petugas'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _name,
                        focusNode: _focus,
                        autofocus: true,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (String _) => _ok(),
                        decoration: const InputDecoration(
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _ok,
                              child: const Text('O K'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _close,
                              child: const Text('Close'),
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
