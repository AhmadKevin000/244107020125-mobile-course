import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/failures.dart';
import '../providers/assistant_providers.dart';
import '../../domain/entities/assistant_message.dart';

/// Halaman chat asisten AI kampus.
///
/// UI tidak berisi logika AI: mengirim, loading, dan error semua berasal
/// dari [assistantChatProvider]. Error tampil sebagai dialog fallback
/// sesuai tabel risiko codelab.
class AssistantPage extends ConsumerStatefulWidget {
  const AssistantPage({super.key});

  @override
  ConsumerState<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends ConsumerState<AssistantPage> {
  final _question = TextEditingController();

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    final text = _question.text.trim();
    if (text.isEmpty) return;
    _question.clear();
    await ref.read(assistantChatProvider.notifier).send(text);

    final error = ref.read(assistantChatProvider).error;
    if (!mounted || error == null) return;
    _showFallbackDialog(error);
  }

  void _showFallbackDialog(Failure failure) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Layanan AI Bermasalah'),
        content: Text(failure.message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chat = ref.watch(assistantChatProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Asisten Kampus')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: chat.messages.isEmpty && !chat.busy
                  ? _EmptyHint()
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: chat.messages.length + (chat.busy ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (chat.busy && index == chat.messages.length) {
                          return const Padding(
                            padding: EdgeInsets.all(12),
                            child: Center(
                              child: SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                          );
                        }
                        final message = chat.messages[index];
                        final isUser = message.role == MessageRole.user;
                        return Align(
                          alignment: isUser
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            constraints: const BoxConstraints(maxWidth: 300),
                            decoration: BoxDecoration(
                              color: isUser
                                  ? Theme.of(context)
                                        .colorScheme
                                        .primaryContainer
                                  : Theme.of(context)
                                        .colorScheme
                                        .secondaryContainer,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(message.text),
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _question,
                      enabled: !chat.busy,
                      onSubmitted: (_) => chat.busy ? null : _send(),
                      decoration: const InputDecoration(
                        hintText: 'Tanya asisten kampus...',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: chat.busy ? null : _send,
                    child: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.smart_toy_outlined, size: 48),
          const SizedBox(height: 12),
          Text(
            'Tanya apa saja soal kampus',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
