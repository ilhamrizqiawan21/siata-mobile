import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../core/format/money.dart';
import '../../core/result.dart';
import '../../core/session.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gradient_header.dart';
import '../../core/widgets/lv_button.dart';
import '../../core/widgets/siata_dialogs.dart';
import 'cetak_service.dart';
import 'pdf/cetak_pdf.dart';

class StrukScreen extends ConsumerStatefulWidget {
  const StrukScreen({super.key, this.initialNomor, this.initialUrut});

  final int? initialNomor;
  final String? initialUrut;

  @override
  ConsumerState<StrukScreen> createState() => _StrukScreenState();
}

class _StrukScreenState extends ConsumerState<StrukScreen> {
  double _paperWidthMm = 58;
  StrukModel? _model;
  Uint8List? _pdfBytes;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStruk();
  }

  Future<void> _loadStruk() async {
    setState(() => _loading = true);
    final teller = ref.read(sessionProvider).teller ?? '';
    final res = await ref
        .read(cetakServiceProvider)
        .buildStrukModel(
          nomor: widget.initialNomor,
          urut: widget.initialUrut,
          teller: teller,
        );
    if (!mounted) return;
    switch (res) {
      case Err<StrukModel>(:final judul, :final pesan):
        setState(() => _loading = false);
        await showError(context, judul, pesan);
      case Ok<StrukModel>(:final value):
        final bytes = await buildStrukPdf(value, paperWidthMm: _paperWidthMm);
        if (!mounted) return;
        setState(() {
          _model = value;
          _pdfBytes = bytes;
          _loading = false;
        });
    }
  }

  Future<void> _changePaperWidth(double widthMm) async {
    if (_paperWidthMm == widthMm) return;
    setState(() => _paperWidthMm = widthMm);
    final model = _model;
    if (model == null) return;
    final bytes = await buildStrukPdf(model, paperWidthMm: widthMm);
    if (!mounted) return;
    setState(() => _pdfBytes = bytes);
  }

  @override
  Widget build(BuildContext context) {
    final colors = SiataColors.of(context);
    final model = _model;

    return Scaffold(
      appBar: AppBar(
        foregroundColor: colors.foreColor,
        flexibleSpace: const GradientHeader(height: double.infinity),
        title: const Text('Print Struk'),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const Text(
                          'Lebar Kertas:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 12),
                        ChoiceChip(
                          label: const Text('58 mm'),
                          selected: _paperWidthMm == 58,
                          onSelected: (_) => _changePaperWidth(58),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('80 mm'),
                          selected: _paperWidthMm == 80,
                          onSelected: (_) => _changePaperWidth(80),
                        ),
                      ],
                    ),
                    if (model != null) ...<Widget>[
                      const SizedBox(height: 8),
                      const Divider(height: 1),
                      const SizedBox(height: 8),
                      Text(
                        'BUKTI TRANSAKSI - ${model.jenis}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text('No. Transaksi : ${model.noTransaksi}'),
                      Text(
                        'No. Rekening  : ${model.noRekening} (${model.nama})',
                      ),
                      Text('Jumlah        : Rp ${fmtRp(model.jumlah)}'),
                      Text('Saldo Akhir   : Rp ${fmtRp(model.saldoAkhir)}'),
                    ],
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _pdfBytes == null
                ? const Center(child: Text('Struk tidak tersedia'))
                : PdfPreview(
                    build: (_) async => _pdfBytes!,
                    allowPrinting: true,
                    allowSharing: true,
                    canChangePageFormat: false,
                    canChangeOrientation: false,
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: LvButton(
                    caption: 'Close',
                    icon: Icons.close,
                    onPressed: () => context.pop(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
