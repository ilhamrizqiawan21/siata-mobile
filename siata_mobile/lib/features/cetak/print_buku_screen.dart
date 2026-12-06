import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../core/db/app_database.dart';
import '../../core/format/dates.dart';
import '../../core/prefs/print_settings.dart';
import '../../core/result.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
import '../../core/widgets/number_field.dart';
import '../../core/widgets/siata_dialogs.dart';
import '../nasabah/nasabah_service.dart';
import 'cetak_service.dart';
import 'pdf/cetak_pdf.dart';

class PrintBukuScreen extends ConsumerStatefulWidget {
  const PrintBukuScreen({super.key, this.initialNomor});

  final int? initialNomor;

  @override
  ConsumerState<PrintBukuScreen> createState() => _PrintBukuScreenState();
}

class _PrintBukuScreenState extends ConsumerState<PrintBukuScreen> {
  final TextEditingController _nomorCtrl = TextEditingController();
  final TextEditingController _barisCtrl = TextEditingController(text: '1');

  bool _terbaru = true;
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now();
  int _maxLines = PrintSettings.defaultM2;
  Uint8List? _pdfBytes;
  bool _generating = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialNomor != null) {
      _nomorCtrl.text = '${widget.initialNomor}';
    }
    PrintSettings.load().then((PrintSettings s) {
      if (mounted) setState(() => _maxLines = s.m2);
    });
  }

  @override
  void dispose() {
    _nomorCtrl.dispose();
    _barisCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
      } else {
        _endDate = picked;
      }
    });
  }

  Future<void> _cetak() async {
    if (_generating) return;
    final nomor = int.tryParse(_nomorCtrl.text.trim());
    final startLine = int.tryParse(_barisCtrl.text.trim());
    setState(() => _generating = true);
    try {
      final result = await ref
          .read(cetakServiceProvider)
          .buildPrintBukuModel(
            nomor: nomor,
            startLine: startLine,
            terbaru: _terbaru,
            startDate: _startDate,
            endDate: _endDate,
          );
      if (!mounted) return;
      switch (result) {
        case Err<PrintBukuModel>(:final judul, :final pesan):
          setState(() => _generating = false);
          await showError(context, judul, pesan);
        case Ok<PrintBukuModel>(:final value):
          final bytes = await buildPrintBukuPdf(value);
          if (!mounted) return;
          setState(() {
            _pdfBytes = bytes;
            _generating = false;
          });
      }
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    final allNasabah = ref.watch(nasabahListProvider).value ?? <NasabahRow>[];
    final parsedNomor = int.tryParse(_nomorCtrl.text.trim());
    NasabahRow? selectedNasabah;
    if (parsedNomor != null) {
      for (final n in allNasabah) {
        if (n.nomor == parsedNomor) {
          selectedNasabah = n;
          break;
        }
      }
    }

    return AppScaffold(
      title: 'Print Transaksi',
      subtitle: 'Operasional / Cetak Buku',
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            final formCard = Padding(
              padding: const EdgeInsets.fromLTRB(
                SiataSpacing.s3,
                SiataSpacing.s3,
                SiataSpacing.s3,
                SiataSpacing.s2,
              ),
              child: SiataSectionCard(
                padding: const EdgeInsets.all(SiataSpacing.s3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: NumberField(
                            controller: _nomorCtrl,
                            decoration: const InputDecoration(
                              labelText: 'No. Rekening',
                              isDense: true,
                            ),
                            textInputAction: TextInputAction.next,
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: SiataSpacing.s3),
                        Expanded(
                          flex: 2,
                          child: Text(
                            selectedNasabah != null
                                ? '${selectedNasabah.nama} (${selectedNasabah.kelas})'
                                : 'Silahkan ketik nomor nasabah',
                            style: SiataTypography.sm.copyWith(
                              color: tokens.text,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: SiataSpacing.s2),
                    RadioGroup<bool>(
                      groupValue: _terbaru,
                      onChanged: (bool? v) {
                        if (v != null) setState(() => _terbaru = v);
                      },
                      child: const Row(
                        children: <Widget>[
                          Expanded(
                            child: RadioListTile<bool>(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              value: true,
                              title: Text('Print Transaksi Terbaru'),
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<bool>(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              value: false,
                              title: Text('Print Transaksi Periode'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!_terbaru) ...<Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(
                                Icons.calendar_month_outlined,
                                size: 18,
                              ),
                              label: Text(
                                'Mulai: ${fmtTgl(_startDate, 'dd/mm/yyyy')}',
                              ),
                              onPressed: () => _pickDate(isStart: true),
                            ),
                          ),
                          const SizedBox(width: SiataSpacing.s2),
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(
                                Icons.calendar_month_outlined,
                                size: 18,
                              ),
                              label: Text(
                                'Sampai: ${fmtTgl(_endDate, 'dd/mm/yyyy')}',
                              ),
                              onPressed: () => _pickDate(isStart: false),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: SiataSpacing.s2),
                    ],
                    const SizedBox(height: SiataSpacing.s1),
                    Row(
                      children: <Widget>[
                        Expanded(
                          flex: 2,
                          child: Text(
                            'Nomor Baris Pada Buku Tabungan (1 s/d $_maxLines)',
                            style: SiataTypography.xs.copyWith(
                              color: tokens.textMuted,
                            ),
                          ),
                        ),
                        const SizedBox(width: SiataSpacing.s2),
                        SizedBox(
                          width: 90,
                          child: NumberField(
                            controller: _barisCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Baris',
                              isDense: true,
                            ),
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _cetak(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: SiataSpacing.s3),
                    SiataButton(
                      label: 'Print',
                      icon: Icons.print_outlined,
                      loading: _generating,
                      fullWidth: true,
                      onPressed: _generating ? null : _cetak,
                    ),
                  ],
                ),
              ),
            );
            final previewArea = _pdfBytes == null
                ? const Padding(
                    padding: EdgeInsets.all(SiataSpacing.s4),
                    child: Center(
                      child: SiataStateView(
                        kind: SiataEmptyKind.empty,
                        title: 'Tekan Print untuk membuat PDF Buku Tabungan',
                      ),
                    ),
                  )
                : PdfPreview(
                    build: (_) async => _pdfBytes!,
                    allowPrinting: true,
                    allowSharing: true,
                    canChangePageFormat: false,
                    canChangeOrientation: false,
                  );
            final scale = MediaQuery.textScalerOf(context).scale(1.0);
            if (box.maxHeight < 560 * scale) {
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    formCard,
                    if (_pdfBytes == null)
                      previewArea
                    else
                      SizedBox(height: 280, child: previewArea),
                  ],
                ),
              );
            }
            return Column(
              children: <Widget>[
                formCard,
                Expanded(child: previewArea),
              ],
            );
          },
        ),
      ),
    );
  }
}
