# Strategi Testing — Campus Notify

## Ringkasan hasil terverifikasi

| Bukti | Hasil |
|---|---|
| `flutter analyze` (Flutter master 3.52 + CI stable 3.50) | No issues found |
| `flutter test` | **49/49 lulus** (14 file test) |
| Integration test `app_test.dart` | lulus di emulator (week 12) |
| Integration test `telemetry_test.dart` | lulus di emulator (week 14) |
| CI GitHub Actions (`flutter-ci.yml`) | hijau, terakhir [run 50239847210](https://github.com/AhmadKevin000/244107020125-mobile-course/actions/runs/50239847210) — format → analyze → test+coverage → build APK+AAB obfuscated → artifact |

## Cakupan per lapisan

| Lapisan | File test | Yang dijaga |
|---|---|---|
| Auth domain/data | `auth_test`, `login_test`, `login_validation_test`, `refresh_test`, `session_clear_test` | validasi input, alur login, refresh 401, logout tidak menghapus kunci fitur lain (uji negatif) |
| Announcements | `get_announcements_test`, `repository_fetch_by_id_test`, `search_*` (4 file), `benchmark_list_test` | fetch sukses/gagal, cache offline-first, pencarian + debounce + empty state, performa list |
| Assistant | `assistant_test`, `assistant_ui_test` | fallback tanpa API key, UI asisten |
| Deep link | `deep_link_test` | notifikasi membuka rute yang benar |
| E2E (integration) | `app_test`, `telemetry_test` | login → feed → notifikasi; verifikasi Crashlytics/Analytics di perangkat |

Pola: repository/usecase diuji dengan **fake** (repository palsu, adapter
Dio tiruan, `FlutterSecureStorage.setMockInitialValues`) — tanpa jaringan
dan tanpa database sungguhan.

## Yang belum diuji (jujur)

- Tidak ada coverage target formal; `lcov.info` dihasilkan CI tapi belum
  dijadikan gate.
- Tidak ada golden test visual; konsistensi UI dijaga manual.
- Pinning sertifikat belum diimplementasi → belum ada test kegagalannya.
- Uji beban/soak dan test di perangkat fisik nyata belum dilakukan.
- Debug FCM card dan tombol uji non-fatal hanya diverifikasi manual di
  build debug (by design tidak masuk build release).
