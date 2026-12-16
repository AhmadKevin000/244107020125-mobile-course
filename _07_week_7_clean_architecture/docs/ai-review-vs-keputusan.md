# AI Review vs Keputusan Final — Week 8

## Konteks PR yang direview

- **Judul:** `feat(auth): validasi email & sandi kosong di LoginPage + test`
- **Target:** `feature/auth-login-validation` → `develop`
- **Cara review:** Prompt AI (peran senior Flutter dev) dijalankan terhadap diff PR,
  lalu **setiap temuan diverifikasi manual** (grep, reproduksi, atau test) sebelum
  diterima/ditolak.

## Prompt yang digunakan

```text
Review PR Flutter ini sebagai senior Flutter dev.
Konteks: feature-first Clean Architecture (presentation -> domain <- data),
Riverpod, GoRouter, SQLite + Dio.
Fokus: kebenaran, arsitektur, dan test. Abaikan style.
Berikan 5 temuan teratas + level (blocker/saran)
+ alasan + usulan potongan kode perbaikan.
```

## Ringkasan diff yang direview

| File | Perubahan |
| --- | --- |
| `lib/features/auth/presentation/pages/login_page.dart` | Validasi email (kosong/format regex) & sandi (kosong, spasi saja) sebelum submit; `errorText` per field |
| `test/login_validation_test.dart` | 4 widget test: email+sandi kosong, sandi spasi saja, format email salah, input valid |
| `lib/features/auth/data/datasources/auth_api.dart` | (commit terpisah) curly braces untuk if satu baris |

## Tabel usulan AI vs keputusan final

| # | Temuan AI | Level | Verifikasi manual | Keputusan final | Alasan teknis |
| --- | --- | --- | --- | --- | --- |
| 1 | Sandi berisi hanya spasi lolos validasi (karena hanya `isEmpty` yang dicek) dan tetap dikirim ke API | Blocker | **Benar.** Direproduksi: `enterText(password: '   ')` lalu submit → request terkirim | **Diterima** — commit `fix(auth): sandi berisi spasi saja dianggap kosong + test` | `password.trim()` dipakai untuk validasi; test spasi-saja ditambahkan (`test/login_validation_test.dart`) |
| 2 | Validasi hanya ada di UI; use case `Login` dan `AuthApi` tetap menerima email/sandi kosong dari pemanggil lain | Blocker | **Benar.** `grep` `lib/features/auth/domain/usecases/login.dart` → tidak ada guard input | **Diterima sebagian** — dicatat sebagai issue lanjutan, tidak dimasukkan ke PR ini | PR kecil (<300 baris) harus satu tujuan; validasi level domain layak jadi issue terpisah (`feat(auth): guard input di use case Login`) |
| 3 | `ref.watch(sessionRepositoryProvider)` di dalam `build()` `AuthNotifier` menyebabkan rebuild loop / leak | Blocker | **Salah.** Provider repository adalah `Provider` yang stabil (tidak pernah berubah identitas), `watch` di build hanya bereaksi bila provider di-override/replace. Tidak ada loop; 28 test + app berjalan normal | **Ditolak** | Temuan AI tidak terbukti; tidak ada reproduksi (bukti: semua test hijau, tidak ada invalidasi berulang) |
| 4 | `RegExp` sebagai `static final` di `State` menyebabkan memory leak | Saran | **Salah.** Static final = satu instance per tipe, bukan per state; tidak ada alokasi berulang | **Ditolak** | Klaim bertentangan dengan semantik `static` di Dart; tidak ada dampak terukur |
| 5 | String pesan error hardcoded; sebaiknya pakai l10n/i18n | Saran | Benar secara arsitektur, tetapi aplikasi ini **satu bahasa** (Bahasa Indonesia) dan tidak ada rencana multi-lokale | **Ditolak untuk sekarang** | Nitpick l10n tanpa kebutuhan riil; menambah kompleksitas (`.arb`, delegate) lebih besar daripada manfaatnya di tahap ini |
| 6 | Tidak ada test untuk kasus email dengan spasi di awal/akhir (trim dulu baru cek format) | Saran | Benar — sudah tercakup: test `email: '  '` → error kosong, dan email valid dipakai apa adanya; trim berjalan karena `text.trim()` | **Diterima sebagai catatan test** | Sudah terpenuhi oleh test kasus 1; tidak perlu test tambahan |

## Rekap kepatuhan AI Verification Checklist

- [x] Temuan yang terbukti benar dengan bukti: **2** (#1 direproduksi manual, #2 via grep)
- [x] Temuan yang ditolak dengan alasan tertulis: **3** (#3, #4, #5)
- [x] Tidak ada usulan yang melanggar dependency rule (validasi UI tidak mengimpor data layer; `login_page.dart` hanya mengimpor presentation/domain)
- [x] Prompt AI + tabel usulan-vs-keputusan tersimpan di folder `docs/`

## Keputusan final

Semua keputusan di atas dibuat berdasarkan bukti (reproduksi test, grep, dan
semantik Dart), bukan sekadar mengikuti saran AI. Temuan #1 diterapkan langsung
pada PR; temuan #2 dijadwalkan sebagai issue terpisah agar PR tetap kecil.
