import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/format/money.dart';
import '../../core/result.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
import '../../core/widgets/enter_next_form.dart';
import '../../core/widgets/number_field.dart';
import '../../core/widgets/siata_dialogs.dart';
import 'nasabah_service.dart';

class NasabahFormScreen extends ConsumerStatefulWidget {
  const NasabahFormScreen({super.key, this.existing});

  final NasabahRow? existing;

  @override
  ConsumerState<NasabahFormScreen> createState() => _NasabahFormScreenState();
}

class _NasabahFormScreenState extends ConsumerState<NasabahFormScreen> {
  final TextEditingController _nomor = TextEditingController();
  final TextEditingController _nama = TextEditingController();
  final TextEditingController _alamat = TextEditingController();
  final FocusNode _nomorFocus = FocusNode();
  final FocusNode _namaFocus = FocusNode();
  final FocusNode _alamatFocus = FocusNode();
  String _kelas = '';

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    attachSelectAll(_namaFocus, _nama);
    attachSelectAll(_alamatFocus, _alamat);
    final e = widget.existing;
    if (e != null) {
      _nomor.text = e.nomor.toString();
      _nama.text = e.nama;
      _kelas = e.kelas;
      _alamat.text = e.alamat;
    } else {
      ref.read(nasabahServiceProvider).nextNomor().then((int next) {
        if (mounted && _nomor.text.isEmpty) {
          _nomor.text = next.toString();
        }
      });
    }
  }

  @override
  void dispose() {
    _nomor.dispose();
    _nama.dispose();
    _alamat.dispose();
    _nomorFocus.dispose();
    _namaFocus.dispose();
    _alamatFocus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final nomor = int.tryParse(_nomor.text.trim());
    if (nomor == null || nomor <= 0) {
      // TODO(spec): original FRMNASABAH has no empty-NOMOR check; message borrowed from FRMTAMBAH.
      await showError(context, 'SIATA', 'Maaf NOMOR harus di isi!');
      _nomorFocus.requestFocus();
      return;
    }
    final svc = ref.read(nasabahServiceProvider);
    final Result<void> res;
    if (_isEdit) {
      res = await svc.edit(
        oldNomor: widget.existing!.nomor,
        newNomor: nomor,
        nama: _nama.text,
        kelas: _kelas,
        alamat: _alamat.text,
        saldo: widget.existing!.saldo,
      );
    } else {
      res = await svc.tambah(
        nomor: nomor,
        nama: _nama.text,
        kelas: _kelas,
        alamat: _alamat.text,
      );
    }
    if (!mounted) return;
    switch (res) {
      case Err<void>(:final judul, :final pesan):
        await showError(context, judul, pesan);
        if (mounted) _nomorFocus.requestFocus();
      case Ok<void>():
        await showInfo(
          context,
          _isEdit ? 'EDIT Nasabah' : 'Tambah Nasabah',
          _isEdit ? 'EDIT Data berhasil disimpan!' : 'Data berhasil disimpan!',
        );
        if (mounted) Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    final kelasRows = ref.watch(kelasListProvider).value ?? <KelasRow>[];
    final items = <String>[for (final k in kelasRows) k.kelas];
    if (_kelas.isEmpty && items.isNotEmpty) {
      _kelas = items.first;
    } else if (_kelas.isNotEmpty && !items.contains(_kelas)) {
      items.insert(0, _kelas);
    }

    return AppScaffold(
      title: _isEdit ? 'EDIT Nasabah' : 'Tambah Nasabah',
      subtitle: 'Operasional / Nasabah',
      maxBodyWidth: SiataBreakpoints.formMaxWidth,
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(SiataSpacing.s4),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: EnterNextForm(
            onSubmit: _save,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SiataSectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      NumberField(
                        controller: _nomor,
                        focusNode: _nomorFocus,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(labelText: 'Nomor'),
                      ),
                      const SizedBox(height: SiataSpacing.s3),
                      TextField(
                        controller: _nama,
                        focusNode: _namaFocus,
                        textInputAction: TextInputAction.next,
                        style: SiataTypography.sm.copyWith(color: tokens.text),
                        decoration: const InputDecoration(labelText: 'Nama'),
                      ),
                      const SizedBox(height: SiataSpacing.s3),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: items.contains(_kelas)
                                  ? _kelas
                                  : null,
                              style: SiataTypography.sm.copyWith(
                                color: tokens.text,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Kelas',
                              ),
                              items: <DropdownMenuItem<String>>[
                                for (final k in items)
                                  DropdownMenuItem<String>(
                                    value: k,
                                    child: Text(k),
                                  ),
                              ],
                              onChanged: (String? v) {
                                if (v != null) setState(() => _kelas = v);
                              },
                            ),
                          ),
                          const SizedBox(width: SiataSpacing.s2),
                          Tooltip(
                            message: 'Tambah Kelas',
                            child: SiataButton(
                              label: '+',
                              variant: SiataButtonVariant.secondary,
                              onPressed: () => context.push('/kelas'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: SiataSpacing.s3),
                      TextField(
                        controller: _alamat,
                        focusNode: _alamatFocus,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (String _) => _save(),
                        style: SiataTypography.sm.copyWith(color: tokens.text),
                        decoration: const InputDecoration(labelText: 'Alamat'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: SiataSpacing.s3),
                SiataBalanceCard(
                  label: 'Saldo Rp.',
                  value: fmtRp(widget.existing?.saldo ?? 0),
                ),
                const SizedBox(height: SiataSpacing.s5),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: SiataButton(
                        label: 'Cancel',
                        variant: SiataButtonVariant.secondary,
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                    ),
                    const SizedBox(width: SiataSpacing.s3),
                    Expanded(
                      child: SiataButton(label: 'OK', onPressed: _save),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
