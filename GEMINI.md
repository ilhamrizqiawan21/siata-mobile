# GEMINI.md — Konteks tetap proyek SIATA Mobile

> Gemini CLI membaca file ini otomatis di setiap sesi. Isinya aturan yang berlaku untuk **semua** fase.

## Proyek
SIATA Mobile adalah aplikasi tabungan sekolah/koperasi untuk Android & iPhone. Aplikasi ini rebuild dari aplikasi desktop VB6 "SIATA Garuda 5.1.3".
- Kode Flutter ada di: `siata_mobile/` (dibuat di fase F0).
- Dokumen acuan ada di: `RE-SPEC/`. **Baca sebelum menulis kode**:
  - `RE-SPEC/ARCHITECTURE.md`: keputusan teknis yang **mengikat**. Kalau bertentangan dengan dokumen lain, ikuti dokumen ini.
  - `RE-SPEC/SPEC.md`: perilaku aplikasi asli.
  - `RE-SPEC/forms/<FORM>.frm.txt`: layout, teks, urutan field, dan isi combo tiap layar.
  - `RE-SPEC/forms/reports.txt`: layout laporan.
  - `RE-SPEC/code/procedures.txt`: teks pesan dialog persis (baris `STR:`).
  - `RE-SPEC/forms/images/`: gambar asli.

## Lingkungan (sudah terpasang dan teruji)
- Flutter 3.50.1 di `C:\dev\flutter` (sudah ada di PATH user). JAVA_HOME = JBR Android Studio.
- Android SDK di `%LOCALAPPDATA%\Android\Sdk`: platforms 34, 35 & 36, build-tools 34.0.0, 35.0.0 & 36.0.0, NDK 28.2.13676358, emulator AVD `siata_pixel` (Android 16, x86_64, WHPX).
- `sdkmanager` sudah usang di versi ini, sehingga Gradle tidak bisa memasang paket sendiri. Bila build meminta paket SDK lain, **berhenti dan laporkan** nama paketnya. Pemilik proyek akan memasangnya dengan `android sdk install <paket>/<versi>` (format pakai garis miring, contoh `ndk/28.2.13676358`).
- Jalankan aplikasi: `flutter emulators --launch siata_pixel`, lalu `flutter run`.
- Code generator drift: `dart run build_runner build --delete-conflicting-outputs --force-jit`. Mode AOT bawaan macet di mesin ini.
- SQLite dibundel oleh `sqlite3` 3.x lewat build hook. Jangan tambahkan `sqlite3_flutter_libs` atau `sqlite3` secara manual.

## Aturan mutlak
1. Kerjakan **hanya fase yang diminta** di prompt. Jangan mencicil fase berikutnya.
2. **Jangan menambah dependency** di luar ARCHITECTURE.md §1. Jika merasa butuh, berhenti dan tanyakan.
3. **Uang = `int` rupiah.** Dilarang `double`/`num` untuk uang di model, DB, service, maupun UI.
4. **Teks UI dan pesan dialog disalin persis** dari dokumen (huruf besar-kecil, spasi, tanda baca, termasuk typo asli seperti "Transakssi"). Jangan memperbaiki, menerjemahkan, atau memparafrasekan.
5. Aturan bisnis hanya di `*_service.dart`. Widget tidak boleh berisi perhitungan saldo atau query.
6. Setiap operasi yang mengubah lebih dari satu baris/tabel memakai `db.transaction(() async { ... })`.
7. Jangan menebak. Untuk hal ambigu, tulis `// TODO(spec): <pertanyaan>`, pilih perilaku paling konservatif, dan cantumkan di laporan.
8. Tidak ada network, Firebase, analytics, iklan, atau login online. Jangan membawa nomor telepon, URL, atau serial vendor asli (ARCHITECTURE §12).
9. Sebelum selesai, jalankan `dart format .`, `flutter analyze` (harus 0 issue), dan `flutter test` (harus semua lulus). Kalau gagal, perbaiki dulu. Jangan melaporkan selesai.
10. Jangan menghapus atau menulis ulang kode fase sebelumnya kecuali diminta. Bila perlu mengubahnya, sebutkan di laporan beserta alasannya.
11. **Jangan commit atau push.** Pemilik proyek yang melakukannya setelah memeriksa hasil. Repo GitHub-nya publik: jangan pernah menyalin isi `RE-SPEC/` (disassembly, dokumen vendor) ke dalam `siata_mobile/` atau ke komentar kode, kecuali teks UI dan gambar yang memang dibutuhkan aplikasi.

## Konvensi kode
- Dart 3, null-safety, `analysis_options.yaml` memakai `package:flutter_lints/flutter.yaml` + `strict-casts`, `strict-raw-types`, `strict-inference`.
- Nama file `snake_case.dart`; satu widget publik per file layar.
- Riverpod tanpa codegen: `NotifierProvider` / `AsyncNotifierProvider` / `StreamProvider`.
- drift: tabel di `core/db/tables.dart`, DAO per fitur. Jalankan `dart run build_runner build --delete-conflicting-outputs` setelah mengubah tabel. File `*.g.dart` ikut di-commit.
- Hasil service berupa `sealed class Result<T>` dengan `Ok<T>(value)` dan `Err<T>(judul, pesan)`.
- Komentar dan nama identifier dalam bahasa Inggris. Teks UI dalam bahasa Indonesia persis.

## Format laporan wajib di akhir setiap fase
```
## Laporan Fase F<n>
### File dibuat/diubah
- path — tujuan singkat
### Perintah yang dijalankan & hasil
- flutter analyze: <ringkasan output>
- flutter test: <N lulus / M gagal>
### Acceptance criteria (dari ARCHITECTURE §13)
- [x]/[ ] <kriteria> — bukti (nama tes / langkah manual)
### TODO(spec) & keputusan yang diambil
- ...
### Penyimpangan dari dokumen (jika ada) + alasan
- ...
```
