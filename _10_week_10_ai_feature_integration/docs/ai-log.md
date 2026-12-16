# AI Log — Week 10 (Integrasi Fitur AI)

Fitur: **chat asisten kampus (Gemini API)** pada aplikasi Campus Notify —
feature-first Clean Architecture, Riverpod 3, Dio.

---

## 1. Prompt sistem + prompt user

### System prompt (di `AskAssistant.systemPrompt`, layer domain)

```text
Kamu asisten kampus yang ramah. Jawab dalam Bahasa Indonesia,
maksimal 2 kalimat, dan jangan pernah menyebut data pribadi lain.
```

| Komponen | Nilai | Tujuan |
| --- | --- | --- |
| Persona | Asisten kampus ramah, Bahasa Indonesia | Jawaban konsisten |
| Batas panjang | Maksimal 2 kalimat | Hemat kuota + respons ringkas di layar kecil |
| Privasi | Larangan menyebut data pribadi lain | Sesuai tabel risiko codelab |
| User prompt | `'<system prompt>\n\nPertanyaan: <input>'` | Satu endpoint non-streaming |
| Validasi input | Trim, tolak kosong & >500 karakter di use case | Hemat request, cegah prompt abal-abal |

## 2. Output awal AI (mentah, sebelum verifikasi)

AI mengusulkan arsitektur serupa codelab (`AiService` + secure storage + chat
screen), dengan perbedaan yang kemudian diverifikasi:

1. `AiApi` (data layer): REST Gemini `v1beta/models/gemini-pro:generateContent`
2. Repository impl menerjemahkan exception → `Failure`
3. `Notifier` chat state + halaman chat dengan bubble user/assistant
4. Validasi input kosong langsung di UI

## 3. Verifikasi 6 langkah + temuan

| Langkah | Hasil |
| --- | --- |
| Baca tiap baris | Dipahami; titik meragukan: nama model & shape respons Gemini |
| Grep import domain | `assistant_repository.dart`, `ask_assistant.dart`, entity → bebas Flutter/Dio ✔ |
| Cek API nyata | **Model `gemini-pro` sudah dicabut** dari v1beta (codelab memakainya); dipakai `gemini-2.0-flash`. Shape respons dicek: `candidates[0].content.parts[0].text` + guard bila kosong |
| `flutter analyze` | Bersih (0 error, 0 warning) |
| Test | 7 test baru: 5 unit (use case, fallback repo, entity) + 2 widget (balasan, dialog fallback) |
| Uji manual | Emulator: halaman kosong, kirim pertanyaan → **fallback dialog** karena API key memang belum diatur (jalur mitigasi risiko, bukan crash) ✔ |

### Temuan 1 — API kadaluarsa (mirip pola week 9)

Output awal AI menyalin codelab: `gemini-pro:generateContent` — model ini sudah
tidak tersedia di v1beta saat ini (diganti keluarga `gemini-2.x`). Dipilih
`gemini-2.0-flash` yang stabil dan murah. Klaim AI lagi-lagi hipotesis sampai
dicek ke dokumen API resmi.

### Temuan 2 — Validasi di UI vs domain

Usulan awal menaruh validasi "pertanyaan kosong" di widget. Dipindahkan ke use
case `AskAssistant.validate()` supaya aturan bisnis bisa diuji tanpa widget
dan tidak bisa terlewat kalau ada halaman lain yang memanggil use case.

## 4. Tabel keputusan per file

| File AI | Keputusan | Alasan |
| --- | --- | --- |
| `ai_api.dart` (datasource Gemini) | **Terima + refactor** | Ganti model, tambah timeout (20s/30s), guard respons kosong, tidak hardcode key |
| `assistant_repository_impl.dart` | **Terima** | Pemetaan DioException → Failure sudah benar; ditambah pesan khusus 429 (kuota) |
| `ask_assistant.dart` (use case) | **Terima + refactor** | Validasi dipindah dari UI ke use case; system prompt jadi konstanta domain |
| Chat state `Notifier` | **Terima** | Mengikuti API Riverpod 3 yang sudah dipakai project |
| `assistant_page.dart` (UI) | **Terima + sederhanakan** | Buang usulan animasi/streaming berlebihan; error lewat dialog fallback persis contoh codelab |
| API key di kode | **Tolak total** | Key hanya boleh lewat secure storage; kode tidak boleh menyimpan secret |

## 5. Tabel risiko & mitigasi (sesuai codelab)

| Risiko | Mitigasi yang dipakai |
| --- | --- |
| Bocor data pengguna | Tidak ada data profil/NIK dikirim — hanya pertanyaan bebas; system prompt melarang menjawab data pribadi |
| Biaya melonjak | Validasi panjang (maks 500 char) + tolak kosong tanpa panggil API + batas jawaban 2 kalimat |
| API error/down | Semua DioException → pesan ramah + dialog fallback (terbukti di emulator) |
| Key bocor di repo | API key hanya di secure storage; repository tidak pernah melempar key ke log/UI |

## 6. Bukti mesin hijau

```text
flutter analyze  -> 1 info (nama package, keputusan tertulis week 8)
dart format      -> 0 changed
flutter test     -> 40/40 passed (7 test baru)
```
