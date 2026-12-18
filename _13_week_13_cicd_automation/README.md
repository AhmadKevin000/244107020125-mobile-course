# Week 13 — CI/CD & Automation

**Nama:** Ahmad Kevin Malik Zakaria
**NIM:** 244107020125
**Kelas:** TI-3E
**Codelab:** Modul 13 — CI/CD dan Otomatisasi
**Project:** `_07_week_7_clean_architecture` (Campus Notify, subfolder repo)
**Branch:** `feat/cicd-week13` → `develop` → `main`

---

## 1. Workflow yang dibuat

`.github/workflows/flutter-ci.yml` — sesuai codelab, disesuaikan dengan
struktur repo (project Flutter di subfolder):

```yaml
name: Flutter CI
on:
  push:
    branches: [main]
  pull_request:
    branches: [main]
  workflow_dispatch:
permissions:
  contents: read
concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true
```

Job `test-and-build` (ubuntu-latest, `working-directory:
_07_week_7_clean_architecture`):

1. checkout@v4 → subosito/flutter-action@v2 (stable) → `flutter pub get`
2. `dart format --output=none --set-exit-if-changed .`
3. `flutter analyze`
4. `flutter test --coverage` (47/47)
5. `flutter build apk --release` → `flutter build appbundle --release`
6. `actions/upload-artifact@v4` — artefak `android-builds` berisi APK + AAB,
   retention 7 hari, `if-no-files-found: error`

Catatan desain:

- **`--fatal-infos` sengaja tidak dipakai** (codelab memakainya) — terbukti
  bikin run gagal; lihat bagian 3.
- **Path artifact** ditulis relatif terhadap root workspace
  (`_07_week_7_clean_architecture/build/...`), karena `upload-artifact`
  tidak ikut `working-directory` defaults — detail yang mudah salah.
- **Permission minimum** `contents: read`; `concurrency` membatalkan run
  lama pada push beruntun.

## 2. Versioning

- `pubspec.yaml`: `1.0.0+1` → **`1.0.1+2`** (patch: penyesuaian build
  konfigurasi; build number naik per artefak baru, mengikuti semver).
- Keputusan lebih lanjut: tag `v1.0.1` menunjuk commit yang sudah lolos CI.

## 3. Proses debug pipeline (3 run gagal → hijau)

Ini bagian paling bernilai dari week 13 — pipeline yang gagal di CLI lokal
yang hijau, dan cara menyelidikinya:

| Run | Commit | Kegagalan | Penyebab & perbaikan |
|---|---|---|---|
| #1 | `cd57c9a` | Static analysis | `package_names` (info) dianggap gagal oleh `flutter analyze` (exit code tersembunyi di lokal karena pipe). Supresi eksplisit di `analysis_options.yaml` dengan komentar keputusan. |
| #2 | `6d67741` | Static analysis (lagi) | Log run terkunci di balik login + API rate-limited → **direproduksi lokal dengan Flutter stable 3.50.3** (clone resmi). Ketemu: stable 3.50 mendeprecated `package:flutter/material.dart` (muncul 12 info `deprecated_member_use` yang tidak ada di master 3.52 lokal). Supresi eksplisit; migrasi ke `material_ui` dicatat sebagai tindak lanjut. |
| #3 | `ecafb10` | Build APK | Stable 3.50 menuntut **AGP ≥ 9.1.1**, project memakai 9.1.0 → upgrade `settings.gradle.kts`, diverifikasi dengan build release lokal (APK 52.2 MB + AAB 52.1 MB). |
| #4 | `76f5c03` | — | **SUCCESS**: 10/10 step hijau, artefak `android-builds` 76.6 MB tersimpan. |

Bukti: `screenshots/31-ci-run-week13.png`, `32-git-week13.png`,
`docs/run-summary.txt`.

Run final:
https://github.com/AhmadKevin000/244107020125-mobile-course/actions/runs/50230890662

## 4. Keamanan: status & risiko yang masih terbuka

**Sudah diterapkan:**

- Tidak ada secret di source: password/kredensial tidak ada di workflow
  (repo public, semua config non-kredensial).
- `permissions: contents: read` — job CI hanya membaca.
- `--dart-define` tidak dipakai untuk material sensitif.

**Risiko yang masih perlu ditangani (jujur didokumentasikan):**

- APK/AAB **belum signed dengan keystore release** — CI memakai debug
  signing; untuk publikasi Play perlu keystore via Actions Secrets + langkah
  signing pada workflow rilis terpisah (bukan pada workflow pull request).
- Artefak CI diunduh lewat halaman Actions (undangan kolaborator); belum
  ada mekanisme distribusi internal testing (Play Console).
- Belum ada secret yang memang dibutuhkan oleh pipeline (mis. API key
  Gemini untuk fitur asisten) — jika kelak dibutuhkan, wajib masuk
  Actions Secrets, bukan repo.

## 5. Isi folder

- `code/flutter-ci.yml` — file workflow.
- `code/analysis_options-supresi-package_names.yaml` — supresi lint dengan
  keputusan tertulis (dua lint, dengan komentar alasannya).
- `docs/run-summary.txt` — ringkasan run final + riwayat 4 run.
- `screenshots/` — bukti CI hijau dan git log.

## 6. Refleksi

**Masalah apa yang ditemukan otomatis sebelum perubahan di-merge?**
Dua masalah yang lolos di mesin lokal: (1) `flutter analyze` memang
mengembalikan exit code 1 untuk issue level info — di lokal tersembunyi
karena keluarannya di-pipe ke `tail`, tapi CI menelaninya apa adanya;
(2) inkompatibilitas SDK — Flutter stable 3.50 mendeprecated
`material.dart` dan menuntut AGP 9.1.1, dua-duanya tidak muncul di master
3.52 yang kupakai. CI efektif menjadi "pemeriksa environment kedua".

**Informasi apa yang Anda butuhkan untuk menyelidiki build yang gagal?**
Nama step yang gagal (dari job summary), exit code, dan isi log step.
Kendala nyata di sini: log run tidak bisa dibuka tanpa login dan API
kena rate limit — jadi dipakai jalur alternatif: reproduksi persis
environment CI di lokal (Flutter stable), yang malah memberi output
lengkap. Pelajaran: versi SDK runner dan lokal harus diketahui
(`flutter --version`) sebelum menyimpulkan "di lokal jalan".

**Bagian mana yang masih perlu persetujuan atau pemeriksaan manual sebelum
rilis?**
Signing release (keystore), konfigurasi `applicationId`/nama versi untuk
Play, pengujian manual di perangkat (build sukses ≠ siap pasang), dan
keputusan distribusi (Play Console / internal testing). Pipeline ini
sengaja berhenti di artefak yang dapat ditinjau, bukan mengunggah ke
store.

---

*Referensi codelab: https://jti-polinema.github.io/flutter-codelab/*
