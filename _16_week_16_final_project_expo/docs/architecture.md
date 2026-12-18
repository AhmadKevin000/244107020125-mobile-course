# Arsitektur — Campus Notify

Aplikasi pengumuman kampus: login, feed pengumuman (cache offline),
notifikasi push (FCM), asisten AI (fallback lokal), monitoring
(Crashlytics/Analytics), CI/CD, dan hardening keamanan.

## Struktur feature-first (Clean Architecture)

```
lib/
├── core/                       # failure, util
├── routes.dart                 # path GoRouter
├── router.dart                 # GoRouter + redirect berbasis sesi
├── main.dart                   # bootstrap: Firebase, Crashlytics, FCM handler
├── infrastructure/
│   ├── network/                # api_client (Dio + interceptor 401→refresh)
│   └── messaging/              # push_provider, push_service (FCM)
└── features/
    ├── auth/        data | domain | presentation   # sesi di secure storage
    ├── announcements/ data | domain | presentation # feed + detail + offline
    └── assistant/   data | domain | presentation   # asisten AI + fallback
```

**Aturan dependensi:** `presentation → domain ← data`. Domain murni Dart
(tanpa Flutter/plugin); data mengimplementasikan port domain; DI lewat
Riverpod `Provider`.

## Alur data — contoh: buka detail pengumuman

```
HomePage (presentation)
  → onTap: event Analytics + router.go('/pengumuman/:id')
  → AnnouncementDetailPage
  → usecase/presenter (Riverpod provider, AsyncValue)
  → AnnouncementRepository (port domain)
  → AnnouncementRepositoryImpl (data): Dio API → cache Hive (offline-first)
  → error ditangani di repository → Failure domain → UI menampilkan
    status loading/error/empty (AsyncValue.when)
```

Autentikasi: `AuthApi` (mock, dikontrak seperti server nyata) →
`AuthRepositoryImpl` → `SessionRepositoryImpl` menyimpan token di
**flutter_secure_storage** (Android Keystore); interceptor Dio me-refresh
access token saat 401 lalu mengulang request.

## Keputusan teknis utama

| Keputusan | Alternatif yang tidak dipilih | Alasan |
|---|---|---|
| Riverpod | Bloc, setState | DI + stateAsyncValue konsisten dengan usecase; dipakai dari week 3 |
| feature-first | layer-first | feature semakin independen; cocok skala kecil–menengah |
| offline-first (Hive cache) | selalu fetch | pengumuman harus terbaca tanpa internet kampus |
| secure storage untuk token | SharedPreferences | plaintext readable via run-as/backup (terbukti week 15) |
| mock AuthApi di belakang port | langsung Dio+backend | backend belum ada; kontrak server nyata dipertahankan |
| FCM + background handler terdaftar sebelum runApp | handler di widget | pesan saat app terminated tetap tertangani |

## Konfigurasi & cara menjalankan

```
flutter pub get
flutter run -d emulator-5554     # login: mahasiswa@kampus.ac.id / rahasia123
```

Butuh `google-services.json` (FCM/Firebase) dan koneksi internet.
Kredensial demo, bukan data produksi. Asisten AI berjalan dengan fallback
lokal bila API key Gemini tidak tersedia (tampak sebagai dialog
"Layanan AI Bermasalah" — perilaku error yang disengaja).

## Batasan

- Backend auth masih tiruan (mock) — password divalidasi klien; rilis
  nyata menuntut autentikasi server.
- Tanpa certificate pinning (endpoint pihak ketiga/Firebase).
- APK/AAB debug-signing; distribusi Play/App Distribution belum tersedia.
- Riwayat risiko lengkap: `_15_week_15_secure_mobile_development/docs/`.
