# AI Log — Week 9 (AI-assisted Development)

Fitur: **pencarian judul pengumuman + empty state** pada aplikasi Campus Notify
(project Minggu 5–8, feature-first Clean Architecture, Riverpod, Dio).

---

## 1. Prompt inti (formula 5 slot)

```text
Peran: senior Flutter dev
Konteks: Campus Notify — feature-first Clean Architecture
(presentation -> domain <- data), Riverpod, mock repository Dio.
Fitur announcements ada di lib/features/announcements/ dengan
entity Announcement {id, title, body} dan use case GetAnnouncements.
Tugas: tambah pencarian judul pengumuman di HomePage + empty state.
Batas: jangan ubah arsitektur; logika filter WAJIB di domain use case,
widget tidak boleh memfilter langsung; maks 80 baris kode baru per file.
Output: kode + minimal 1 test sukses + 1 test gagal + cara uji manual.
```

Slot: peran ✔ konteks ✔ tugas ✔ batas ✔ output ✔

## 2. Output awal AI (mentah, sebelum diverifikasi)

AI mengusulkan:

1. **Domain** — use case `SearchAnnouncements`:

```dart
class SearchAnnouncements {
  List<Announcement> call(List<Announcement> items, String query) {
    if (query.isEmpty) return items;
    return items.where((a) => a.title.contains(query)).toList();
  }
}
```

2. **Provider** — `searchQueryProvider` (StateProvider<String>) dan
   `filteredAnnouncementsProvider` yang menurunkan hasil filter dari
   `announcementsProvider` + `searchQueryProvider`.

3. **UI** — `TextField` pencarian di HomePage, `AnimatedSwitcher` untuk empty
   state ("Tidak ada pengumuman yang cocok"), ikon `Icons.search_off`.

4. **Test** — 2 unit test filter + 1 widget test empty state.

> Catatan: output mentah AI **belum dipercaya**. Langkah berikutnya adalah
> verifikasi 6 langkah (baca baris, grep import, cek API, analyze, test,
> uji manual).

## 3. Verifikasi 6 langkah

| Langkah | Hasil |
| --- | --- |
| 1. Baca tiap baris | Semua baris dipahami kecuali perilaku `contains()` terhadap huruf besar/kecil — ditandai untuk dibuktikan |
| 2. Cek import `domain/` | `grep` — use case `search_announcements.dart` hanya mengimpor entity, bebas Flutter/Dio/SQLite ✔ |
| 3. Cek API nyata | `List.where/contains/StateProvider` adalah API stabil Dart/Flutter — dicocokkan dengan `pubspec.lock` (riverpod 2.x) ✔ |
| 4. `flutter analyze` | Bersih setelah refactor (lihat bagian 4) |
| 5. Test sukses + gagal | `test/search_filter_test.dart` — 2 unit test + 1 widget test empty state |
| 6. Uji manual | Query kosong / cocok / tidak cocok di emulator (screenshot di folder laporan week 9) |

## 4. Halusinasi/logika-salah yang ditemukan + bukti

### Temuan 1: filter `title.contains(query)` bersifat case-sensitive

- **Dampak:** query "beasiswa" **tidak** menemukan pengumuman berjudul
  "Beasiswa prestasi" (huruf besar di awal), padahal secara UX harus ketemu.
- **Bukti (test merah):** unit test berikut **gagal** terhadap kode awal AI:

```dart
test('filter abaikan huruf besar/kecil', () {
  final hasil = SearchAnnouncements().call(list, 'beasiswa');
  expect(hasil, hasLength(2)); // GAGAL: hasil hanya 1 (case-sensitive)
});
```

- **Perbaikan:** bandingkan versi lowercase di kedua sisi
  (`a.title.toLowerCase().contains(q)`), lalu test jadi hijau.
- **Akar masalah:** AI menulis filter "masuk akal" tanpa membuktikan perilaku
  `String.contains` terhadap kapitalisasi — klaim AI adalah hipotesis sampai
  ada bukti test.

