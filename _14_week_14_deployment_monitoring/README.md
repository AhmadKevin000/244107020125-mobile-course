# Week 14 — Deployment & Monitoring

**Nama:** Ahmad Kevin Malik Zakaria
**NIM:** 244107020125
**Kelas:** TI-3E
**Codelab:** Modul 14 — Deployment dan Monitoring
**Project:** `_07_week_7_clean_architecture` (Campus Notify, subfolder repo)
**Branch:** `feat/deployment-week14` → `develop` → `main`
**Versi rilis:** `1.0.2+3`

---

## 1. Kandidat rilis beta (AAB)

Build release lokal dengan Flutter stable 3.50.3:

```
flutter build appbundle --release
✓ Built build/app/outputs/bundle/release/app-release.aab (53.6 MB)
```

- Kandidat AAB: `_14_week_14_deployment_monitoring/app-release.aab`
- SHA-256: `be9c6ea9c1f935fa91cd0b83ea34c313ebb87a6ac1a8952e31d682ec3226cefd`
- Sengaja **tidak di-commit** (file 53 MB akan membengkakkan repo secara
  permanen); disimpan lokal dengan catatan versi `1.0.2+3`, commit CI, dan
  checksum di atas — prinsipnya sama dengan "simpan AAB dengan catatan commit".

## 2. Monitoring: Crashlytics + Analytics

**Ditambahkan:**

- Paket `firebase_crashlytics`, `firebase_analytics` + plugin Gradle
  `com.google.firebase.crashlytics` (3.0.6) di `settings.gradle.kts` dan
  `app/build.gradle.kts`.
- `main.dart`: `FlutterError.onError → recordFlutterFatalError` dan
  `PlatformDispatcher.instance.onError → recordError(fatal: true)`.
  Override tidak dipasang di bawah `FLUTTER_TEST` supaya integration test
  tetap bisa memakai error handler bawaan test binding.
- Event Analytics non-sensitif: `assistant_opened` (buka Asisten AI) dan
  `announcement_opened` (buka detail) — parameter hanya `screen_name`,
  **tanpa** isi chat, id pengumuman, atau identitas pengguna.
- Tombol uji non-fatal di kartu Debug FCM (`kDebugMode` saja — tidak pernah
  ada di build rilis) untuk memicu satu `recordError` buatan.

## 3. Verifikasi telemetry (emulator, build debug)

Integration test baru `integration_test/telemetry_test.dart`: login → scroll
ke tombol uji → kirim non-fatal → buka Asisten (event) — lulus.

Bukti dari logcat (`docs/telemetry-bukti.txt`, `screenshots/33-*.png`):

| Sinyal | Bukti |
|---|---|
| Analytics event terkirim | `FA-SVC: Logging event: origin=app,name=assistant_opened,params=Bundle[{screen_name=home,...}]` |
| Non-fatal tertangkap | `FIREBASE CRASHLYTICS ... Bad state: uji non-fatal telemetry week 14` |
| Konfigurasi aktif | settings `collect_logged_exceptions:true, collect_reports:true` |
| Transport upload | `TRuntime ... Status Code: 200` + JobService datatransport selesai |

## 4. Distribusi: apa yang bisa & yang tidak (jujur)

**Tidak dapat dikerjakan (dibatasi akses, bukan dikaburkan):**

- **Play Console internal testing tidak tersedia** — tidak ada akun Google
  Play developer di lingkungan praktikum, jadi AAB tidak bisa diunggah ke
  track internal dan tidak ada tester yang bisa diundang.
- **Firebase App Distribution tidak dipakai** — butuh `firebase` CLI login
  dan menghabiskan kuota tugas yang tersedia; kandidat AAB cukup
  didokumentasikan dengan checksum (bagian 1).
- **Dashboard Firebase Console tidak bisa dipotret** — akses konsol ada di
  akun pribadi; bukti monitoring mengambil jalur sinyal on-device/API
  (bagian 3) yang setara: event terkirim dan laporan non-fatal diunggah.

**Sudah dipenuhi dari ceklis rilis codelab:** tanpa data pribadi di log,
tanpa secret di source, tester-scope disiapkan via tombol debug (bukan data
produksi), versi naik `1.0.1+2` → `1.0.2+3`.

## 5. AI dalam analisis log (poin codelab)

Log yang panjang (logcat) dipilih polanya secara manual + dibantu pencarian
keyword (`Crashlytics`, `FA-SVC`, `TRuntime`) — tanpa API key Gemini (belum
tersedia). Prinsip yang dipakai: **JANGAN mengirim isi log mentah ke AI
eksternal** karena bisa berisi token/identitas; yang diberikan ke AI hanya
potongan yang sudah disaring. Fitur Asisten AI aplikasi tetap memakai
fallback lokal.

## 6. Isi folder

- `code/main-wiring.dart` — wiring Crashlytics di `main.dart`.
- `code/android-settings.gradle.kts.txt` — plugin Gradle crashlytics.
- `code/telemetry_test.dart` — integration test verifikasi telemetry.
- `app-release.aab` — kandidat beta (tidak di-commit; checksum di README).
- `docs/telemetry-bukti.txt` — bukti logcat mentah.
- `screenshots/33-*, 34-*` — bukti telemetry & git log.

## 7. Refleksi

**Alur kandidat rilis:** CI minggu lalu memakai Flutter stable yang sama
dengan build lokal; versi naik sekali per rilis; artifact disimpan dengan
checksum — jadi jelas build mana yang sedang "dirilis".

**Kendala verifikasi paling besar:** dashboard Firebase tidak bisa diakses
dari mesin praktikum, jadi kesuksesan diukur dari sinyal di perangkat
(event terkirim, non-fatal tertangkap, transport 200). Keterbatasan ini
didokumentasikan apa adanya, bukan dipura-pura lulus.

**Tindak lanjut bila rilis nyata:** signing release keystore via Actions
Secrets, unggah AAB ke track internal Play, invite tester, dan review
Crashlytics 24 jam setelah rilis untuk menentukan hold/lanjut.

---

*Referensi codelab: https://jti-polinema.github.io/flutter-codelab/*
