import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/announcement_repository_impl.dart';
import '../../domain/entities/announcement.dart';
import '../../domain/repositories/announcement_repository.dart';
import '../../domain/usecases/get_announcements.dart';
import '../../domain/usecases/search_announcements.dart';

/// DI terpusat untuk fitur announcements. Widget hanya membaca state di
/// bawah, tidak pernah menyentuh repository atau data mock secara langsung.

final announcementRepositoryProvider = Provider<AnnouncementRepository>((ref) {
  return const AnnouncementRepositoryImpl();
});

final getAnnouncementsProvider = Provider<GetAnnouncements>((ref) {
  return GetAnnouncements(ref.watch(announcementRepositoryProvider));
});

final searchAnnouncementsProvider = Provider<SearchAnnouncements>(
  (ref) => const SearchAnnouncements(),
);

/// State daftar pengumuman untuk UI.
final announcementsProvider = FutureProvider<List<Announcement>>((ref) async {
  final result = await ref.watch(getAnnouncementsProvider).call();
  if (result.failure != null) throw result.failure!;
  return result.announcements;
});

/// Kata kunci pencarian yang diketik pengguna (state UI saja).
///
/// Riverpod 3 sudah menghapus `StateProvider`; state mutable modern
/// ditulis dengan [Notifier].
class SearchQuery extends Notifier<String> {
  static const _debounce = Duration(milliseconds: 300);
  Timer? _timer;

  @override
  String build() {
    ref.onDispose(() => _timer?.cancel());
    return '';
  }

  /// Menyimpan query dengan debounce 300 ms (optimasi Minggu 11): ketikan
  /// cepat tidak memicu re-filter list pada setiap keystroke, hanya setelah
  /// pengguna berhenti mengetik.
  void set(String value) {
    _timer?.cancel();
    _timer = Timer(_debounce, () => state = value);
  }
}

final searchQueryProvider = NotifierProvider<SearchQuery, String>(
  SearchQuery.new,
);

/// Daftar pengumuman hasil filter pencarian judul. Logika filter ada di
/// use case domain [SearchAnnouncements], bukan di widget.
final filteredAnnouncementsProvider = Provider<List<Announcement>>((ref) {
  final items = ref.watch(announcementsProvider).value ?? const [];
  final query = ref.watch(searchQueryProvider);
  return ref.watch(searchAnnouncementsProvider).call(items, query);
});

/// State satu pengumuman berdasarkan id (untuk halaman detail & deep link).
final announcementByIdProvider = FutureProvider.family<Announcement, String>((
  ref,
  id,
) async {
  final result = await ref.watch(announcementRepositoryProvider).fetchById(id);
  if (result.failure != null) throw result.failure!;
  return result.announcement!;
});
