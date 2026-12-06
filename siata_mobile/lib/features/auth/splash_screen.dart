import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1500), _goHome);
  }

  void _goHome() {
    if (!mounted) return;
    context.go('/home');
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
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
                    padding: const EdgeInsets.all(SiataSpacing.s8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(SiataRadius.card),
                          child: Image.asset(
                            'assets/images/LOGO SIATA.jpg',
                            width: 88,
                            height: 88,
                            fit: BoxFit.cover,
                            errorBuilder:
                                (BuildContext c, Object e, StackTrace? s) =>
                                    Container(
                                      width: 88,
                                      height: 88,
                                      color: tokens.primarySoft,
                                      child: Icon(
                                        Icons.account_balance_rounded,
                                        size: 40,
                                        color: tokens.primary,
                                      ),
                                    ),
                          ),
                        ),
                        const SizedBox(height: SiataSpacing.s4),
                        Text(
                          'SIATA Garuda',
                          textAlign: TextAlign.center,
                          style: SiataTypography.display2xl.copyWith(
                            color: tokens.text,
                          ),
                        ),
                        const SizedBox(height: SiataSpacing.s1),
                        Text(
                          'Sistem Informasi Administrasi Tabungan',
                          textAlign: TextAlign.center,
                          style: SiataTypography.sm.copyWith(
                            color: tokens.textMuted,
                          ),
                        ),
                        const SizedBox(height: SiataSpacing.s5),
                        SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: tokens.primary,
                          ),
                        ),
                        const SizedBox(height: SiataSpacing.s5),
                        SiataButton(
                          label: 'Buka beranda',
                          fullWidth: true,
                          onPressed: _goHome,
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
