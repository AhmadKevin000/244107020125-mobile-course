import 'package:flutter_test/flutter_test.dart';

import 'package:_07_week_7_clean_architecture/core/failures.dart';
import 'package:_07_week_7_clean_architecture/features/announcements/data/repositories/announcement_repository_impl.dart';

/// Unit test untuk optimasi lookup O(1) pada repository mock (Minggu 12:
/// menguji perilaku, bukan implementasi — termasuk kasus tepi tidak ditemukan).
void main() {
  group('AnnouncementRepositoryImpl.fetchById', () {
    test('mengembalikan pengumuman yang cocok', () async {
      final repo = const AnnouncementRepositoryImpl();

      final result = await repo.fetchById('1');

      expect(result.failure, isNull);
      expect(result.announcement, isNotNull);
      expect(result.announcement!.id, '1');
    });

    test('mengembalikan LocalFailure untuk id yang tidak ada', () async {
      final repo = const AnnouncementRepositoryImpl();

      final result = await repo.fetchById('tidak-ada');

      expect(result.announcement, isNull);
      expect(result.failure, isA<LocalFailure>());
    });

    test('dataset yang disajikan memiliki id unik', () async {
      final repo = const AnnouncementRepositoryImpl();

      final result = await repo.fetchAnnouncements();

      final ids = result.announcements.map((a) => a.id).toSet();
      expect(ids.length, result.announcements.length);
      expect(result.announcements.length, 30);
    });
  });
}
