import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:_07_week_7_clean_architecture/main.dart' as app;

/// Integration test verifikasi telemetry (Minggu 14): memicu satu event
/// Analytics non-sensitif (assistant_opened) dan satu error non-fatal buatan
/// ke Crashlytics. Bukti pembuktiannya dibaca dari logcat/dashboard Firebase.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> advance(WidgetTester tester, {int ticks = 20}) async {
    for (var i = 0; i < ticks; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> waitUntil(
    WidgetTester tester,
    Finder finder, {
    int ticks = 60,
  }) async {
    for (var i = 0; i < ticks; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      if (finder.evaluate().isNotEmpty) return;
    }
    fail('Tidak muncul: $finder');
  }

  testWidgets('memicu event analytics dan error non-fatal', (tester) async {
    app.main();
    await advance(tester, ticks: 25);

    // Login (kredensial sudah terisi awal).
    await waitUntil(tester, find.text('Masuk'));
    await tester.tap(find.text('Masuk'));
    await waitUntil(tester, find.text('Cari judul pengumuman...'));

    // Scroll ke footer: kartu Debug FCM berisi tombol uji non-fatal
    // (hanya ada di build debug).
    await waitUntil(tester, find.text('Pembayaran UKT dibuka'));
    for (var i = 0; i < 6; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -800));
      await tester.pump(const Duration(milliseconds: 300));
    }
    await waitUntil(tester, find.text('Uji laporan error non-fatal'));

    // Kirim error non-fatal buatan ke Crashlytics.
    await tester.tap(find.text('Uji laporan error non-fatal'));
    await advance(tester, ticks: 10);

    // Memicu event Analytics: buka Asisten AI dari beranda.
    await tester.tap(find.byTooltip('Asisten AI'));
    await advance(tester, ticks: 15);

    // Halaman asisten terbuka (menandakan alur event selesai).
    expect(find.text('Asisten Kampus'), findsOneWidget);
  }, timeout: const Timeout(Duration(minutes: 5)));
}
