import '../entities/announcement.dart';

/// Aturan pencarian judul pengumuman.
///
/// Murni domain: tidak tahu Riverpod, Dio, maupun widget. Query kosong
/// berarti tanpa filter (kembalikan daftar apa adanya).
class SearchAnnouncements {
  const SearchAnnouncements();

  List<Announcement> call(List<Announcement> items, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((a) => a.title.toLowerCase().contains(q)).toList();
  }
}
