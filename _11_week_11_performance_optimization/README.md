# Week 11 — Optimasi Performa (Performance Optimization)

**Nama:** Ahmad Kevin Malik Zakaria
**NIM:** 244107020125
**Kelas:** TI-3E
**Codelab:** Modul 11 — Optimasi Performa Flutter
**Project yang dioptimasi:** `_07_week_7_clean_architecture` (Campus Notify)
**Branch:** `feat/performance-week11` → `develop` → `main`

---

## 1. Ringkasan

Optimasi performa pada aplikasi Campus Notify (project week 5–10) dengan
dataset pengumuman yang diperbesar 3 → 30 item agar skenario scroll
representatif. Empat optimasi diterapkan:

1. **`ListView` → `ListView.builder`** (lazy list) pada `home_page.dart`
   — hanya item yang masuk viewport yang di-build.
2. **Extract widget** — `AnnouncementTile`, `_HomeHeader`, `_EmptyState`,
   `DebugFcmCard` dipisah dari `HomePage` supaya batas rebuild subtree jelas.
3. **Debounce 300 ms** pada query pencarian (`SearchQuery` Notifier + `Timer`,
   `ref.onDispose` untuk cancel) — filter tidak jalan di setiap keystroke.
4. **Lookup O(1)** — `fetchById` dari linear scan O(n) menjadi map `_byId`.

## 2. Metodologi pengukuran

Metrik frame runtime (DevTools, VM Service timeline, `addTimingsCallback`,
`dumpsys gfxinfo`) semuanya gagal diam-diam di environment ini — rinciannya
didokumentasikan jujur di `docs/performance-findings.md` bagian 2.

Pengukuran akhir memakai **microbenchmark `flutter test`**
(`test/benchmark_list_test.dart`): dua pola daftar identik (tile sama, driver
scroll sama, dataset sintetis 300 item) dibandingkan dengan `Stopwatch`
wall-clock. Setiap angka dari 3 run berturut-turut.

## 3. Hasil

| Metrik | Eager (lama) | Lazy (baru) | Delta |
|---|---|---|---|
| Build awal | 191–201 ms | 19 ms | **~10× lebih cepat** |
| Scroll per frame (30 frame) | 4.18–4.32 ms | 2.84–2.90 ms | ~30% lebih murah |

Bukti terminal (3 run + gerbang kualitas): `screenshots/26-gates-week11.png`.

## 4. Tabel bukti eksekusi

| Bukti | Perintah | Hasil | File |
|---|---|---|---|
| Analisis statis | `flutter analyze` | 1 issue (`package_names`, keputusan tertulis week 7) | 26-gates |
| Format | `dart format --set-exit-if-changed .` | 0 changed, exit 0 | 26-gates |
| Test | `flutter test` | **41/41 pass** | 26-gates |
| Benchmark eager vs lazy | `flutter test test/benchmark_list_test.dart` ×3 | lazy lebih cepat konsisten | 26-gates |
| Riwayat commit | `git log --oneline` | commit konvensional per langkah | 27-git |
| Run emulator (profile) | skenario scroll + detail + back | aplikasi normal, tidak crash | 24, 25 |

Screenshot:

- `24-home-optimized-week11.png` — beranda dengan daftar lazy + dataset 30 item.
- `25-detail-optimized-week11.png` — halaman detail dibuka dari tile.
- `26-gates-week11.png` — output analyze/format/test + 3 run benchmark.
- `27-git-week11.png` — riwayat commit week 11.

## 5. Isi folder

- `docs/performance-findings.md` — temuan lengkap: metodologi, hasil,
  optimasi + alasan, trade-off, dan daftar upaya instrumensi yang gagal.
- `code/` — salinan file yang berubah (`home_page.dart`,
  `announcement_providers.dart`, `announcement_repository_impl.dart`),
  file benchmark `benchmark_list_test.dart`, dan `diff.patch` (diff commit
  optimasi).
- `screenshots/` — bukti run emulator dan terminal.

## 6. Refleksi

**Q1. Apa yang menjadi penyebab utama performa buruk pada aplikasi sebelum
optimasi?**
Konstruksi widget yang eager: `ListView` dengan `children` penuh membuat
seluruh objek widget tile dialokasikan di awal meskipun hanya sebagian
kecil yang terlihat di viewport; ditambah filter pencarian yang berjalan
pada setiap keystroke dan lookup detail O(n).

**Q2. Optimasi apa saja yang Anda lakukan, dan mengapa pendekatan itu
dipilih?**
Lazy builder list (menghilangkan alokasi awal O(n) dan memori), extract
widget (batas rebuild lebih kecil), debounce (memangkas frekuensi re-filter
dari per-keystroke menjadi per-300 ms), dan map lookup O(1) (perubahan
kompleksitas, bukan hanya konstanta). Keempatnya dipilih karena murah,
lokal, dan tidak mengubah perilaku fungsional — semua test lama tetap
hijau.

**Q3. Bagaimana Anda mengukur perbaikannya? Apa kendalanya?**
Dengan microbenchmark `flutter test` (wall-clock build awal + 30 frame
scroll, 3 run per varian). Kendala besarnya: semua jalur metrik runtime
(DevTools/VM Service/FrameTiming/gfxinfo) gagal diam-diam di environment
saya, sehingga angka before/after device-level tidak bisa diambil secara
andalan; ini didokumentasikan apa adanya dan diganti dengan benchmark
deterministik yang reproducible di CI sekalipun.

**Q4. Jika pengguna kini berinteraksi dengan list jauh lebih besar (mis. ribuan
item), perilaku apa yang berubah dibanding sebelum optimasi?**
Dengan pola eager lama, memori dan waktu build awal tumbuh linear dengan
jumlah item (dan akan terasa jelas saat start + saat orientasi berubah);
dengan `ListView.builder`, biaya awal konstan terhadap panjang daftar dan
hanya viewport + `cacheExtent` yang di-build. Pencarian juga tidak lagi
memicu re-filter per keystroke, dan buka detail tetap O(1). Skenario
benchmark 300 item menunjukkan gap ini sudah ~10× pada build awal; pada
ribuan item gap tumbuh makin besar.

---

*Referensi codelab: https://jti-polinema.github.io/flutter-codelab/*
