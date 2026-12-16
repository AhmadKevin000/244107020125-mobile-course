# Laporan Praktikum Pemrograman Mobile - Week 8

## Mid Project Review & Code Review

---

## Identitas Mahasiswa

* **Nama:** Ahmad Kevin Malik Zakaria
* **NIM:** 244107020125
* **Kelas:** TI-3E
* **Mata Kuliah:** Pemrograman Mobile
* **Topik:** Mid Project Review & Code Review (GitFlow, Pull Request, Static Analysis, CI)

---

## Project yang Direview

Sesuai ketentuan codelab, review dilakukan **pada project Minggu 5–7 yang sudah ada**
(bukan project baru), yaitu `_07_week_7_clean_architecture/` — aplikasi **Campus Notify**:
autentikasi + pengumuman kampus dengan feature-first Clean Architecture, Riverpod,
GoRouter, Dio, dan secure storage.

### Status Paruh Semester

| Aspek | Status |
| --- | --- |
| Struktur feature-first (`features/auth`, `features/announcements`, `core`, `infrastructure`) | ✔ |
| Dependency rule: domain tidak mengimpor Flutter/Dio/secure storage | ✔ |
| Fitur: login, refresh token, GoRouter guard, push notification, offline storage | ✔ |
| Test: 24 test (akhir minggu 7) → **28 test** (setelah week 8) | ✔ |
| `flutter analyze` | ✔ bersih* |
| `dart format` | ✔ rapi |

*\*tersisa 1 info `package_names` dengan keputusan tertulis (lihat `docs/review-checklist.md`).*

---

## 1. Audit Riwayat Repository

Perintah: `git log --oneline -15`, `git branch -a`, `git status`.

Temuan audit sebelum perbaikan:

| Masalah | Bukti |
| --- | --- |
| Semua commit langsung ke `main`; tidak ada branch `develop` | `git branch -a` hanya menampilkan `main` |
| `dart format` belum pernah dijalankan menyeluruh | 17 file tidak rapi saat formatter pertama dijalankan |
| Sisa info linter `curly_braces_in_flow_control_structures` | `flutter analyze` |
| File tidak terlacak (`.DS_Store`, folder build) | `git status` |

---

## 2. Simulasi GitFlow (Branching & Commit Konvensional)

Alur yang dijalankan:

```text
main  (tidak disentuh lagi)
  └─ develop        <- dibuat sekali dari main
       └─ feat/auth-login-validation   <- kerja harian
            ├─ chore: dart format seluruh lib dan test agar konsisten (di develop)
            ├─ refactor(auth): bungkus if satu baris dengan curly braces
            ├─ feat(auth): validasi email & sandi kosong di LoginPage + test
            ├─ fix(auth): sandi berisi spasi saja dianggap kosong + test
            ├─ docs: tabel ai-review-vs-keputusan dan review-checklist week 8
            └─ docs: bukti terminal analyze, format, test, dan gitflow week 8
```

Setiap commit memuat **satu perubahan logis** (`feat`/`fix`/`refactor`/`docs`/`chore`),
dan `main` tidak lagi menerima commit langsung.

#### Bukti Eksekusi:

![GitFlow](screenshots/14-gitflow-week8.png)

---

## 3. Pull Request Kecil (Simulasi Review)

Template PR yang digunakan:

```text
Judul: feat(auth): validasi email & sandi kosong di LoginPage + test
Masalah: pengguna bisa submit login dengan email kosong/format salah
         atau sandi kosong/spasi saja — langsung dikirim ke API.
Solusi: validasi klien di LoginPage (errorText per field) + test widget.
Cara uji: 1) submit kosong -> error muncul tanpa panggil API.
          2) flutter test test/login_validation_test.dart
Review: docs/ai-review-vs-keputusan.md
```

Perubahan inti PR (LoginPage):

```dart
final email = _email.text.trim();
final password = _password.text.trim();
_emailError = email.isEmpty
    ? 'Email tidak boleh kosong'
    : (!_emailPattern.hasMatch(email) ? 'Format email tidak valid' : null);
_passwordError = password.isEmpty ? 'Kata sandi tidak boleh kosong' : null;
```

Kode lengkap di folder [`code/`](code/):

| File | Isi |
| --- | --- |
| [`code/login_page.dart`](code/login_page.dart) | LoginPage hasil perbaikan (validasi email & sandi) |
| [`code/login_validation_test.dart`](code/login_validation_test.dart) | 4 widget test validasi login |
| [`code/pr-diff.patch`](code/pr-diff.patch) | Diff lengkap PR (222 baris, < 300 sesuai aturan PR kecil) |

---

## 4. AI Prompt Challenge & Verifikasi

Prompt review (peran senior Flutter dev) dijalankan terhadap diff PR, lalu **setiap
temuan diverifikasi manual** sebelum diterima/ditolak.

Ringkasan hasil verifikasi:

