import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:_07_week_7_clean_architecture/main.dart' as app;

/// Integration test (Minggu 12): alur utama Campus Notify di emulator —
/// login, daftar pengumuman tampil, footer lazy dibangun saat di-scroll,
/// pencarian menyaring, dan buka detail.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // pumpAndSettle bisa menggantung saat ada indikator loading yang tidak
  // pernah selesai, jadi waktu dimajukan manual dengan loop pump.
  Future<void> advance(WidgetTester tester, {int ticks = 20}) async {
    for (var i = 0; i < ticks; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  /// Menunggu [finder] muncul dengan memompa frame (maks [ticks] pump).
  Future<void> waitUntil(
    WidgetTester tester,
    Finder finder, {
    int ticks = 60,
  }) async {
    for (var i = 0; i < ticks; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      if (finder.evaluate().isNotEmpty) return;
    }
    fail('Tidak muncul dalam ${ticks * 200} ms: $finder');
  }

  Future<void> scroll(WidgetTester tester, double dy, {int times = 6}) async {
    for (var i = 0; i < times; i++) {
      await tester.drag(find.byType(ListView), Offset(0, dy));
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  testWidgets('pengguna login, melihat daftar, mencari, dan membuka detail', (
    tester,
  ) async {
    app.main();
    await advance(tester, ticks: 25);

    // Halaman login: tombol Masuk terlihat (kredensial sudah terisi awal).
    await waitUntil(tester, find.text('Masuk'));
    await tester.tap(find.text('Masuk'));
    await waitUntil(tester, find.text('Cari judul pengumuman...'));

    // Beranda: daftar awal terlihat.
    await waitUntil(tester, find.text('Pembayaran UKT dibuka'));

    // Footer debug FCM dibangun lazy: baru muncul setelah di-scroll.
    expect(find.text('Debug FCM'), findsNothing);
    await scroll(tester, -800);
    await waitUntil(tester, find.text('Debug FCM'));

    // Kembali ke atas, kolom pencarian kembali ter-build.
    await scroll(tester, 800);
    await waitUntil(tester, find.text('Cari judul pengumuman...'));

    // Pencarian: ketik lalu tunggu jendela debounce 300 ms selesai.
    await tester.enterText(find.byType(TextField), 'beasiswa');
    await advance(tester, ticks: 5);
    expect(find.text('Beasiswa prestasi'), findsOneWidget);
    expect(find.text('Pembayaran UKT dibuka'), findsNothing);

    // Buka detail pengumuman hasil pencarian.
    await tester.tap(find.text('Beasiswa prestasi'));
    await advance(tester, ticks: 15);
    expect(find.text('Pengumuman'), findsOneWidget);
    expect(find.textContaining('dibuat untuk skenario'), findsOneWidget);
    expect(find.text('Cari judul pengumuman...'), findsNothing);
  }, timeout: const Timeout(Duration(minutes: 5)));
}
