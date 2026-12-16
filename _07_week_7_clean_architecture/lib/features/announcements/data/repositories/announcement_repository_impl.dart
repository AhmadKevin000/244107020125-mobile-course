import '../../../../core/failures.dart';
import '../../domain/entities/announcement.dart';
import '../../domain/repositories/announcement_repository.dart';

/// Implementasi [AnnouncementRepository] dengan data mock in-memory.
///
/// Karena belum ada serialisasi (JSON/SQLite), entity dipakai langsung tanpa
/// model perantara — menambah model passthrough kosong hanya akan menjadi
/// over-engineering.
///
/// Dataset diperbesar menjadi 30 item (Minggu 11) agar skenario scroll dan
/// pengukuran performa list menjadi representatif.
class AnnouncementRepositoryImpl implements AnnouncementRepository {
  const AnnouncementRepositoryImpl();

  static const _titles = [
    'Pembayaran UKT dibuka',
    'Beasiswa prestasi',
    'Jadwal kuliah berubah',
    'Ujian tengah semester',
    'Lomba UI/UX polinema',
    'Seminar karier tech',
    'Pendaftaran UKM dibuka',
    'Pengumpulan KRS ulang',
    'Wisuda periode XXII',
    'Bimbingan skripsi',
    'Bengkel lintas prodi',
    'Pertukaran mahasiswa',
    'Workshop flutter lanjut',
    'Konseling akademik',
    'Fakultas pintu A ditutup',
    'Kuota internet kampus',
    'Vaksinasi gratis',
    'Pengambilan ijazah',
    'Praktikum presisi',
    'Magang batch 2026',
    'Beasiswa zons',
    'Pemilihan ketua BEM',
    'Sertifikasi cloud',
    'Rapat prodi TI',
    'Kurikulum baru 2026',
    'Praktek lapangan',
    'Seminar robotik',
    'Lomba hackathon 48 jam',
    'Pendaftaran TA-2',
    'Ekstrakurikuler bahasa',
  ];

  static final _items = List<Announcement>.generate(
    _titles.length,
    (index) => Announcement(
      id: '${index + 1}',
      title: _titles[index],
      body:
          'Pengumuman ${index + 1} dari sekretariat — dibuat untuk '
          'skenario pengujian performa daftar panjang.',
    ),
  );

  /// Indeks O(1) untuk lookup by id (optimasi Minggu 11; sebelumnya linear
  /// scan O(n) pada setiap pembukaan halaman detail / deep link).
  static final _byId = {for (final item in _items) item.id: item};

  @override
  Future<({List<Announcement> announcements, Failure? failure})>
  fetchAnnouncements() async {
    return (announcements: _items, failure: null);
  }

  @override
  Future<({Announcement? announcement, Failure? failure})> fetchById(
    String id,
  ) async {
    final item = _byId[id];
    if (item != null) return (announcement: item, failure: null);
    return (
      announcement: null,
      failure: const LocalFailure('Pengumuman tidak ditemukan.'),
    );
  }
}
