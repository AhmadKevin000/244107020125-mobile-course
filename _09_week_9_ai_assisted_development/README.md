# Laporan Praktikum Pemrograman Mobile - Week 9

## AI-assisted Development / Vibe Coding

---

## Identitas Mahasiswa

* **Nama:** Ahmad Kevin Malik Zakaria
* **NIM:** 244107020125
* **Kelas:** TI-3E
* **Mata Kuliah:** Pemrograman Mobile
* **Topik:** AI-assisted Development (prompt → generate → verify → test → refactor → explain)

---

## Project yang Dikembangkan

Tetap pada project **Campus Notify** (`_07_week_7_clean_architecture/`, hasil review
Minggu 8) — codelab minggu 9 menambahkan **satu fitur kecil dengan AI**, bukan project baru.

### Fitur: Pencarian Judul Pengumuman + Empty State

| Aspek | Implementasi |
| --- | --- |
| Logika filter (murni domain) | `SearchAnnouncements` — use case di `domain/usecases/`, tidak tahu Riverpod/Dio/widget |
| State query (Riverpod 3) | `SearchQuery extends Notifier<String>` + `NotifierProvider` |
| Daftar hasil filter | `filteredAnnouncementsProvider` menurunkan hasil dari `announcementsProvider` + query |
| UI | `TextField` pencarian di HomePage + empty state `Icons.search_off` "Tidak ada pengumuman yang cocok" |

---

## Siklus Generate → Explain

```text
1. Prompt  -> formula 5 slot + konteks struktur project
2. Generate -> use case + provider + UI + test dari AI
3. Verify  -> baca baris, grep import domain, cek API vs pubspec.lock
4. Test    -> analyze + 5 test baru (3 unit + 2 widget)
5. Refactor-> fix case-sensitive + migrasi API Riverpod 3
6. Explain -> setiap keputusan dijelaskan di docs/ai-log.md
```

### Prompt inti (formula 5 slot)

```text
Peran: senior Flutter dev
Konteks: Campus Notify — feature-first Clean Architecture
(presentation -> domain <- data), Riverpod, mock repository Dio.
Tugas: tambah pencarian judul pengumuman di HomePage + empty state.
Batas: jangan ubah arsitektur; filter WAJIB di domain use case; maks 80 baris.
Output: kode + minimal 1 test sukses + 1 test gagal + cara uji manual.
```

Prompt mentah dan output awal AI tersimpan di
[`docs/ai-log.md`](docs/ai-log.md).

---

## Halusinasi AI yang Ditemukan + Bukti

### Temuan 1 — Logika yakin tapi salah: filter case-sensitive

`title.contains(query)` dari AI **gagal** menemukan "Beasiswa prestasi" untuk
query "beasiswa". Dibuktikan dengan **test merah**:

```dart
test('filter abaikan huruf besar/kecil', () {
  final hasil = SearchAnnouncements().call(list, 'beasiswa');
  expect(hasil, hasLength(2)); // GAGAL pada kode awal AI (hasil 1)
});
```

Perbaikan: bandingkan versi lowercase di kedua sisi → test hijau.

### Temuan 2 — Package kadaluarsa: `StateProvider` tidak ada di Riverpod 3

Output awal AI memakai `StateProvider<String>` (API Riverpod 2), sedangkan
`pubspec.lock` project memakai **flutter_riverpod 3.4.3** yang sudah menghapusnya.

Bukti `flutter analyze` sebelum diperbaiki:

```text
error • The function 'StateProvider' isn't defined.
       announcement_providers.dart:32:29 • undefined_function
```

Perbaikan: migrasi ke `Notifier` + `NotifierProvider` (API modern Riverpod 3).

---

## Tabel Terima/Tolak Saran AI

