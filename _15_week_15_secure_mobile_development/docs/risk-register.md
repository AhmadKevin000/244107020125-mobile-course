# Risk Register — Campus Notify (Week 15)

| ID | Risiko | Severity | Status | Keputusan & justifikasi |
|---|---|---|---|---|
| SEC-001 | Backup OS & CA user dipercaya | Sedang | **Diperbaiki** | Manifest + networkSecurityConfig; diverifikasi build & jalan di emulator |
| SEC-002 | Binary tanpa obfuscation | Sedang | **Diperbaiki** | `--obfuscate --split-debug-info` di lokal & CI; symbols disimpan |
| SEC-003 | Logout menghapus data fitur lain | Sedang | **Diperbaiki** | Hapus kunci sesi saja; uji negatif 49/49 lulus |
| SEC-004 | Password demo tertanam | Tinggi (jika backend nyata) | **Diterima** | Backend tiruan, tanpa data nyata; saat backend nyata: autentikasi di server, password tidak pernah divalidasi klien |
| SEC-005 | Token plaintext | Tinggi | **Tidak ditemukan** | Secure storage terverifikasi via run-as (ciphertext) |
| SEC-006 | Tanpa certificate pinning | Sedang | **Ditunda** | Endpoint saat ini Firebase (pihak ketiga); pinning domain milik orang lain dilarang codelab; pinning menyusul bersama backend sendiri + rencana rotasi |
| SEC-007 | Log/analytics bocor data | Rendah | **Tidak ditemukan** | Tidak ada print/log; event hanya nama layar |
| SEC-008 | APK/AAB debug-signing (week 13/14) | Sedang | **Diterima sementara** | Tidak ada distribusi publik; keystore release menyusul saat distribusi nyata |
| SEC-009 | FCM token di kartu debug | Rendah | **Diterima** | Hanya build debug, token terpotong, tidak dikirim ke log |

## Risiko yang secara sadar diterima — justifikasi

1. **SEC-004 (password demo):** menerima karena tidak ada aset nyata di
   balik mock; perbaikannya (server-side auth) di luar scope praktikum
   dan sudah dicatat sebagai prasyarat rilis nyata.
2. **SEC-006 (tanpa pinning):** menerima sementara karena meng-pin
   domain Firebase yang tidak dikendalikan berisiko lebih besar
   (lock-out saat rotasi) daripada risikonya.
3. **SEC-008 (debug signing):** menerima sampai distribusi nyata karena
   tidak ada saluran distribusi publik; tindak lanjut terdokumentasi
   di laporan week 13/14.
