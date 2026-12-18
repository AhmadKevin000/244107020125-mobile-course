# Week 12 — Testing & Quality Assurance

**Nama:** Ahmad Kevin Malik Zakaria
**NIM:** 244107020125
**Kelas:** TI-3E
**Codelab:** Modul 12 — Testing & Quality Assurance
**Project:** `_07_week_7_clean_architecture` (Campus Notify)
**Branch:** `feat/testing-week12` → `develop` → `main`

---

## 1. Ringkasan

Menambah lapisan pengujian pada Campus Notify (project week 5–11) yang sudah
memiliki 41 test unit/widget dari minggu-minggu sebelumnya:

| Pengujian baru | Jenis | Yang diperiksa |
|---|---|---|
| `test/repository_fetch_by_id_test.dart` | Unit (3 kasus) | Lookup by id: sukses, tidak ditemukan (LocalFailure), keunikan id pada 30 item dataset |
| `test/search_debounce_test.dart` | Widget (3 kasus) | Debounce 300 ms: belum tersaring di tengah jendela debounce, tersaring setelah selesai, ketikan beruntun hanya memicu filter akhir |
| `integration_test/app_test.dart` | Integrasi (1 alur) | Login → beranda (30 item) → scroll ke footer lazy → kembali ke atas → pencarian menyaring → buka detail |

Hasil: **47/47 test pass**, coverage **82%** baris (340/410, lcov), integration
test lulus di emulator.

## 2. Skenario yang dicatat

Tiga skenario perilaku (sesuai instruksi codelab, termasuk kasus tepi dan
kegagalan):

1. **Sukses:** login dengan kredensial valid → daftar pengumuman tampil →
   membuka detail (integration test).
2. **Kasus tepi:** query pencarian diketik cepat beruntun — hanya filter
   terakhir yang diterapkan (debounce membatalkan timer sebelumnya).
3. **Kegagalan:** `fetchById('tidak-ada')` mengembalikan `LocalFailure`
   (bukan melempar exception dan bukan diam-diam null tanpa penanda).

## 3. Kendala integration test (didokumentasikan jujur)

- `pumpAndSettle()` menggantung karena `CircularProgressIndicator`
  beranimasi terus — diganti loop `pump` dengan jendela waktu tetap plus
  polling `waitUntil(finder)`.
- `tester.pageBack()` menuntut back button Cupertino (0 match), dan
  `find.byType(BackButton)` / `find.byTooltip('Back')` juga 0 match pada
  AppBar detail — alur akhirnya disusun ulang agar tidak membutuhkan
  navigasi mundur: footer lazy diuji dengan scroll sebelum membuka detail.
- Ekspektasi `find.text('Debug FCM')` yang dulu lulus di widget test
  (ListView eager) kini **harus scroll dulu** — footer memang dibangun lazy
  sejak optimasi week 11; integration test ini justru membuktikan perilaku
  lazy tersebut di perangkat.

Perintah yang dipakai:

```
flutter test integration_test/app_test.dart -d emulator-5554
```

## 4. Hasil pemeriksaan

| Pemeriksaan | Perintah | Hasil |
|---|---|---|
| Analisis statis | `flutter analyze` | 1 issue (`package_names` — keputusan tertulis week 7) |
| Format | `dart format --set-exit-if-changed .` | 0 changed, exit 0 |
| Unit + widget | `flutter test --coverage` | **47/47 pass**, coverage 82% |
| Integrasi | `flutter test integration_test/app_test.dart -d emulator-5554` | **1/1 pass** di emulator |

Bukti di `screenshots/`:

- `28-testing-gates-week12.png` — output analyze/format/test/coverage +
  hasil integration test di emulator.
- `29-git-week12.png` — riwayat commit.
- `30-integration-app-week12.png` — layar emulator saat integration test.

## 5. Temuan yang belum terselesaikan

- `ai_api.dart` (17%) dan `assistant_repository_impl.dart` (30%) masih
  renggang — terkena dampak dependensi `flutter_secure_storage` dan
  panggilan HTTP; bisa ditingkatkan dengan mocking channel platform.
- `auth_providers.dart` (55%) — jalur error Snackbar belum teruji widget.
- Cakupan 82% adalah angka baris yang dieksekusi, bukan jaminan perilaku;
  cabang penting yang tersisa didokumentasikan di `docs/lcov.info`.

## 6. Refleksi

**Bug apa yang paling mungkin terlewat tanpa pengujian yang Anda tulis?**
Bug debounce: tanpa widget test waktu, ketikan beruntun bisa memicu filter
untuk query yang sudah tidak diketik (timer pertama tidak dibatalkan) —
bug yang nyaris mustahil terlihat di manual test dan hanya muncul pada
ketikan cepat. Juga regresi "data error diperlakukan sebagai daftar kosong"
pada repository.

**Bagian mana yang perlu fake, dan bagaimana fake itu membuat pengujian
lebih konsisten?**
Semua yang menyentuh dunia luar: repository (`FakeAnnouncementRepository`
dengan kasus fail deterministik), dataset pengumuman (override provider),
dan waktu (pump durasi virtual untuk debounce, bukan `Future.delayed`
nyata). Konsistensinya: hasil tidak bergantung pada jaringan, urutan test,
atau kecepatan mesin.

**Apa perbedaan nilai yang diberikan pengujian widget dan pengujian
integrasi pada fitur Anda?**
Widget test menangkap regresi perilaku lokal secara cepat dan deterministik
(debounce, empty state, validasi form). Integration test menangkap yang
tidak terlihat di test lokal: urutan navigasi nyata, dependensi startup
(Firebase), dan efek optimasi week 11 terhadap struktur widget di
perangkat (footer lazy tidak ada sampai discroll). Nilai keduanya
saling melengkapi — integration test mahal, jadi cukup satu alur utama;
widget test menutup sisanya.

---

*Referensi codelab: https://jti-polinema.github.io/flutter-codelab/*
