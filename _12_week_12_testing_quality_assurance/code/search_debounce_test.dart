import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:_07_week_7_clean_architecture/features/announcements/domain/entities/announcement.dart';
import 'package:_07_week_7_clean_architecture/features/announcements/presentation/pages/home_page.dart';
import 'package:_07_week_7_clean_architecture/features/announcements/presentation/providers/announcement_providers.dart';

/// Widget test perilaku debounce 300 ms (Minggu 12): ketikan tidak boleh
/// memicu re-filter di setiap keystroke; daftar menyaring setelah pengguna
/// berhenti mengetik.
void main() {
  final dataset = List.generate(
    5,
    (i) => Announcement(id: '${i + 1}', title: 'Pengumuman $i', body: 'Body'),
  );

  Future<void> pumpHome(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [announcementsProvider.overrideWith((ref) async => dataset)],
        child: const MaterialApp(home: HomePage()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('daftar belum tersaring di tengah jendela debounce', (
    tester,
  ) async {
    await pumpHome(tester);

    await tester.enterText(find.byType(TextField), '1');
    await tester.pump(const Duration(milliseconds: 100));

    // Masih dalam jendela debounce: daftar belum tersaring.
    expect(find.text('Pengumuman 2'), findsOneWidget);
  });

  testWidgets('daftar tersaring setelah debounce selesai', (tester) async {
    await pumpHome(tester);

    await tester.enterText(find.byType(TextField), '3');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(find.text('Pengumuman 3'), findsOneWidget);
    expect(find.text('Pengumuman 2'), findsNothing);
  });

  testWidgets('ketikan cepat beruntun hanya memicu satu filter akhir', (
    tester,
  ) async {
    await pumpHome(tester);

    await tester.enterText(find.byType(TextField), '1');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(find.byType(TextField), '4');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    // Query pertama dibatalkan; hasil akhir mengikuti query terakhir.
    expect(find.text('Pengumuman 4'), findsOneWidget);
    expect(find.text('Pengumuman 1'), findsNothing);
  });
}
