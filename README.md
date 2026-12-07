# SIATA Mobile

Aplikasi tabungan sekolah/koperasi berbasis Flutter untuk Android dan iOS. Kode aplikasi ada di `siata_mobile/`.

## Development pada mesin ini

Toolchain lokal berada di `.tooling/`, diabaikan Git:

- Flutter stable 3.50.2, Dart 3.14.2.
- Temurin JDK 17.0.21.1.
- Android Command-line Tools dan Android CLI.
- Platform Android 36, build tools 36.0.0, NDK 28.2.13676358, platform tools.
- Emulator 37.3.10 dan system image Android 36 Google APIs x86_64.
- AVD `siata_pixel` dengan profil Pixel 7.

Dari root repository, aktifkan environment untuk setiap terminal baru:

```sh
source scripts/dev-env.sh
```

Environment ini mengarahkan cache Pub, Gradle, analyzer, konfigurasi Flutter, dan AVD ke workspace. Analytics Flutter dinonaktifkan. SDK di `.tooling/` merupakan instalasi lokal, bukan bagian dari clone Git; jangan menghapusnya saat membersihkan build.

Buka emulator:

```sh
bash scripts/run-emulator.sh
```

Skrip mewajibkan akses KVM dan harus dijalankan dari terminal host biasa. `/dev/kvm` tersedia pada host (dikonfirmasi pemilik mesin), tetapi tidak terlihat dari sandbox Codex. Konfigurasi ringan memakai 2 core, layar 720×1280, dan SwiftShader; Vulkan, audio, dan snapshot dinonaktifkan. AVD lokal memakai refresh rate 30 Hz. Mode CPU TCG tidak dipakai karena percobaan sebelumnya sangat lambat.

Pada terminal kedua, hubungkan perangkat dan jalankan aplikasi:

```sh
source scripts/dev-env.sh
adb start-server
flutter devices
cd siata_mobile
flutter run -d emulator-5554
```

Jalankan ADB dari terminal host biasa. ADB sudah berhasil dimulai dari terminal host. Dari sandbox, perangkat `emulator-5554` terdeteksi tetapi masih offline saat percobaan TCG. Environment AVD lokal tidak mengubah kebutuhan direktori home ADB tersebut.

## Verifikasi

```sh
bash scripts/check-dev.sh
```

Skrip memeriksa versi, doctor, mengambil dependency, memeriksa format tanpa mengubah source, menjalankan analyzer, lalu test dengan empat worker. `TEST_CONCURRENCY` bisa dipakai untuk mengubah jumlah worker. Jangan memakai `flutter pub upgrade` saat bootstrap; pertahankan lockfile.

Hasil pemeriksaan 7 Desember 2026:

- `flutter --version`: berhasil, Flutter 3.50.2 / Dart 3.14.2.
- `flutter pub get`: berhasil tanpa upgrade lockfile.
- `dart format --output=none --set-exit-if-changed lib test`: 119 file, 0 perubahan.
- `dart analyze`: `No issues found!`.
- `flutter analyze`: `No issues found!` (22,9 detik).
- `flutter doctor -v`: Flutter dan Android toolchain lulus, lisensi diterima. Linux desktop toolchain belum lengkap; target aplikasi ini Android/iOS.
- `flutter test --concurrency=4`: terhenti sebelum test karena `impellerc` SIGSEGV saat kompilasi shader. Pengulangan dengan `--no-enable-impeller` juga gagal. Percobaan di terminal host juga mengalami ShaderCompilerException pada shader material_ui. Belum ada klaim test lulus.
- Emulator berhasil boot di host: ADB berstatus `device`, `sys.boot_completed=1`, dan launcher Android terlihat. Jendela sempat tidak merespons; konfigurasi kemudian diringankan. Setelah restart, `sys.boot_completed=1` dan ukuran fisik 720×1280 terverifikasi. Responsivitas penggunaan belum diukur. Aplikasi belum dipasang.
- Build APK dicoba tetapi terhenti dengan sinyal terminasi saat Gradle berjalan; belum menghasilkan APK terverifikasi.

Log pemeriksaan ada di `.tooling/` (`doctor.log`, `analyze.log`, `test.log`, `emulator.log`). Masalah compiler shader harus diselesaikan sebelum kesiapan penuh dinyatakan.

## Acuan sebelum perubahan fitur

Baca `GEMINI.md`. Dokumen `RE-SPEC/ARCHITECTURE.md`, `RE-SPEC/SPEC.md`, dan referensi form adalah acuan wajib yang belum tersedia di checkout. Minta salinan lokal pemilik proyek sebelum mengubah perilaku bisnis, skema, atau UI. Materi reverse engineering vendor sengaja diabaikan Git; jangan dipublikasikan.

Uang memakai `int` rupiah, aturan bisnis berada di service, dan operasi multi-baris/tabel memakai transaksi. Aplikasi bekerja offline. Perubahan arsitektur, dependensi, skema lintas modul, dan desain inti memerlukan keputusan Claude/User.

Setelah mengubah definisi Drift:

```sh
cd siata_mobile
dart run build_runner build --delete-conflicting-outputs --force-jit
```

File `*.g.dart` dilacak Git; periksa diff generator. iOS memerlukan macOS dan Xcode terpisah.