| # | Temuan AI | Level | Keputusan | Alasan |
| --- | --- | --- | --- | --- |
| 1 | Sandi berisi spasi saja lolos validasi | Blocker | **Diterima** | Direproduksi manual; diperbaiki dengan `password.trim()` + test |
| 2 | Validasi hanya di UI, use case belum guard input | Blocker | Diterima sebagian | Benar (grep), tapi dijadikan issue terpisah agar PR tetap kecil |
| 3 | `ref.watch` repository di `build()` notifier menyebabkan rebuild loop | Blocker | **Ditolak** | Tidak terbukti: provider repository stabil; 28 test hijau tanpa loop |
| 4 | `static final RegExp` menyebabkan memory leak | Saran | **Ditolak** | Bertentangan dengan semantik `static` di Dart |
| 5 | Pesan error hardcoded, harusnya l10n | Saran | **Ditolak** | Aplikasi satu bahasa; kompleksitas `.arb` tidak sebanding |

Dokumentasi lengkap (prompt, verifikasi per temuan, tabel usulan-vs-keputusan):
[`docs/ai-review-vs-keputusan.md`](docs/ai-review-vs-keputusan.md)

---

## 5. Static Analysis & Mesin Hijau

```bash
flutter analyze
dart format --set-exit-if-changed .
flutter test
```

Hasil akhir:

| Pemeriksaan | Hasil |
| --- | --- |
| `flutter analyze` | 1 info (nama package) — keputusan tertulis di [checklist](docs/review-checklist.md) |
| `dart format --set-exit-if-changed .` | Bersih (0 changed) |
| `flutter test` | **28/28 passed** (4 test baru: validasi login) |

#### Bukti Eksekusi:

| `flutter analyze` | `dart format` |
| :---: | :---: |
| ![Analyze](screenshots/11-analyze-week8.png) | ![Format](screenshots/12-format-week8.png) |

| `flutter test` |
| :---: |
| ![Test](screenshots/13-test-week8.png) |

---

## 6. CI Otomatis (Penolakan PR Kotor)

`.github/workflows/ci.yml` dibuat di root portfolio: setiap PR menjalankan
`flutter pub get`, `flutter analyze`, `dart format --set-exit-if-changed .`, dan
`flutter test` pada folder project (`working-directory: _07_week_7_clean_architecture`).

```yaml
name: ci
on: [pull_request]
jobs:
  verify:
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: _07_week_7_clean_architecture
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          channel: stable
      - run: flutter pub get
      - run: flutter analyze
      - run: dart format --set-exit-if-changed .
      - run: flutter test
```

---

## 7. Bukti Aplikasi Berjalan (Manual Test 5 Menit)

App dijalankan pada Android emulator (`emulator-5554`), memastikan aplikasi tetap
berjalan identik dengan akhir Minggu 7 + fitur validasi baru.

| Login Page (awal) | Validasi: email kosong |
| :---: | :---: |
| ![Login](screenshots/15-login-week8.png) | ![Validasi](screenshots/16-login-validasi-week8.png) |

| Validasi: format email salah | Login berhasil → Home |
| :---: | :---: |
| ![Format](screenshots/17-format-salah-week8.png) | ![Home](screenshots/18-home-week8.png) |

---

## 8. Peta Issue/PR Paruh Kedua (Backlog)

| Kode | Judul | Prioritas |
| --- | --- | --- |
| issue #1 | `feat(auth): guard input di use case Login` (temuan AI #2) | Sedang |
| issue #2 | `chore: rename package ke lower_case_with_underscores` | Rendah |
| issue #3 | `feat(announcements): pagination + cache offline konsisten` | Sedang |

---

## Refleksi

**Q1: Apa beda LGTM buta dengan approve yang bertanggung jawab? Apa risikonya?**
LGTM buta berarti menyetujui PR tanpa membaca kode, menjalankan test, atau memahami
dampaknya. Risikonya: bug lolos ke `develop`/`main`, arsitektur perlahan rusak karena
tidak ada penjaga, dan tim kehilangan pengetahuan tentang kode yang masuk. Approve
bertanggung jawab artinya reviewer sudah menjalankan dan memahami perubahannya.

**Q2: Kapan komentar wajib berstatus *request changes*?**
Bila temuannya menyangkut kebenaran (bug, kebocoran resource, error path) atau
melanggar kontrak arsitektur (dependency rule). Komentar bersifat saran keterbacaan
atau preferensi style cukup jadi catatan, terutama bila style sudah ditangani formatter.

**Q3: Bagian mana dari review AI yang kamu tolak atau sederhanakan, dan mengapa?**
Tiga temuan AI kutolak (lihat tabel di atas): klaim rebuild loop tidak terbukti lewat
reproduksi, klaim memory leak `static final` salah secara semantik Dart, dan saran
l10n belum relevan untuk aplikasi satu bahasa. Keputusan dibuat berdasarkan bukti
(grep, test, semantik bahasa), bukan karena sumbernya AI.

**Q4: Satu hal konkret yang diperbaiki setelah review — apa dampaknya?**
Temuan "sandi spasi-saja lolos validasi" kuterima dan kuperbaiki dengan `password.trim()`
plus test baru. Dampaknya: request login tidak pernah terkirim ke API untuk input
tidak sah, dan regresi validasi kini tertangkap otomatis oleh `flutter test`.
