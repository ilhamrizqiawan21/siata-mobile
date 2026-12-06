import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/result.dart';
import '../../core/session.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
import '../../core/widgets/enter_next_form.dart';
import '../../core/widgets/number_field.dart';
import '../../core/widgets/siata_dialogs.dart';
import 'auth_service.dart';
import '../../core/widgets/upper_case_formatter.dart';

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
    final tokens = SiataTokens.of(context);
    return AppScaffold(
      title: 'SIATA Garuda',
      subtitle: 'Operasional / Akses',
      showBackButton: false,
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(SiataSpacing.s4),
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
                  child: SiataSectionCard(
                    padding: const EdgeInsets.all(SiataSpacing.s6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(
                                SiataRadius.card,
                              ),
                              child: Image.asset(
                                'assets/images/FRMTELLER_Picture1_031.jpg',
                                width: 64,
                                height: 64,
                                fit: BoxFit.cover,
                                errorBuilder:
                                    (BuildContext c, Object e, StackTrace? s) =>
                                        Container(
                                          width: 64,
                                          height: 64,
                                          color: tokens.primarySoft,
                                          child: Icon(
                                            Icons.badge_outlined,
                                            color: tokens.primary,
                                            size: 28,
                                          ),
                                        ),
                              ),
                            ),
                            const SizedBox(width: SiataSpacing.s4),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'Mulai sesi teller',
                                    style: SiataTypography.xl.copyWith(
                                      color: tokens.text,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Nama petugas akan tercatat pada transaksi.',
                                    style: SiataTypography.xs.copyWith(
                                      color: tokens.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: SiataSpacing.s5),
                        EnterSubmitShortcut(
                          onEnter: _ok,
                          child: SiataTextField(
                            label: 'Nama Teller/Petugas',
                            controller: _name,
                            inputFormatters: upperCaseInput,
                            focusNode: _focus,
                            autofocus: true,
                            hintText: 'Contoh: Dewi Lestari',
                            textInputAction: TextInputAction.done,
                            onSubmitted: (String _) => _ok(),
                          ),
                        ),
                        const SizedBox(height: SiataSpacing.s5),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: SiataButton(
                                label: 'Close',
                                variant: SiataButtonVariant.secondary,
                                onPressed: _close,
                              ),
                            ),
                            const SizedBox(width: SiataSpacing.s3),
                            Expanded(
                              child: SiataButton(label: 'O K', onPressed: _ok),
                            ),
                          ],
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
    );
  }
}
