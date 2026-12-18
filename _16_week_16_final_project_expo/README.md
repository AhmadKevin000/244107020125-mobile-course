# Week 16 — Final Project Expo

**Nama:** Ahmad Kevin Malik Zakaria
**NIM:** 244107020125
**Kelas:** TI-3E
**Codelab:** Modul 16 — Final Project Expo
**Produk:** Campus Notify (`_07_week_7_clean_architecture`)
**Versi demo:** `1.0.3+4`, branch `main`, CI hijau

---

## 1. Masalah & pengguna

Mahasiswa kampus sering terlambat tahu pengumuman penting (UKT, wisuda,
jadwal) karena menyebar di banyak kanal. Campus Notify memusatkan
pengumuman dengan tiga kebutuhan prioritas:

1. **Dapat diandalkan saat offline** — feed ter-cache, bisa dibaca tanpa internet.
2. **Tahu lebih dulu lewat push** — notifikasi FCM membuka langsung detail.
3. **Bisa bertanya** — asisten AI menjawab soal kampus (fallback lokal bila
   layanan AI tidak tersedia — perilaku error yang disengaja dan jujur).

## 2. Demo (bukti live, emulator `Pixel_7`)

| Bukti | Screen | Keterangan |
|---|---|---|
| `screenshots/37-demo-home-week16.png` | Feed beranda | daftar pengumuman, akses Asisten AI & Keluar |
| `screenshots/38-demo-detail-week16.png` | Detail | "Pembayaran UKT dibuka" terbuka penuh |
| `screenshots/39-demo-assistant-week16.png` | Asisten | halaman "Asisten Kampus" terbuka dari beranda |
| `screenshots/40-demo-assistant-errorstate-week16.png` | **Error state** | dialog "Layanan AI Bermasalah" — tanpa API key, aplikasi tetap informatif, tidak crash (kondisi gagal yang relevan, sesuai codelab) |

Alur demo: login (kredensial demo) → feed → detail → asisten → kondisi
gagal. Semua dijalankan live, bukan mockup.

## 3. Bukti engineering

- **Arsitektur:** `docs/architecture.md` — feature-first, 3 layer, tabel
  keputusan + alternatif yang tidak dipilih.
- **Testing:** `docs/testing.md` — 49/49 test, 2 integration test,
  struktur cakupan per lapisan + yang belum diuji.
- **CI/CD:** workflow [flutter-ci.yml](https://github.com/AhmadKevin000/244107020125-mobile-course/blob/main/.github/workflows/flutter-ci.yml),
  riwayat 4 run week 13 (3 gagal → root cause dijelaskan), build APK+AAB
  obfuscated, artifact `android-builds`.
- **Deployment/monitoring:** kandidat AAB `1.0.2+3` (checksum tercatat,
  week 14), Crashlytics + Analytics terverifikasi lewat logcat.
- **Keamanan:** review OWASP week 15 — 3 hardening nyata + risk register
  dengan risiko yang diterima secara sadar.
- **GitFlow:** setiap minggu via branch feature → `develop` → `main`
  (riwayat commit rapi per minggu, lihat `screenshots/41-git-week16.png`).

## 4. Penggunaan AI

`docs/ai-usage.md` — OpenCode dipakai week 8–16; setiap saran diverifikasi
(test/build/uji dinamis) sebelum masuk repo; contoh yang dipakai,
yang ditolak (`--fatal-infos`, pinning Firebase), dan koreksi AI
(typo → tertangkap analyzer) semuanya terdokumentasi.

## 5. Kontribusi pribadi

Project ini individual; kontribusi terverifikasi lewat riwayat commit
per minggu di repo, termasuk: refactor clean architecture (week 7-8),
optimasi performa dengan benchmark sebelum/sesudah (week 11), suite test
49/49 (week 12), debug 3 run CI gagal → hijau (week 13), integrasi
Crashlytics/Analytics (week 14), security review + hardening (week 15).

## 6. Keterbatasan & langkah lanjutan

1. Backend auth masih mock — autentikasi harus pindah ke server.
2. Certificate pinning menunggu backend milik sendiri + rencana rotasi.
3. Signing release & distribusi Play/App Distribution belum tersedia
   (tidak ada akses akun).
4. Asisten AI tanpa API key — fallback lokal sudah berjalan; integrasi
   Gemini menyusul bila kunci tersedia.

## 7. Refleksi

**Bukti paling meyakinkan:** kombinasi demo live (termasuk error state
yang jujur) + riwayat CI yang memperlihatkan 3 kegagalan dan root cause
masing-masing — lebih berharga dari demo "sempurna".

**Keputusan yang dipertahankan:** offline-first, token di secure storage,
test negatif (logout tidak menghapus data fitur lain).

**Yang akan diubah:** autentikasi mock harus jadi backend nyata sebelum
rilis apa pun — itu satu-satunya penghalang nyata menuju distribusi.

---

*Referensi codelab: https://jti-polinema.github.io/flutter-codelab/*
