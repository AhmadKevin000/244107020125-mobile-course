import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/failures.dart';
import '../../data/datasources/ai_api.dart';
import '../../data/repositories/assistant_repository_impl.dart';
import '../../domain/entities/assistant_message.dart';
import '../../domain/repositories/assistant_repository.dart';
import '../../domain/usecases/ask_assistant.dart';

/// DI terpusat fitur assistant. Widget tidak pernah membuat repository.
final aiApiProvider = Provider<AiApi>((ref) => AiApi());

final assistantRepositoryProvider = Provider<AssistantRepository>(
  (ref) => AssistantRepositoryImpl(ref.watch(aiApiProvider)),
);

final askAssistantProvider = Provider<AskAssistant>(
  (ref) => AskAssistant(ref.watch(assistantRepositoryProvider)),
);

/// State percakapan chat: daftar bubble + indikator berpikir + error terakhir.
class ChatState {
  const ChatState({this.messages = const [], this.busy = false, this.error});

  final List<AssistantMessage> messages;
  final bool busy;
  final Failure? error;

  ChatState copyWith({
    List<AssistantMessage>? messages,
    bool? busy,
    Failure? error,
    bool clearError = false,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      busy: busy ?? this.busy,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class AssistantChatNotifier extends Notifier<ChatState> {
  @override
  ChatState build() => const ChatState();

  Future<void> send(String question) async {
    state = state.copyWith(busy: true, clearError: true);
    final result = await ref.read(askAssistantProvider).call(question);

    final messages = [
      ...state.messages,
      AssistantMessage(role: MessageRole.user, text: question.trim()),
    ];
    if (result.failure != null) {
      // Fallback: bubble user tetap tampil, error jadi pesan ramah.
      state = ChatState(messages: messages, error: result.failure);
      return;
    }
    state = ChatState(
      messages: [
        ...messages,
        AssistantMessage(role: MessageRole.assistant, text: result.reply!),
      ],
    );
  }
}

final assistantChatProvider =
    NotifierProvider<AssistantChatNotifier, ChatState>(
      AssistantChatNotifier.new,
    );
