import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:_07_week_7_clean_architecture/features/announcements/domain/entities/announcement.dart';

/// Benchmark UI (Minggu 11): membandingkan dua pola daftar pada konten yang
/// identik —
/// 1. eager  : ListView dengan `children` penuh (semua tile di-build di awal);
/// 2. lazy   : ListView.builder (tile hanya di-build saat masuk viewport).
/// Metrik: jumlah tile yang di-build, wall-clock build awal, dan wall-clock
/// 30 frame scroll bolak-balik. Dataset benchmark 300 item sintetis.
class _Tile extends StatelessWidget {
  const _Tile(this.item, this.onBuild);

  final Announcement item;
  final VoidCallback onBuild;

  @override
  Widget build(BuildContext context) {
    onBuild();
    return Card(
      child: ListTile(
        title: Text(item.title),
        subtitle: Text(item.body),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

List<Announcement> _dataset(int n) => List.generate(
  n,
  (i) => Announcement(
    id: '${i + 1}',
    title: 'Pengumuman ${i + 1}',
    body: 'Isi pengumuman nomor ${i + 1} untuk skenario pengukuran performa.',
  ),
);

void main() {
  const n = 300;
  const frames = 30;

  final data = _dataset(n);
  int builds = 0;

  Future<void> pumpEager(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final item in _dataset(n)) _Tile(item, () => builds++),
          ],
        ),
      ),
    ),
  );

  Future<void> pumpLazy(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: n,
          itemBuilder: (context, index) => _Tile(data[index], () => builds++),
        ),
      ),
    ),
  );

  Future<double> scrollFrames(WidgetTester tester) async {
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    position.jumpTo(0);
    await tester.pump();
    builds = 0;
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
    return sw.elapsedMicroseconds / 1000 / frames;
  }

  testWidgets('benchmark eager vs lazy daftar pengumuman', (tester) async {
    // --- Eager ---
    builds = 0;
    final s0 = Stopwatch()..start();
    await pumpEager(tester);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    s0.stop();
    final eagerInitialBuilds = builds;
    await scrollFrames(tester); // warm-up
    final eagerScroll = await scrollFrames(tester);
    // ignore: avoid_print
    print(
      'BENCH_EAGER initial_builds=$eagerInitialBuilds '
      'initial_ms=${s0.elapsedMilliseconds} '
      'scroll_per_frame_ms=${eagerScroll.toStringAsFixed(2)}',
    );

    // --- Lazy ---
    builds = 0;
    final s1 = Stopwatch()..start();
    await pumpLazy(tester);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    s1.stop();
    final lazyInitialBuilds = builds;
    await scrollFrames(tester); // warm-up
    final lazyScroll = await scrollFrames(tester);
    // ignore: avoid_print
    print(
      'BENCH_LAZY initial_builds=$lazyInitialBuilds '
      'initial_ms=${s1.elapsedMilliseconds} '
      'scroll_per_frame_ms=${lazyScroll.toStringAsFixed(2)}',
    );
  }, timeout: const Timeout(Duration(minutes: 2)));
}
