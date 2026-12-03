import 'package:flutter_test/flutter_test.dart';
import 'package:siata_mobile/core/db/app_database.dart';
import 'package:siata_mobile/core/result.dart';
import 'package:siata_mobile/features/auth/auth_service.dart';

void main() {
  late AppDatabase db;
  late AuthService service;

  setUp(() {
    db = AppDatabase.memory();
    service = AuthService(db.settingDao);
  });

  tearDown(() async => db.close());

  test('empty username', () async {
    final r = await service.login('  ', 'admin');
    expect(r, isA<Err<String>>());
    final e = r as Err<String>;
    expect(e.judul, 'Login');
    expect(e.pesan, 'Username harus di isi!');
  });

  test('unknown username', () async {
    final e = await service.login('budi', 'admin') as Err<String>;
    expect(e.judul, 'ERROR');
    expect(e.pesan, 'Maaf, Username tidak ditemukan!');
  });

  test('wrong password', () async {
    final e = await service.login('admin', 'salah') as Err<String>;
    expect(e.judul, 'ERROR');
    expect(e.pesan, 'Maaf, Password anda salah!');
  });

  test('success admin/admin and ADMIN/admin', () async {
    expect(await service.login('admin', 'admin'), isA<Ok<String>>());
    expect(await service.login('ADMIN', 'admin'), isA<Ok<String>>());
  });

  test('teller validation', () {
    final e = service.validateTeller('   ') as Err<String>;
    expect(e.judul, 'Teller');
    expect(e.pesan, 'Nama Teller wajib di isi');
    expect((service.validateTeller(' Ani ') as Ok<String>).value, 'Ani');
  });
}
