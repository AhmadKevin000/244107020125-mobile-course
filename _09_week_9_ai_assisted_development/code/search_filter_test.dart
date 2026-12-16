import 'package:flutter_test/flutter_test.dart';

import 'package:_07_week_7_clean_architecture/features/announcements/domain/entities/announcement.dart';
import 'package:_07_week_7_clean_architecture/features/announcements/domain/usecases/search_announcements.dart';

void main() {
  const search = SearchAnnouncements();
  const list = [
    Announcement(
      id: '1',
      title: 'Beasiswa prestasi',
      body: 'Pendaftaran dibuka',
    ),
    Announcement(
      id: '2',
      title: 'Pembayaran UKT dibuka',
      body: 'Batas 30 Oktober',
    ),
    Announcement(
      id: '3',
      title: 'Jadwal kuliah berubah',
      body: 'Pindah ruang A2',
    ),
    Announcement(id: '4', title: 'BEASISWA eksternal', body: 'Batch kedua'),
  ];

  test('query kosong mengembalikan daftar tanpa filter', () {
    expect(search.call(list, ''), hasLength(4));
  });

  test('filter abaikan huruf besar/kecil', () {
    expect(search.call(list, 'beasiswa'), hasLength(2));
  });

  test('query tak cocok mengembalikan kosong', () {
    expect(search.call(list, 'zzz-tak-ada'), isEmpty);
  });
}
