import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format/money.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gradient_header.dart';
import 'neraca_service.dart';

class NeracaScreen extends ConsumerStatefulWidget {
  const NeracaScreen({super.key});

  @override
  ConsumerState<NeracaScreen> createState() => _NeracaScreenState();
}

class _NeracaScreenState extends ConsumerState<NeracaScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  void _syncBlink(NeracaStatus status) {
    if (status == NeracaStatus.defisit) {
      if (!_blink.isAnimating) {
        _blink.repeat(reverse: true);
      }
    } else if (_blink.isAnimating) {
      _blink.stop();
      _blink.value = 0;
    }
  }

  Color _statusColor(NeracaStatus status) {
    switch (status) {
      case NeracaStatus.aman:
        return Colors.green.shade700;
      case NeracaStatus.defisit:
        return const Color(0xFFB71C1C);
      case NeracaStatus.surplus:
        return Colors.blue.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = SiataColors.of(context);
    final data = ref.watch(neracaDataProvider);
    _syncBlink(data.status);

    final statusColor = _statusColor(data.status);

    return Scaffold(
      appBar: AppBar(
        foregroundColor: colors.foreColor,
        flexibleSpace: const GradientHeader(height: double.infinity),
        title: const Text('Neraca Keuangan'),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AnimatedBuilder(
                animation: _blink,
                builder: (BuildContext _, Widget? child) {
                  final isDefisit = data.status == NeracaStatus.defisit;
                  final flashOn = isDefisit && _blink.value >= 0.5;
                  final bg = flashOn
                      ? const Color(0xFFFFCDD2)
                      : const Color(0xFFE8E8FF);
                  final borderColor = flashOn
                      ? const Color(0xFFFF1744)
                      : statusColor;
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: borderColor, width: 2.5),
                    ),
                    alignment: Alignment.center,
                    child: child,
                  );
                },
                child: Text(
                  data.statusText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _groupCard(
                title: 'Saldo',
                children: <Widget>[
                  _valueRow('Tabungan', data.tabungan),
                  const SizedBox(height: 10),
                  _valueRow('Bank', data.bank),
                  const Divider(height: 20, color: Colors.black38),
                  _valueRow('Selisih', data.selisih),
                ],
              ),
              const SizedBox(height: 12),
              _groupCard(
                title: 'Pinjaman',
                children: <Widget>[
                  _valueRow('Total', data.totalPinjam),
                  const SizedBox(height: 10),
                  _valueRow('Terbayar', data.terbayar),
                  const Divider(height: 20, color: Colors.black38),
                  _valueRow('Tunggakan', data.tunggakan),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _groupCard({required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFC0C0FF),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.black26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            title,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  Widget _valueRow(String label, int amount) {
    return Row(
      children: <Widget>[
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.black38),
              borderRadius: BorderRadius.circular(4),
            ),
            alignment: Alignment.centerRight,
            child: Text(
              fmtRp(amount),
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
