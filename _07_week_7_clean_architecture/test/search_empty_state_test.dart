import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:_07_week_7_clean_architecture/features/announcements/domain/entities/announcement.dart';
import 'package:_07_week_7_clean_architecture/features/announcements/presentation/pages/home_page.dart';
import 'package:_07_week_7_clean_architecture/features/announcements/presentation/providers/announcement_providers.dart';

class _FixedQuery extends SearchQuery {
  _FixedQuery(this._value);

  final String _value;

  @override
  String build() => _value;
}

void main() {
  Future<void> pumpHome(WidgetTester tester, {required String query}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          announcementsProvider.overrideWith(
            (ref) async => const [
              Announcement(
                id: '1',
                title: 'Beasiswa prestasi',
                body: 'Pendaftaran dibuka',
              ),
            ],
          ),
          searchQueryProvider.overrideWith(() => _FixedQuery(query)),
        ],
        child: const MaterialApp(home: HomePage()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('query tidak cocok menampilkan empty state', (tester) async {
    await pumpHome(tester, query: 'zzz-tak-ada');

    expect(find.text('Tidak ada pengumuman yang cocok'), findsOneWidget);
    expect(find.text('Beasiswa prestasi'), findsNothing);
  });

  testWidgets('query cocok menampilkan daftar tanpa empty state', (
    tester,
  ) async {
    await pumpHome(tester, query: 'beasiswa');

    expect(find.text('Tidak ada pengumuman yang cocok'), findsNothing);
    expect(find.text('Beasiswa prestasi'), findsOneWidget);
  });
}
