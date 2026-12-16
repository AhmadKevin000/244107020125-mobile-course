import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Klien REST untuk Gemini generateContent.
///
/// API key TIDAK PERNAH hardcode: dibaca dari secure storage saat panggil.
/// Jika belum diatur, user diarahkan ke pengaturan (LocalFailure), bukan
/// dikirim error mentah.
class AiApi {
  AiApi({Dio? dio, FlutterSecureStorage? storage})
    : _dio = dio ?? Dio(),
      _storage = storage ?? const FlutterSecureStorage();

  static const _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models';
  static const _model = 'gemini-2.0-flash';
  static const _apiKeyStorage = 'ai_api_key';
  static const _connectTimeout = Duration(seconds: 20);
  static const _receiveTimeout = Duration(seconds: 30);

  final Dio _dio;
  final FlutterSecureStorage _storage;

  Future<void> saveApiKey(String key) =>
      _storage.write(key: _apiKeyStorage, value: key.trim());

  Future<String?> readApiKey() => _storage.read(key: _apiKeyStorage);

  Future<bool> hasApiKey() async {
    final key = await readApiKey();
    return key != null && key.isNotEmpty;
  }

  /// Mengirim pertanyaan lengkap (termasuk system prompt dari use case).
  /// Membalikkan teks jawaban atau melempar DioException mentah —
  /// penerjemahan ke Failure menjadi tanggung jawab repository.
  Future<String> generateContent(String prompt) async {
    final key = await readApiKey();
    if (key == null || key.isEmpty) {
      throw StateError('AI_API_KEY_MISSING');
    }

    final response = await _dio.post<Map<String, dynamic>>(
      '$_baseUrl/$_model:generateContent',
      queryParameters: {'key': key},
      options: Options(
        headers: {'Content-Type': 'application/json'},
        sendTimeout: _connectTimeout,
        receiveTimeout: _receiveTimeout,
      ),
      data: {
        'contents': [
          {
            'parts': [
              {'text': prompt},
            ],
          },
        ],
      },
    );

    final candidates = response.data?['candidates'];
    if (candidates is! List || candidates.isEmpty) {
      throw const FormatException('RESPONSE_EMPTY');
    }
    final content = candidates.first['content'];
    final parts = content?['parts'];
    final text = parts is List && parts.isNotEmpty ? parts.first['text'] : null;
    if (text is! String || text.trim().isEmpty) {
      throw const FormatException('RESPONSE_EMPTY');
    }
    return text.trim();
  }
}
