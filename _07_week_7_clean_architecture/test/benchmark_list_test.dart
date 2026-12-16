import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart' show ScrollableState;

import 'package:_07_week_7_clean_architecture/features/announcements/domain/entities/announcement.dart';
import 'package:_07_week_7_clean_architecture/features/announcements/presentation/pages/home_page.dart';
import 'package:_07_week_7_clean_architecture/features/announcements/presentation/providers/announcement_providers.dart';

/// Benchmark UI (Minggu 11): mengukur wall-clock CPU untuk 30 frame scroll
/// pada halaman beranda dengan dataset 30 pengumuman. Angka dipakai untuk
/// membandingkan sebelum/sesudah optimasi (daftar eager vs lazy).
class _EmptyQuery extends SearchQuery {
  @override
  String build() => '';
}

List<Announcement> _dataset(int n) => List.generate(
  n,
  (i) => Announcement(
    id: '${i + 1}',
    title: 'Pengumuman ${i + 1} dari 30',
    body:
        'Isi pengumuman nomor ${i + 1} untuk mensimulasikan teks dua baris '
        'pada tile daftar beranda.',
  ),
);

void main() {
  const frames = 30;

  Future<Stopwatch> pumpAndScroll(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          announcementsProvider.overrideWith((ref) async => _dataset(30)),
          searchQueryProvider.overrideWith(_EmptyQuery.new),
        ],
        child: const MaterialApp(home: HomePage()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    position.jumpTo(0);
    await tester.pump();
    final sw = Stopwatch()..start();
    var down = true;
    for (var i = 0; i < frames; i++) {
      final delta = down ? 240.0 : -240.0;
      position.jumpTo(
        (position.pixels + delta).clamp(0.0, position.maxScrollExtent),
      );
      if (position.pixels >= position.maxScrollExtent - 1) down = false;
      if (position.pixels <= 1) down = true;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
    }
    sw.stop();
    return sw;
  }

  testWidgets('benchmark scroll 30 frame daftar pengumuman', (tester) async {
    // Warm-up sekali agar JIT dan layout cache tidak membiaskan hasil.
    await pumpAndScroll(tester);
    final sw = await pumpAndScroll(tester);
    final total = sw.elapsedMicroseconds / 1000;
    // ignore: avoid_print
    print(
      'BENCH frames=$frames total_ms=${total.toStringAsFixed(1)} '
      'per_frame_ms=${(total / frames).toStringAsFixed(2)}',
    );
  }, timeout: const Timeout(Duration(minutes: 2)));
}
