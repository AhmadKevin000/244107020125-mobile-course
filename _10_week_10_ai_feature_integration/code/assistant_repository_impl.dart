import 'package:dio/dio.dart';

import '../../../../core/failures.dart';
import '../../domain/repositories/assistant_repository.dart';
import '../datasources/ai_api.dart';

/// Implementasi port [AssistantRepository] ke Gemini REST API.
///
/// Tugas utamanya: menerjemahkan semua exception mentah (DioException,
/// StateError, FormatException) menjadi [Failure] sehingga presentation
/// tidak pernah melihat error teknis.
class AssistantRepositoryImpl implements AssistantRepository {
  const AssistantRepositoryImpl(this._api);

  final AiApi _api;

  @override
  Future<({String? reply, Failure? failure})> ask(String question) async {
    try {
      final reply = await _api.generateContent(question);
      return (reply: reply, failure: null);
    } on StateError {
      return (
        reply: null,
        failure: const LocalFailure(
          'API key AI belum diatur. Hubungi admin kampus atau atur di pengaturan.',
        ),
      );
    } on FormatException {
      return (
        reply: null,
        failure: const NetworkFailure(
          'Respons AI tidak dapat dibaca. Coba tanya dengan kalimat lain.',
        ),
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        return (
          reply: null,
          failure: const NetworkFailure(
            'Koneksi ke layanan AI lambat atau terputus. Coba lagi nanti.',
          ),
        );
      }
      final status = e.response?.statusCode;
      return (
        reply: null,
        failure: NetworkFailure(
          status == 429
              ? 'Layanan AI sedang sibuk (kuota terlampaui). Coba lagi nanti.'
              : 'Layanan AI bermasalah (kode $status). Coba lagi nanti.',
        ),
      );
    } catch (_) {
      return (
        reply: null,
        failure: const NetworkFailure('Gagal memanggil layanan AI.'),
      );
    }
  }
}
