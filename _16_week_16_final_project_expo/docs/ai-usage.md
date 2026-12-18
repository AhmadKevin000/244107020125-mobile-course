# Penggunaan AI — Campus Notify

## Alat & konteks

- **OpenCode** (agent coding, model GLM) selama pengerjaan codelab
  week 8–15: refactoring, penulisan test, debug pipeline CI, security
  review, dan penyusunan laporan.
- **Gemini API** untuk fitur asisten di aplikasi: **tidak tersedia**
  (tidak punya API key) — fitur didesain dengan **fallback lokal**
  sehingga dialog "Layanan AI Bermasalah" muncul sebagai perilaku error
  yang disengaja, bukan bug.

## Pola penggunaan & verifikasi

Setiap saran AI dianggap **hipotesis**, lalu diverifikasi dengan salah
satu: membaca kode, menjalankan test, build, atau uji dinamis di
emulator. Contoh nyata yang terdokumentasi di repo:

| Minggu | Keluaran AI | Verifikasi | Hasil |
|---|---|---|---|
| 13 | Dugaan penyebab gagal CI | Reproduksi lokal dengan Flutter stable 3.50.3 (clone resmi) + `flutter analyze` exit code | Ketemu 2 root cause nyata: lint `package_names` + deprecation `material.dart`; supresi diambil, dengan keputusan tertulis |
| 13 | Suggest `--fatal-infos` (dari codelab) | Dijalankan | Gagal → **ditolak**, dokumentasi alasan di workflow YAML |
| 14 | Wiring Crashlytics + integration test | Test di emulator + logcat (`FA-SVC: Logging event...`, `FIREBASE CRASHLYTICS`) | Dipakai; AI sempat typo `FirebaseCrshlyticsFatalError` → tertangkap `flutter analyze` → diperbaiki |
| 14 | Saran men-trigger telemetry | Diuji: standalone app tanpa semantics tak bisa dikendalikan → diganti **integration test** | Dipakai |
| 15 | Dugaan "token di shared_prefs" | Uji `run-as` dinamis | **False negative tidak ada / dugaan tidak berlaku** — ciphertext di Keystore (bukti screenshot week 15) |
| 15 | Identifikasi `deleteAll()` menghapus kunci fitur lain | Dibaca konteks kode + uji negatif baru | **Dipakai** — perbaikan nyata SEC-003 |

## Yang ditolak & alasannya

- `--fatal-infos` di CI (gagal di lapangan, lihat atas).
- Men-pin domain Firebase untuk "certificate pinning" — ditolak karena
  codelab melarang pinning domain pihak ketiga.
- Mengirim log mentah/berisi token ke layanan AI — ditolak; yang dikirim
  hanya potongan yang sudah disamarkan (praktik week 15).

## Aturan yang dipegang

1. Tidak ada kredensial/data pribadi ke layanan AI.
2. Saran AI tidak masuk repo tanpa test/bukta verifikasi.
3. Keputusan akhir (supresi lint, arsitektur, risiko yang diterima)
   selalu milik mahasiswa — didokumentasikan dengan alasan.
