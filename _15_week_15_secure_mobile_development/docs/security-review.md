# Security Review — Campus Notify (Week 15)

Metode: inventaris → review statis (grep + baca konteks) → uji dinamis
(`run-as` pada build debug sendiri di emulator) → hardening → uji ulang.
Temuan grep tidak dipercaya mentah-mentah; setiap baris dibaca konteksnya
(false positive contoh: parameter `password` di usecase, bukan nilai).

## Temuan & status

### SEC-001 — Backup OS & konfigurasi jaringan longgar (M8/M9)
- **Bukti sebelum:** `AndroidManifest.xml` tanpa `allowBackup`,
  `usesCleartextTraffic`, `networkSecurityConfig`.
- **Dampak:** data app bisa ikut backup perangkat; CA user (proxy MITM)
  dipercaya pada API call.
- **Mitigasi:** `allowBackup="false"`, `usesCleartextTraffic="false"`,
  `networkSecurityConfig` (CA system saja, cleartext dilarang).
- **Verifikasi:** build sukses + aplikasi jalan di emulator; config
  terpasang di `res/xml/network_security_config.xml`.
- **Status:** diperbaiki.

### SEC-002 — Binary release tanpa obfuscation (M7)
- **Bukti sebelum:** workflow CI dan build lokal `flutter build apk
  --release` tanpa `--obfuscate`.
- **Dampak:** simbol Dart mudah dibaca saat APK dibongkar.
- **Mitigasi:** `--obfuscate --split-debug-info=build/symbols` di build
  lokal dan di workflow CI (minggu 13). Folder symbols disimpan untuk
  membaca stack trace produksi (docs pemindaian-statis).
- **Status:** diperbaiki.

### SEC-003 — `SessionRepositoryImpl.clear()` memakai `deleteAll()` (M9)
- **Bukti:** `lib/features/auth/data/repositories/session_repository_impl.dart`
  sebelumnya `clear() => _storage.deleteAll()` — logout ikut menghapus
  `ai_api_key` milik fitur asisten yang berbagi secure storage.
- **Dampak:** kehilangan data fitur lain saat logout (bug perilaku, bukan
  kebocoran — tapi melanggar least-privilege atas key yang dikelola).
- **Mitigasi:** hapus `access_token` & `refresh_token` saja.
- **Verifikasi:** `test/session_clear_test.dart` — logout menolak menghapus
  `ai_api_key` (uji negatif). 49/49 test lulus.
- **Status:** diperbaiki.

### SEC-004 — Password demo tertanam di klien (M1)
- **Bukti:** `auth_api.dart` `_validPassword = 'rahasia123'` dan
  `login_page.dart` pre-fill password di TextEditingController.
- **Dampak:** siapa pun yang membongkar binary tahu kredensial demo.
- **Penilaian:** backend-nya tiruan (praktikum); tidak ada data nyata di
  baliknya; otorisasi nyata memang akan ditempatkan di server saat backend
  tersedia (prinsip "jangan percayai klien").
- **Status:** diterima — alasan: scope mock; rotasi/migrasi ke backend
  nyata dicatat di risk register.

### SEC-005 — Token sesi tersimpan plaintext? (M9) — NEGATIF
- **Bukti dinamis (`run-as`, sesudah login di emulator):**
  - `shared_prefs/FlutterSharedPreferences.xml` tidak ada → token tidak
    di SharedPreferences.
  - `FlutterSecureStorage.xml` berisi ciphertext (EncryptedSharedPreferences,
    kunci di Keystore) — tangkapan di `docs/dinamis-runas-bukti.txt` dan
    `screenshots/35-*`.
- **Status:** tidak ditemukan masalah (kontrol week 6 terverifikasi ulang).

### SEC-006 — Certificate pinning (M5)
- **Penilaian:** tidak diterapkan. Endpoint nyata saat ini adalah Firebase
  (pihak ketiga) — codelab sendiri melarang mem-pin domain yang tidak
  dikendalikan, dan pinning tanpa rencana rotasi berisiko melock-out
  seluruh pengguna. Pinning akan masuk bersama backend milik sendiri,
  lengkap dengan CA backup + jadwal rotasi.
- **Status:** ditunda dengan alasan eksplisit.

### SEC-007 — Log & analytics (M6)
- **Bukti:** tidak ada `print/debugPrint/developer.log` di `lib/`; event
  Analytics hanya `screen_name` (week 14); log debug di-gate `kDebugMode`.
- **Status:** tidak ditemukan masalah.
