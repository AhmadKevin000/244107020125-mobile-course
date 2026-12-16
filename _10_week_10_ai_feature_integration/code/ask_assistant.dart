import '../../../../core/failures.dart';
import '../repositories/assistant_repository.dart';

/// Satu operasi bisnis: bertanya kepada asisten AI kampus.
///
/// Use case ini yang memegang desain prompt (persona + batas) dan validasi
/// input supaya aturan AI tidak tersebar di widget maupun datasource.
class AskAssistant {
  const AskAssistant(this._repository);

  final AssistantRepository _repository;

  /// System prompt: persona + batas jawaban. Disimpan di domain agar
  /// konsisten dan mudah diuji.
  static const systemPrompt =
      'Kamu asisten kampus yang ramah. Jawab dalam Bahasa Indonesia, '
      'maksimal 2 kalimat, dan jangan pernah menyebut data pribadi lain.';

  /// Pertanyaan yang sama sekali kosong tidak perlu dikirim ke API
  /// (hemat kuota request sekaligus menghindari error).
  ({Failure? failure, String? clean}) validate(String question) {
    final clean = question.trim();
    if (clean.isEmpty) {
      return (
        failure: const LocalFailure('Pertanyaan tidak boleh kosong'),
        clean: null,
      );
    }
    if (clean.length > 500) {
      return (
        failure: const LocalFailure(
          'Pertanyaan terlalu panjang (maks 500 karakter)',
        ),
        clean: null,
      );
    }
    return (failure: null, clean: clean);
  }

  Future<({String? reply, Failure? failure})> call(String question) async {
    final check = validate(question);
    if (check.failure != null) return (reply: null, failure: check.failure);
    return _repository.ask(
      '${AskAssistant.systemPrompt}\n\nPertanyaan: ${check.clean}',
    );
  }
}
