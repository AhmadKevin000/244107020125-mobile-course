# Threat Model — Campus Notify (Week 15)

## Aset, ancaman, kontrol

| # | Aset | Ancaman | Jalur serangan | Kontrol ada | Risiko awal |
|---|---|---|---|---|---|
| A1 | Access/refresh token sesi | Pencurian sesi di perangkat di-root / dari backup | Storage app (M9) | `flutter_secure_storage` (Keystore) | Rendah |
| A2 | Data pengumuman kampus | Penyadapan trafik jaringan publik | Jaringan (M5) | HTTPS Firebase/Cloud Functions | Rendah |
| A3 | API key asisten AI (opsional, milik pengguna) | Ekstraksi dari storage | Storage (M1/M9) | Secure storage; tidak pernah ke log | Rendah |
| A4 | Kredensial demo (`rahasia123`) | Menanam kredensial di kode klien | Binary (M1) | — | Sedang |
| A5 | FCM token perangkat | Penyalahgunaan push ke perangkat | Log/UI debug (M6) | Kartu debug `kDebugMode` saja, token terpotong | Rendah |
| A6 | Binary release | Reverse engineering logika | Binary (M7) | **(baru) obfuscate + split-debug-info** | Sedang |
| A7 | Data app saat backup/restore | Ekstraksi via adb backup | Backup OS (M8/M9) | **(baru) `allowBackup=false`** | Sedang |
| A8 | Kredibilitas server | MITM dengan CA user pada proxy | Jaringan (M5) | **(baru) networkSecurityConfig, CA system saja** | Rendah |

## Prioritas

1. **A7, A8, A6** — kemungkinan sedang, dampak sedang → diperbaiki minggu ini
   (SEC-001, SEC-002).
2. **A4** — backend tiruan untuk praktikum, password hanya valid di klien
   mock → **diterima** dengan alasan eksplisit (SEC-003, lihat risk register).
3. **A5** — hanya build debug → diterima.

## Pertanyaan 4 poin codelab

1. **Apa yang dilindungi?** Token sesi, API key, FCM token, integritas data pengumuman.
2. **Siapa penyerangnya?** Pengguna jahat dengan akses fisik, pemilik jaringan publik, pihak yang membongkar APK.
3. **Jalur serangan?** Storage app, backup OS, trafik jaringan, log/clipboard, binary.
4. **Kontrol?** Secure storage (Keystore), TLS + config ketat, obfuscation, minimisasi data (event analytics hanya nama layar), otorisasi tetap di sisi server bila backend nyata tersedia.
