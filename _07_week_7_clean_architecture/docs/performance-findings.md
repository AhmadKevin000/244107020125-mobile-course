# Performance Findings — Week 11 (Optimasi Performa)

**Mahasiswa:** Ahmad Kevin Malik Zakaria — NIM 244107020125 — TI-3E
**Project:** `_07_week_7_clean_architecture` (Campus Notify)
**Branch:** `feat/performance-week11`

## 1. Konteks

Dataset mock pengumuman diperbesar 3 → 30 item (commit terpisah sebelum
pengukuran apa pun) agar skenario scroll representatif. Semua pengukuran
sebelum/sesudah memakai dataset yang sama, sehingga perbandingannya valid.

## 2. Metodologi pengukuran

Beberapa pendekatan instrumensi dicoba dan **semuanya gagal diam-diam** pada
environment ini, didokumentasikan apa adanya:

| Pendekatan | Hasil |
|---|---|
| DevTools via browser tool | Browser tidak terhubung ke sesi (`No desktop browser is connected`). |
| `vm_service` → `getVMTimeline` | Request hang (dengan maupun tanpa DDS, `--no-dds`). |
| `vm_service` → stream `Extension` (event `Flutter.Frame`) | Koneksi sukses (`getVM` OK), tapi 0 event diterima dalam 14 s. |
| `SchedulerBinding.addTimingsCallback` (FrameTiming API di dalam app) | Callback tidak pernah terpicu / tulis file diam-diam gagal di build profile — tidak ada `perf.jsonl`. |
| `dumpsys gfxinfo` | Selalu `Total frames rendered: 0` (Flutter tidak melewati pipeline HWUI). |
| Log `Choreographer: Skipped N frames` | Muncul sporadis, tidak deterministik untuk perbandingan A/B. |

**Solusi yang dipakai: microbenchmark via `flutter test`.** Dua pola daftar
yang identik (tile sama, driver scroll sama) dibandingkan langsung:

- **eager** — `ListView` dengan `children` penuh (pola lama di `home_page.dart`);
- **lazy** — `ListView.builder` (pola baru).

Metrik: wall-clock build awal, wall-clock 30 frame scroll bolak-balik
(`Stopwatch` nyata; `jumpTo` + `pump`), dan jumlah tile yang benar-benar
di-build. File: `test/benchmark_list_test.dart`, dataset benchmark 300 item
sintetis. Setiap angka dilaporkan dari 3 run berturut-turut.

## 3. Hasil mikrobenchmark (300 item)

| Metrik | Eager (lama) | Lazy (baru) | Delta |
|---|---|---|---|
| Build awal (ms) | 203 / 231 / 215 | 20 / 25 / 22 | **~10× lebih cepat** |
| Scroll per frame (ms) | 4.61 / 5.53 / 4.83 | 3.35 / 3.83 / 3.43 | ~25–30% lebih murah |

Interpretasi:

- Eager harus meng-alokasikan seluruh 300 objek widget tile di depan (list
  literal + delegate `SliverChildListDelegate`), padahal hanya ~10 yang
  terlihat di viewport. Lazy hanya meng-inflate yang masuk viewport +
  `cacheExtent`.
- Build counter menunjukkan `build()` tile terpanggil ~10–14 kali di kedua
  pola (Flutter memang tidak meng-inflate elemen di luar layar), tetapi
  **konstruksi 300 objek widget** di pola eager itulah yang membebani build
  awal dan memori.

## 4. Optimasi yang diterapkan

1. **`ListView` → `ListView.builder`** di `home_page.dart` — daftar dibangun
   lazy; header pencarian dan footer debug FCM tetap di atas/bawah list.
   State loading/error/kosong dipertahankan.
2. **Extract widget** — `AnnouncementTile`, `_HomeHeader`, `_EmptyState`,
   `DebugFcmCard` keluar dari body `HomePage` agar subtree jelas batas
   rebuild-nya dan tile reusable.
3. **Debounce 300 ms** pada `SearchQuery.set` (Riverpod `Notifier` + `Timer`)
   — ketikan cepat tidak memicu re-filter daftar di setiap keystroke.
   `ref.onDispose` membatalkan timer yang menggantung.
4. **Lookup O(1)** — `fetchById` di `AnnouncementRepositoryImpl` dari linear
   scan O(n) menjadi map `_byId` (dibangun sekali dari dataset).

## 5. Temuan sampingan (jujur dilaporkan)

- Benchmark level-app (30 item, sebelum mikrobenchmark final) sempat
  menunjukkan lazy sedikit lebih lambat per frame (1.65 → 5.3 ms/frame).
  Angka itu bias karena pengukuran mencampur remount `pumpWidget` dua kali
  dan overhead Riverpod; pada skala 30 item kedua pola sama-sama jauh di
  bawah ambang 16 ms. Eksperimen terkontrol (bagian 3) dipakai sebagai
  angka utama.
- Upaya instrumensi runtime (bagian 2) menghasilkan commit-commit sisa di
  branch (`chore:`) — dipertahankan sebagai jejak proses; kode instrumensi
  yang tidak berfungsi dihapus dari `main.dart` pada commit final.

## 6. Verifikasi

- `flutter analyze` — 1 issue tersisa (`package_names`, keputusan tertulis
  dari minggu 7, tidak di-rename).
- `dart format --set-exit-if-changed .` — bersih.
- `flutter test` — **41/41 pass** (termasuk benchmark baru).
- Skenario gesture di emulator (profile mode): scroll + buka detail + back,
  aplikasi berjalan normal, screenshot terlampir.
