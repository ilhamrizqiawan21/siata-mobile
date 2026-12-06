import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/enter_next_form.dart';
import '../../core/widgets/gradient_header.dart';
import '../../core/widgets/lv_button.dart';
import '../../core/widgets/number_field.dart';
import '../../core/widgets/siata_dialogs.dart';
import 'pinjaman_service.dart';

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

  InputDecoration _inputDeco(String label) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: Colors.black87),
    filled: true,
    fillColor: Colors.white,
  );

  @override
  Widget build(BuildContext context) {
    final colors = SiataColors.of(context);
    return Scaffold(
      appBar: AppBar(
        foregroundColor: colors.foreColor,
        flexibleSpace: const GradientHeader(height: double.infinity),
        title: const Text('Data Peminjam'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: EnterNextForm(
            onSubmit: _save,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFC0C0FF),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'Formulir Data Pinjaman',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                NumberField(
                  controller: _nomor,
                  focusNode: _nomorFocus,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDeco('Nomor'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _nama,
                  focusNode: _namaFocus,
                  textInputAction: TextInputAction.next,
                  style: const TextStyle(color: Colors.black),
                  cursorColor: Colors.black,
                  decoration: _inputDeco('Nama Lengkap'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _jabatan,
                  focusNode: _jabatanFocus,
                  textInputAction: TextInputAction.next,
                  style: const TextStyle(color: Colors.black),
                  cursorColor: Colors.black,
                  decoration: _inputDeco('Jabatan'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _alamat,
                  focusNode: _alamatFocus,
                  maxLength: 100,
                  textInputAction: TextInputAction.next,
                  style: const TextStyle(color: Colors.black),
                  cursorColor: Colors.black,
                  decoration: _inputDeco('Alamat Lengkap')
                      .copyWith(counterText: ''),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _nohp,
                  focusNode: _nohpFocus,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (String _) => _save(),
                  style: const TextStyle(color: Colors.black),
                  cursorColor: Colors.black,
                  decoration: _inputDeco('Nomor Telp/HP'),
                ),
                const SizedBox(height: 20),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: LvButton(
                        caption: 'Save',
                        icon: Icons.save,
                        onPressed: _save,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: LvButton(
                        caption: 'Close',
                        icon: Icons.close,
                        onPressed: () => Navigator.of(context).pop(false),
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
