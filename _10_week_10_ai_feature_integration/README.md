# Laporan Praktikum Pemrograman Mobile - Week 10

## Integrasi Fitur AI (Chat Asisten Gemini)

---

## Identitas Mahasiswa

* **Nama:** Ahmad Kevin Malik Zakaria
* **NIM:** 244107020125
* **Kelas:** TI-3E
* **Mata Kuliah:** Pemrograman Mobile
* **Topik:** Integrasi fitur AI ke aplikasi mobile (LLM chat + prompt design + fallback)

---

## Fitur: Chat Asisten Kampus (Gemini API)

Satu fitur AI ditambahkan ke **Campus Notify** (`_07_week_7_clean_architecture/`):
**asisten tanya-jawab kampus** berbasis Gemini REST API, mengikuti arsitektur
codelab namun tetap dalam feature-first Clean Architecture.

### Arsitektur

```text
AssistantPage (UI bubble chat)
  -> AssistantChatNotifier (state: daftar bubble, busy, error)
    -> AskAssistant (use case: system prompt + validasi input)
      -> AssistantRepository (port domain)
        -> AssistantRepositoryImpl -> AiApi (Gemini REST, Dio)
                                       API key dari flutter_secure_storage
```

| Aspek | Implementasi |
| --- | --- |
| Model AI | `gemini-2.0-flash` (`v1beta:generateContent`) — model dari codelab (`gemini-pro`) sudah dicabut, dicek ke dokumen API |
| API key | **Tidak pernah hardcode** — dibaca dari secure storage saat dipanggil; tanpa key → pesan ramah, bukan crash |
| System prompt | Persona + bahasa Indonesia + maks 2 kalimat + larangan data pribadi (konstanta di domain) |
| Validasi input | Kosong & >500 karakter ditolak di use case — hemat kuota, tanpa panggil API |
| Error handling | Semua DioException/StateError/FormatException diterjemahkan jadi `Failure` ramah |
| Fallback | Dialog "Layanan AI Bermasalah" dengan pesan spesifik (timeout, 429 kuota, key hilang) |

---

## Prompt Design

```text
System: Kamu asisten kampus yang ramah. Jawab dalam Bahasa Indonesia,
        maksimal 2 kalimat, dan jangan pernah menyebut data pribadi lain.
User  : <system prompt>\n\nPertanyaan: <input pengguna>
```

| Komponen | Tujuan |
| --- | --- |
| Persona & bahasa | Respons konsisten sesuai konteks kampus |
| Batas 2 kalimat | Hemat biaya + cocok untuk layar mobile |
| Larangan data pribadi | Mitigasi risiko bocor data (codelab) |
| Validasi input | Query abal-abal tidak pernah keluar dari perangkat |

---

## Verifikasi & Temuan AI

Output awal AI diverifikasi 6 langkah (baca baris, grep import domain, cek API
vs dokumen resmi, analyze, test, uji manual). Dua temuan:

1. **Model kadaluarsa** — AI menyalin `gemini-pro` dari codelab, padahal model
   tersebut sudah dicabut dari v1beta. Diganti `gemini-2.0-flash`.
2. **Validasi di layer yang salah** — usulan awal menaruh validasi input di
   widget; dipindah ke use case agar bisa diuji murni dan tidak bisa terlewat.

Tabel keputusan per file + tabel risiko/mitigasi lengkap:
[`docs/ai-log.md`](docs/ai-log.md)

---

## Bukti Mesin Hijau

```text
flutter analyze  -> 1 info (nama package, keputusan tertulis week 8)
dart format      -> 0 changed
flutter test     -> 40/40 passed (7 test baru: 5 unit + 2 widget)
```

Test mencakup: system prompt tersuntik, pertanyaan kosong/panjang ditolak
tanpa memanggil API, API key hilang → `LocalFailure`, balasan chat muncul,
dan dialog fallback tampil saat AI gagal.

---

## Uji Manual di Emulator

| Halaman asisten (awal) | Fallback tanpa API key |
| :---: | :---: |
| ![Asisten](screenshots/22-asisten-kosong-week10.png) | ![Fallback](screenshots/23-asisten-fallback-week10.png) |

Skenario: buka asisten dari ikon 🤖 di Home → ketik "Jadwal kuliah Senin
kapan?" → kirim. Karena API key belum diatur, muncul fallback dialog
"API key AI belum diatur..." — persis jalur mitigasi risiko di codelab,
**bukan crash**.

---

## Tabel Risiko & Mitigasi

| Risiko | Mitigasi |
| --- | --- |
| Bocor data pengguna | Tidak ada data profil dikirim; system prompt melarang data pribadi |
| Biaya melonjak | Validasi input + tolak kosong + batas jawaban 2 kalimat |
| API error/down | Pemetaan error → pesan ramah + dialog fallback (terbukti di emulator) |
| Key bocor di repo | Key hanya di secure storage, tidak pernah masuk kode/log |

---

## Kode (folder `code/`)

| File | Isi |
| --- | --- |
| [`code/ask_assistant.dart`](code/ask_assistant.dart) | Use case: system prompt + validasi |
| [`code/assistant_repository.dart`](code/assistant_repository.dart) | Port domain |
| [`code/ai_api.dart`](code/ai_api.dart) | Datasource Gemini REST |
| [`code/assistant_repository_impl.dart`](code/assistant_repository_impl.dart) | Pemetaan error → Failure |
| [`code/assistant_providers.dart`](code/assistant_providers.dart) | DI + chat state (Riverpod 3) |
| [`code/assistant_page.dart`](code/assistant_page.dart) | UI chat + fallback dialog |
| [`code/assistant_test.dart`](code/assistant_test.dart) | 5 unit test |
| [`code/assistant_ui_test.dart`](code/assistant_ui_test.dart) | 2 widget test |
| [`code/pr-diff.patch`](code/pr-diff.patch) | Diff lengkap PR |
| [`docs/ai-log.md`](docs/ai-log.md) | Prompt, verifikasi, keputusan |

---

## Refleksi

**Q1: Fitur AI mana yang diintegrasikan dan mengapa?**
Chat asisten kampus (Gemini). Paling melatih isi codelab minggu ini: prompt
design, biaya/kuota, error handling, dan fallback — semuanya konkret dan bisa
diuji. OCR/STT menambah izin kamera & rekam yang berat di lingkungan test.

**Q2: Bagaimana privasi pengguna dilindungi?**
Tidak ada data profil/NIK yang dikirim ke API — hanya pertanyaan bebas;
system prompt eksplisit melarang menjawab dengan data pribadi; dan API key
tidak pernah hardcode (secure storage).

**Q3: Fallback apa yang disediakan jika layanan AI error?**
Dialog "Layanan AI Bermasalah" dengan pesan ramah sesuai penyebab: timeout
("coba lagi nanti"), 429 (kuota), key hilang (arahkan ke pengaturan), respons
kosong (minta coba kalimat lain). Bubble pertanyaan tetap tampil sehingga
percakapan tidak hilang.

**Q4: Satu hal yang dipelajari tentang UX fitur AI di mobile?**
Kecepatan menampilkan keadaan "berpikir" itu penting: indikator loading +
tombol disabled mencegah user men-spam request berbayar. Dan error AI harus
**selalu** punya jalur fallback yang ramah — layanan AI itu bisa down kapan
saja, jangan pernah membiarkan user menabrak exception mentah.