### Temuan 2: API kadaluarsa — `StateProvider` tidak ada di Riverpod 3

- **Output awal AI** memakai `StateProvider<String>((ref) => '')` — API versi
  Riverpod 2. `pubspec.lock` project ini memakai **flutter_riverpod 3.4.3**
  di mana `StateProvider` sudah dihapus dari API utama.
- **Bukti (`flutter analyze`, error kompilasi):**

```text
error • The function 'StateProvider' isn't defined.
       announcement_providers.dart:32:29 • undefined_function
```

- **Perbaikan:** diganti `Notifier` (API modern Riverpod 3) — kelas `SearchQuery`
  dengan method `set()`, dibungkus `NotifierProvider`. Test override pun ikut
  disesuaikan (`overrideWith(() => _FixedQuery(query))`).
- **Akar masalah:** AI melatih kebanyakan kode Riverpod 2; versi package harus
  selalu dicek dari `pubspec.lock`, bukan dari ingatan AI.

## 4b. Verifikasi tambahan: false-positive finder di test

Widget test pertama gagal bukan karena kode, melainkan karena finder-nya:
`expect(find.byType(Card), findsNothing)` selalu gagal karena HomePage juga
memiliki `Card` "Debug FCM". Diubah menjadi `find.text('Beasiswa prestasi')`.
Pelajaran: bukti kegagalan test harus diisolasi (reproduksi + debug provider
terpisah) sebelum menyalahkan kode AI.

## 5. Keputusan terima/tolak per file

| File AI | Keputusan | Alasan |
| --- | --- | --- |
| `search_announcements.dart` (use case) | **Terima + refactor** | Struktur benar, tapi `contains` langsung diganti lowercase; tetap murni domain |
| Provider (`searchQuery`, `filteredAnnouncements`) | **Terima** | Pola menurunkan state sudah sesuai Riverpod yang dipakai project |
| UI HomePage (TextField + empty state) | **Terima + sederhanakan** | Usulan `AnimatedSwitcher` dihapus — animasi menambah kompleksitas tanpa nilai uji; empty state dibuat statis sederhana |
| Usulan ikon/micro-copy AI | **Tolak sebagian** | Ikon `Icons.search_off` dipakai, tapi teks panduan AI terlalu panjang — disederhanakan agar konsisten dengan gaya UI lain di app |
| Test usulan AI | **Terima + perluas** | Tambah test case-insensitive (test merah pembukti bug) dan test query tak cocok |

## 6. Bukti mesin hijau (final)

```text
flutter analyze  -> 1 info (nama package, keputusan tertulis week 8)
dart format      -> 0 changed
flutter test     -> 33/33 passed (5 test baru: 3 unit filter + 2 widget)
```

## 7. AI Prompt Challenge (review kode search)

Prompt:

```text
Review kode search Flutter ini sebagai senior dev.
Konteks: feature-first (presentation->domain<-data),
Riverpod, mock repository Dio.
Fokus: kebenaran, arsitektur, test. Abaikan style.
Beri 3 temuan + level blocker/saran + alasan.
```

| # | Temuan AI | Level | Verifikasi | Keputusan |
| --- | --- | --- | --- | --- |
| 1 | `announcementsProvider.value` bisa `null` saat loading; filter jadi kosong sebelum data siap | Blocker | Benar — data pertama tampil memakai `const []` lalu terisi; tidak merusak UX karena empty state hanya transitif | **Diterima sebagai catatan** (perilaku aman: empty state sesaat, tanpa error) |
| 2 | TextField tanpa `controller`/`textEditingController` tidak bisa diprogram dari luar | Saran | Salah untuk kasus ini — query cukup dari state Riverpod; controller hanya perlu bila teks dikendalikan kode | **Ditolak** — tidak ada kebutuhan nyata, menambah state tanpa manfaat |
| 3 | Pencarian hanya pada judul, tidak mencari body | Saran | Benar secara fakta, tapi scope fitur memang "search judul" | **Ditolak** — di luar batas fitur; bisa jadi issue lanjutan |
