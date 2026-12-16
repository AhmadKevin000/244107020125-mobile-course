import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:_07_week_7_clean_architecture/core/failures.dart';
import 'package:_07_week_7_clean_architecture/features/assistant/data/datasources/ai_api.dart';
import 'package:_07_week_7_clean_architecture/features/assistant/data/repositories/assistant_repository_impl.dart';
import 'package:_07_week_7_clean_architecture/features/assistant/domain/entities/assistant_message.dart';
import 'package:_07_week_7_clean_architecture/features/assistant/domain/repositories/assistant_repository.dart';
import 'package:_07_week_7_clean_architecture/features/assistant/domain/usecases/ask_assistant.dart';

class _FakeAssistantRepository implements AssistantRepository {
  _FakeAssistantRepository(this.reply);

  final String? reply;

  String? lastPrompt;

  @override
  Future<({String? reply, Failure? failure})> ask(String question) async {
    lastPrompt = question;
    return (reply: reply, failure: null);
  }
}

/// Secure storage tiruan yang melempar StateError persis seperti AiApi
/// saat API key tidak tersedia.
class _ThrowingStorage extends FlutterSecureStorage {
  _ThrowingStorage(this.stateError);

  final String stateError;

  @override
  Future<String?> read({
    required String key,
    dynamic iOptions,
    dynamic aOptions,
    dynamic lOptions,
    dynamic webOptions,
    dynamic mOptions,
    dynamic wOptions,
  }) => throw StateError(stateError);
}

void main() {
  group('AskAssistant (use case)', () {
    test('menyuntikkan system prompt dan memanggil repository', () async {
      final repo = _FakeAssistantRepository('Jawaban singkat.');
      final usecase = AskAssistant(repo);

      final result = await usecase.call('Jadwal kampus Senin?');

      expect(result.failure, isNull);
      expect(result.reply, 'Jawaban singkat.');
      expect(repo.lastPrompt, contains('Kamu asisten kampus yang ramah'));
      expect(repo.lastPrompt, contains('Jadwal kampus Senin?'));
    });

    test(
      'pertanyaan kosong ditolak tanpa memanggil API (hemat kuota)',
      () async {
        final repo = _FakeAssistantRepository('seharusnya tidak dipanggil');
        final result = await AskAssistant(repo).call('   ');

        expect(result.reply, isNull);
        expect(result.failure, isA<LocalFailure>());
        expect(repo.lastPrompt, isNull);
      },
    );

    test('pertanyaan di atas 500 karakter ditolak', () async {
      final repo = _FakeAssistantRepository(null);
      final result = await AskAssistant(repo).call('a' * 501);

      expect(result.failure, isA<LocalFailure>());
      expect(repo.lastPrompt, isNull);
    });
  });

  group('AssistantRepositoryImpl (fallback)', () {
    test('API key hilang menjadi LocalFailure ramah pengguna', () async {
      final repo = AssistantRepositoryImpl(
        AiApi(storage: _ThrowingStorage('AI_API_KEY_MISSING')),
      );

      final result = await repo.ask('Halo?');

      expect(result.reply, isNull);
      expect(result.failure, isA<LocalFailure>());
      expect(result.failure!.message, contains('API key'));
    });
  });

  test('urutan bubble percakapan tetap user lalu assistant', () {
    final messages = [
      const AssistantMessage(role: MessageRole.user, text: 'Halo'),
      const AssistantMessage(role: MessageRole.assistant, text: 'Hai!'),
    ];
    expect(messages.first.role, MessageRole.user);
    expect(messages.last.role, MessageRole.assistant);
  });
}