| # | Temuan/Saran AI | Verifikasi | Keputusan | Alasan |
| --- | --- | --- | --- | --- |
| 1 | Filter case-sensitive | **Test merah** membuktikan bug | **Diterima + diperbaiki** | UX wajib tak peduli kapitalisasi |
| 2 | `StateProvider` (API v2) | `analyze` error + `pubspec.lock` v3.4.3 | **Diterima + refactor** | API modern Riverpod 3: `Notifier` |
| 3 | `announcementsProvider.value` bisa null saat loading | Direproduksi — hasil sementara `const []` | Diterima sebagai catatan | Perilaku aman: empty state sesaat, tanpa crash |
| 4 | TextField butuh `TextEditingController` | Tidak ada kebutuhan nyata (query cukup dari Riverpod) | **Ditolak** | Menambah state tanpa manfaat |
| 5 | Search juga di body, bukan hanya judul | Fakta benar, tapi di luar scope | **Ditolak** | Batas fitur minggu 9: satu fitur kecil |
| 6 | `AnimatedSwitcher` untuk empty state | Gaya, bukan kebenaran | **Ditolak** | Nitpick visual; formatter/style bukan prioritas review |

Detail lengkap per file di [`docs/ai-log.md`](docs/ai-log.md).

---

## Bukti Mesin Hijau

```text
flutter analyze  -> 1 info (nama package, keputusan tertulis week 8)
dart format      -> 0 changed
flutter test     -> 33/33 passed (5 test baru)
```

Import `domain/` diverifikasi tetap steril (grep: `search_announcements.dart`
hanya mengimpor entity — bebas Flutter/Dio/SQLite).

---

## Uji Manual di Emulator (3 Query)

App dijalankan pada `emulator-5554`, menguji query kosong, cocok, dan tak cocok:

| Query kosong (daftar penuh) | Query "beasiswa" (hasil filter) | Query "zzz-tak-ada" (empty state) |
| :---: | :---: | :---: |
| ![Kosong](screenshots/19-search-kosong-week9.png) | ![Cocok](screenshots/20-search-cocok-week9.png) | ![Empty](screenshots/21-search-empty-state-week9.png) |

---

## Kode (folder `code/`)

| File | Isi |
| --- | --- |
| [`code/search_announcements.dart`](code/search_announcements.dart) | Use case filter murni domain |
| [`code/announcement_providers.dart`](code/announcement_providers.dart) | DI + state query + hasil filter |
| [`code/search_filter_test.dart`](code/search_filter_test.dart) | 3 unit test filter |
| [`code/search_empty_state_test.dart`](code/search_empty_state_test.dart) | 2 widget test empty state |
| [`code/pr-diff.patch`](code/pr-diff.patch) | Diff lengkap PR |
| [`docs/ai-log.md`](docs/ai-log.md) | Prompt, output AI, verifikasi, keputusan |

---

## Refleksi

**Q1: Satu halusinasi AI apa yang ditemukan dan bagaimana membuktikannya?**
Dua: (1) filter case-sensitive — dibuktikan dengan test merah yang gagal terhadap
kode awal AI; (2) `StateProvider` yang sudah dihapus di Riverpod 3 — dibuktikan
dengan error `flutter analyze` dan versi `pubspec.lock`. Keduanya tidak bisa
dibuktikan dengan "merasa yakin", hanya lewat test/analyze.

**Q2: Prompt mana yang paling membantu dan apa yang diubah?**
Prompt 5 slot dengan batas eksplisit ("filter WAJIB di domain use case, widget
tidak boleh memfilter") paling membantu — hasil AI langsung mengikuti struktur
layer. Yang kutambahkan setelahnya: perintah menyebut versi Riverpod dari
`pubspec.yaml` agar AI tidak memakai API kadaluarsa.

**Q3: Satu refactor apa yang dilakukan pada kode AI?**
(1) `contains` langsung diganti perbandingan lowercase; (2) `StateProvider`
dimigrasi ke `Notifier`; (3) usulan `AnimatedSwitcher` disederhanakan menjadi
empty state statis agar mudah diuji.

**Q4: Keputusan terima/tolak mana yang paling sulit?**
Menolak saran "search juga di body". Fakta AI-nya benar dan berguna, tetapi
batas fitur minggu ini adalah satu fitur kecil yang mudah diverifikasi —
menambah cakupan pencarian berarti menambah permukaan test. Keputusannya:
diterima sebagai issue backlog, bukan digarap sekarang.
