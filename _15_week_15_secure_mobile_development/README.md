# Week 15 — Secure Mobile Development

**Nama:** Ahmad Kevin Malik Zakaria
**NIM:** 244107020125
**Kelas:** TI-3E
**Codelab:** Modul 15 — Secure Mobile Development
**Project:** `_07_week_7_clean_architecture` (Campus Notify, subfolder repo)
**Branch:** `feat/security-week15` → `develop` → `main`
**Versi:** `1.0.3+4`

---

## 1. Ruang lingkup

Security review sistematis atas aplikasi Campus Notify mengikuti
OWASP Mobile Top 10 (2024): inventaris aset, review statis, uji dinamis
pada build debug sendiri, hardening, uji ulang, dan risk register.
Pengujian hanya pada aplikasi + emulator milik sendiri (batas etika
codelab dipatuhi); tidak ada kredensial/data pribadi nyata di dokumen ini.

## 2. Hasil: 3 perbaikan nyata + bukti

| ID | Perbaikan | Verifikasi |
|---|---|---|
| **SEC-001** | `AndroidManifest.xml`: `allowBackup="false"`, `usesCleartextTraffic="false"`, `networkSecurityConfig` (CA system saja, cleartext dilarang) | Build sukses, app jalan di emulator; config ada di `res/xml/` |
| **SEC-002** | Release build `--obfuscate --split-debug-info=build/symbols` (lokal + workflow CI week 13 diperbarui) | APK 51 MB terbangun; `build/symbols/` berisi 3 file symbols |
| **SEC-003** | `SessionRepositoryImpl.clear()` tidak lagi `deleteAll()` — logout hanya menghapus kunci sesi, API key asisten milik fitur lain selamat | `test/session_clear_test.dart` (uji negatif), 49/49 lulus |

**Bukti dinamis (SEC-005, uji negatif terpenting):** setelah login di
emulator, `run-as` pada build debug sendiri menunjukkan:

- `shared_prefs/FlutterSharedPreferences.xml` **tidak ada** → token tidak
  pernah di SharedPreferences.
- `FlutterSecureStorage.xml` berisi **ciphertext** (EncryptedSharedPreferences,
  kunci di Android Keystore) — lihat `screenshots/35-*`.

**Bukti statis:** pemindaian keyword sensitif di `lib/` (59 baris) dinilai
manual — false positive dibedakan dari temuan nyata; hasil di
`docs/pemindaian-statis.txt`, `screenshots/36-*`.

## 3. Temuan yang diterima / ditunda (jujur, dengan alasan)

- **SEC-004 password demo tertanam** (`rahasia123`) — *diterima*: backend
  tiruan tanpa data nyata; saat backend nyata, validasi wajib pindah ke
  server (prinsip "jangan percayai klien").
- **SEC-006 certificate pinning** — *ditunda*: endpoint saat ini Firebase
  (pihak ketiga); codelab melarang mem-pin domain yang tidak dikendalikan,
  dan pinning tanpa rencana rotasi bisa melock-out semua pengguna.
- **SEC-008 debug signing** — *diterima sementara*: tidak ada distribusi
  publik; tindak lanjut terdokumentasi di week 13/14.

Detail lengkap: `docs/threat-model.md`, `docs/security-review.md`,
`docs/risk-register.md`.

## 4. AI dalam review (dipakai dengan verifikasi)

AI dipakai untuk menyusun prompt review dan checklist verifikasi codelab.
Kunci penerapannya: potongan kode yang dibagikan ke AI **disamarkan** —
tanpa token, nama pengguna, atau URL privat; temuan AI (hipotesis)
diverifikasi manual ke kode + uji sebelum masuk laporan. Contoh koreksi:
AI menandai "token di shared_prefs" sebagai dugaan (M9) — uji `run-as`
membuktikan false negative tidak ada dan temuan itu tidak berlaku.

## 5. Refleksi

**Risiko paling berdampak:** SEC-004 — kalau backend nyata, password yang
divalidasi klien adalah jalur masuk langsung; karena itu ia dicatat sebagai
prasyarat rilis, bukan sekadar catatan.

**Kontrol yang belum ada & prioritas:** pinning dan signing release —
dua-duanya menunggu backend/keystore milik sendiri; menanganinya sekarang
justru menambah risiko (pin domain orang lain, keystore di repo).

**Risiko sisa yang diterima:** SEC-004/006/008 dengan justifikasi eksplisit
di risk register — semuanya terikat ke "backend & distribusi nyata belum
ada", dan semua punya tindak lanjut yang terdokumentasi.

## 6. Isi folder

- `docs/threat-model.md`, `docs/security-review.md`, `docs/risk-register.md`
- `docs/dinamis-runas-bukti.txt`, `docs/pemindaian-statis.txt`
- `code/` — network_security_config.xml, session_clear_test.dart
- `screenshots/` — bukti run-as (ciphertext) & bukti statis/obfuscation

---

*Referensi codelab: https://jti-polinema.github.io/flutter-codelab/*
