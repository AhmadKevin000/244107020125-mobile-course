# Mid Project Review Checklist — Week 8

Project yang direview: `_07_week_7_clean_architecture` (Campus Notify — lanjutan
Minggu 5–7: local storage, auth/FCM, clean architecture).

## 1. Audit riwayat git (sebelum perbaikan)

Perintah: `git log --oneline -15`, `git branch -a`, `git status`.

Masalah yang ditemukan:

| Masalah | Status awal |
| --- | --- |
| Semua commit langsung ke `main` (tidak ada `develop`) | ✔ terdeteksi |
| Branch lain: tidak ada (hanya `main`) | ✔ terdeteksi |
| `dart format` belum pernah dijalankan menyeluruh (17 file tidak rapi) | ✔ terdeteksi |
| `flutter analyze` tersisa info `curly_braces_in_flow_control_structures` | ✔ terdeteksi |
| File `.DS_Store` dan folder build ikut tidak terlacak rapi | ✔ terdeteksi (di-ignore) |

## 2. Tindak lanjut GitFlow (simulasi)

- [x] Branch `develop` dibuat dari `main` (commit `chore: dart format seluruh lib dan test agar konsisten`)
- [x] Branch `feature/auth-login-validation` dibuat dari `develop`
- [x] Commit konvensional, satu perubahan logis per commit:
  1. `refactor(auth): bungkus if satu baris dengan curly braces`
  2. `feat(auth): validasi email & sandi kosong di LoginPage + test`
  3. `fix(auth): sandi berisi spasi saja dianggap kosong + test`
- [x] `main` tidak disentuh lagi setelah `develop` dibuat

## 3. Template PR

```text
Judul: feat(auth): validasi email & sandi kosong di LoginPage + test
Masalah: pengguna bisa submit login dengan email kosong/format salah
         atau sandi kosong/spasi saja — langsung dikirim ke API.
Solusi: validasi klien di LoginPage (errorText per field) + test widget.
Cara uji: 1) submit kosong -> error muncul tanpa panggil API.
          2) flutter test test/login_validation_test.dart
Review: lihat docs/ai-review-vs-keputusan.md
```

## 4. Mesin hijau (hasil akhir)

| Pemeriksaan | Hasil |
| --- | --- |
| `flutter analyze` | 1 info (nama package `_07_week_7...` — ditolak untuk di-rename, lihat docs AI) |
| `dart format --set-exit-if-changed .` | Bersih, 0 file berubah |
| `flutter test` | 28 test passed (4 test baru) |

## 5. CI otomatis

- [x] `.github/workflows/ci.yml` dibuat: jalankan `pub get`, `analyze`,
      `dart format --set-exit-if-changed`, `flutter test` pada setiap PR,
      dengan `working-directory` ke folder project.

## 6. Kesiapan paruh semester

| Kriteria | Status |
| --- | --- |
| Struktur feature-first (auth & announcements, core, infrastructure) | ✔ |
| Dependency rule: domain tidak mengimpor Flutter/Dio/secure storage | ✔ (grep bersih) |
| `flutter analyze` bersih* | ✔ (*1 info package name dengan keputusan tertulis) |
| `flutter test` hijau | ✔ 28/28 |
| PR kecil + commit konvensional | ✔ 3 commit di branch feature |
| README + screenshot + cara menjalankan | ✔ (README project week 7 + folder laporan week 8) |
| Komentar review ditindaklanjuti | ✔ temuan #1 diterapkan, #3–#5 ditolak dengan alasan |
| App berjalan identik dengan akhir Minggu 7 + fitur validasi | ✔ (bukti screenshot) |

## Definisi selesai (mid review lolos)

- [x] Aplikasi berjalan dengan tambahan validasi login (bukti screenshot)
- [x] Tiga pemeriksaan mesin hijau
- [x] PR kecil via review (simulasi review AI + verifikasi manual terdokumentasi)
- [x] README memuat status paruh semester + peta issue/PR

## Peta issue/PR paruh kedua (backlog)

| Kode | Judul | Prioritas |
| --- | --- | --- |
| issue #1 | `feat(auth): guard input di use case Login` (temuan #2) | Sedang |
| issue #2 | `chore: rename package ke lower_case_with_underscores` | Rendah (risiko > manfaat saat ini) |
| issue #3 | `feat(announcements): pagination + cache offline konsisten week 5` | Sedang |
