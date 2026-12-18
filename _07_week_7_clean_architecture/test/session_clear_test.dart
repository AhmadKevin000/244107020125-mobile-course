import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:_07_week_7_clean_architecture/features/auth/data/repositories/session_repository_impl.dart';
import 'package:_07_week_7_clean_architecture/features/auth/domain/entities/auth_session.dart';

/// Test negatif minggu 15 (SEC-003): logout tidak boleh menghapus kunci
/// secure storage milik fitur lain (mis. API key asisten AI). Sebelumnya
/// clear() memakai deleteAll() sehingga data fitur lain ikut hilang.
void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('logout menghapus kunci sesi tapi mempertahankan kunci lain', () async {
    final store = SessionRepositoryImpl();
    await store.save(const AuthSession(access: 'a', refresh: 'r'));

    // Kunci milik fitur lain (asisten AI) ada di secure storage yang sama.
    const storage = FlutterSecureStorage();
    await storage.write(key: 'ai_api_key', value: 'sk-rahasia-asisten');

    await store.clear();

    expect(await store.readAccess(), isNull);
    expect(await store.readRefresh(), isNull);
    // Uji negatif: kunci lain tidak ikut terhapus.
    expect(await storage.read(key: 'ai_api_key'), 'sk-rahasia-asisten');
  });

  test(
    'clear pada sesi kosong tidak error dan tidak menghapus kunci lain',
    () async {
      final store = SessionRepositoryImpl();
      const storage = FlutterSecureStorage();
      await storage.write(key: 'ai_api_key', value: 'sk-rahasia-asisten');

      await store.clear();

      expect(await storage.read(key: 'ai_api_key'), 'sk-rahasia-asisten');
    },
  );
}
