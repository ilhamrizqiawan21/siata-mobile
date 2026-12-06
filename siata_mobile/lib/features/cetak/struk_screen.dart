import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../core/format/money.dart';
import '../../core/result.dart';
import '../../core/session.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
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
    final tokens = SiataTokens.of(context);
    final model = _model;

    return AppScaffold(
      title: 'Print Struk',
      subtitle: 'Operasional / Cetak Struk',
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            final headerCard = Padding(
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
                    Wrap(
                      spacing: SiataSpacing.s2,
                      runSpacing: SiataSpacing.s2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          'Lebar Kertas:',
                          style: SiataTypography.sm.copyWith(
                            color: tokens.text,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        ChoiceChip(
                          label: const Text('58 mm'),
                          selected: _paperWidthMm == 58,
                          onSelected: (_) => _changePaperWidth(58),
                        ),
                        ChoiceChip(
                          label: const Text('80 mm'),
                          selected: _paperWidthMm == 80,
                          onSelected: (_) => _changePaperWidth(80),
                        ),
                      ],
                    ),
                    if (model != null) ...<Widget>[
                      const SizedBox(height: SiataSpacing.s2),
                      const Divider(),
                      const SizedBox(height: SiataSpacing.s2),
                      Text(
                        'BUKTI TRANSAKSI - ${model.jenis}',
                        style: SiataTypography.sm.copyWith(
                          color: tokens.text,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'No. Transaksi : ${model.noTransaksi}',
                        style: SiataTypography.xs.copyWith(
                          color: tokens.textMuted,
                        ),
                      ),
                      Text(
                        'No. Rekening  : ${model.noRekening} (${model.nama})',
                        style: SiataTypography.xs.copyWith(
                          color: tokens.textMuted,
                        ),
                      ),
                      Text(
                        'Jumlah        : Rp ${fmtRp(model.jumlah)}',
                        style: SiataTypography.xs.copyWith(
                          color: tokens.text,
                          fontFeatures: SiataTypography.tabularFeatures,
                        ),
                      ),
                      Text(
                        'Saldo Akhir   : Rp ${fmtRp(model.saldoAkhir)}',
                        style: SiataTypography.xs.copyWith(
                          color: tokens.primary,
                          fontWeight: FontWeight.w700,
                          fontFeatures: SiataTypography.tabularFeatures,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
            final previewArea = _loading
                ? const Padding(
                    padding: EdgeInsets.all(SiataSpacing.s4),
                    child: SiataStateView(
                      kind: SiataEmptyKind.loading,
                      title: 'Membuat PDF struk...',
                    ),
                  )
                : _pdfBytes == null
                ? const Padding(
                    padding: EdgeInsets.all(SiataSpacing.s4),
                    child: Center(
                      child: SiataStateView(
                        kind: SiataEmptyKind.empty,
                        title: 'Struk tidak tersedia',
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
            final closeFooter = Container(
              decoration: BoxDecoration(
                color: tokens.card,
                border: Border(top: BorderSide(color: tokens.border)),
              ),
              padding: const EdgeInsets.all(SiataSpacing.s3),
              child: SiataButton(
                label: 'Close',
                variant: SiataButtonVariant.secondary,
                icon: Icons.close_rounded,
                fullWidth: true,
                onPressed: () => context.pop(),
              ),
            );
            final scale = MediaQuery.textScalerOf(context).scale(1.0);
            if (box.maxHeight < 480 * scale) {
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    headerCard,
                    if (!_loading && _pdfBytes != null)
                      SizedBox(height: 260, child: previewArea)
                    else
                      previewArea,
                    closeFooter,
                  ],
                ),
              );
            }
            return Column(
              children: <Widget>[
                headerCard,
                Expanded(child: previewArea),
                closeFooter,
              ],
            );
          },
        ),
      ),
    );
  }
}
