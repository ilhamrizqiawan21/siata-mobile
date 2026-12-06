import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/result.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
import '../../core/widgets/enter_next_form.dart';
import '../../core/widgets/number_field.dart';
import '../../core/widgets/siata_dialogs.dart';
import 'pinjaman_service.dart';
import '../../core/widgets/upper_case_formatter.dart';

class PeminjamFormScreen extends ConsumerStatefulWidget {
  const PeminjamFormScreen({super.key, this.existing});

  final PeminjamRow? existing;

  @override
  ConsumerState<PeminjamFormScreen> createState() => _PeminjamFormScreenState();
}

class _PeminjamFormScreenState extends ConsumerState<PeminjamFormScreen> {
  final TextEditingController _nomor = TextEditingController();
  final TextEditingController _nama = TextEditingController();
  final TextEditingController _jabatan = TextEditingController();
  final TextEditingController _alamat = TextEditingController();
  final TextEditingController _nohp = TextEditingController();

  final FocusNode _nomorFocus = FocusNode();
  final FocusNode _namaFocus = FocusNode();
  final FocusNode _jabatanFocus = FocusNode();
  final FocusNode _alamatFocus = FocusNode();
  final FocusNode _nohpFocus = FocusNode();

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    attachSelectAll(_namaFocus, _nama);
    attachSelectAll(_jabatanFocus, _jabatan);
    attachSelectAll(_alamatFocus, _alamat);
    attachSelectAll(_nohpFocus, _nohp);

    final existing = widget.existing;
    if (existing != null) {
      _nomor.text = existing.nomor.toString();
      _nama.text = existing.nama;
      _jabatan.text = existing.jabatan;
      _alamat.text = existing.alamat;
      _nohp.text = existing.nohp;
    } else {
      ref.read(peminjamServiceProvider).nextNomor().then((int next) {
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
    _jabatan.dispose();
    _alamat.dispose();
    _nohp.dispose();
    _nomorFocus.dispose();
    _namaFocus.dispose();
    _jabatanFocus.dispose();
    _alamatFocus.dispose();
    _nohpFocus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final nomor = int.tryParse(_nomor.text.trim());
    final svc = ref.read(peminjamServiceProvider);
    final Result<void> res;
    if (_isEdit) {
      res = await svc.edit(
        oldNomor: widget.existing!.nomor,
        newNomor: nomor,
        nama: _nama.text,
        jabatan: _jabatan.text,
        alamat: _alamat.text,
        nohp: _nohp.text,
      );
    } else {
      res = await svc.tambah(
        nomor: nomor,
        nama: _nama.text,
        jabatan: _jabatan.text,
        alamat: _alamat.text,
        nohp: _nohp.text,
      );
    }
    if (!mounted) return;
    switch (res) {
      case Err<void>(:final judul, :final pesan):
        await showError(context, judul, pesan);
        if (!mounted) return;
        if (judul == 'Error') {
          _namaFocus.requestFocus();
        } else {
          _nomorFocus.requestFocus();
        }
      case Ok<void>():
        await showInfo(
          context,
          _isEdit ? 'EDIT Peminjam' : 'Tambah Peminjam',
          _isEdit ? 'EDIT Data berhasil disimpan!' : 'Data berhasil disimpan!',
        );
        if (mounted) Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    return AppScaffold(
      title: 'Data Peminjam',
      subtitle: 'Operasional / Pinjaman',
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
                      Text(
                        'Formulir Data Pinjaman',
                        style: SiataTypography.base.copyWith(
                          color: tokens.text,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: SiataSpacing.s4),
                      NumberField(
                        controller: _nomor,
                        focusNode: _nomorFocus,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(labelText: 'Nomor'),
                      ),
                      const SizedBox(height: SiataSpacing.s3),
                      TextField(
                        controller: _nama,
                        inputFormatters: upperCaseInput,
                        focusNode: _namaFocus,
                        textInputAction: TextInputAction.next,
                        style: SiataTypography.sm.copyWith(color: tokens.text),
                        decoration: const InputDecoration(
                          labelText: 'Nama Lengkap',
                        ),
                      ),
                      const SizedBox(height: SiataSpacing.s3),
                      TextField(
                        controller: _jabatan,
                        inputFormatters: upperCaseInput,
                        focusNode: _jabatanFocus,
                        textInputAction: TextInputAction.next,
                        style: SiataTypography.sm.copyWith(color: tokens.text),
                        decoration: const InputDecoration(labelText: 'Jabatan'),
                      ),
                      const SizedBox(height: SiataSpacing.s3),
                      TextField(
                        controller: _alamat,
                        inputFormatters: upperCaseInput,
                        focusNode: _alamatFocus,
                        maxLength: 100,
                        textInputAction: TextInputAction.next,
                        style: SiataTypography.sm.copyWith(color: tokens.text),
                        decoration: const InputDecoration(
                          labelText: 'Alamat Lengkap',
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: SiataSpacing.s3),
                      TextField(
                        controller: _nohp,
                        inputFormatters: upperCaseInput,
                        focusNode: _nohpFocus,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (String _) => _save(),
                        style: SiataTypography.sm.copyWith(color: tokens.text),
                        decoration: const InputDecoration(
                          labelText: 'Nomor Telp/HP',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: SiataSpacing.s5),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: SiataButton(
                        label: 'Close',
                        variant: SiataButtonVariant.secondary,
                        icon: Icons.close_rounded,
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                    ),
                    const SizedBox(width: SiataSpacing.s3),
                    Expanded(
                      child: SiataButton(
                        label: 'Save',
                        icon: Icons.save_outlined,
                        onPressed: _save,
                      ),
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
