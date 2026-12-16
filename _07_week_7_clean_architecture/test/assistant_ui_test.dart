import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:_07_week_7_clean_architecture/core/failures.dart';
import 'package:_07_week_7_clean_architecture/features/assistant/domain/repositories/assistant_repository.dart';
import 'package:_07_week_7_clean_architecture/features/assistant/domain/usecases/ask_assistant.dart';
import 'package:_07_week_7_clean_architecture/features/assistant/presentation/pages/assistant_page.dart';
import 'package:_07_week_7_clean_architecture/features/assistant/presentation/providers/assistant_providers.dart';

class _FakeRepository implements AssistantRepository {
  _FakeRepository(this.failure);

  final Failure? failure;

  @override
  Future<({String? reply, Failure? failure})> ask(String question) async {
    if (failure != null) return (reply: null, failure: failure);
    return (reply: 'Jadwal Mobile Senin jam 13.00.', failure: null);
  }
}

void main() {
  Future<void> pumpAssistant(WidgetTester tester, _FakeRepository repo) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          askAssistantProvider.overrideWith((ref) => AskAssistant(repo)),
        ],
        child: const MaterialApp(home: AssistantPage()),
      ),
    );
  }

  testWidgets('pertanyaan user mendapat balasan bubble assistant', (
    tester,
  ) async {
    await pumpAssistant(tester, _FakeRepository(null));

    await tester.enterText(
      find.widgetWithText(TextField, 'Tanya asisten kampus...'),
      'Jadwal Mobile kapan?',
    );
    await tester.tap(find.byIcon(Icons.send));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Jadwal Mobile kapan?'), findsOneWidget);
    expect(find.text('Jadwal Mobile Senin jam 13.00.'), findsOneWidget);
  });

  testWidgets('kegagalan AI memunculkan dialog fallback dengan pesan ramah', (
    tester,
  ) async {
    await pumpAssistant(
      tester,
      _FakeRepository(const NetworkFailure('Koneksi ke layanan AI lambat.')),
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Tanya asisten kampus...'),
      'Jadwal Mobile kapan?',
    );
    await tester.tap(find.byIcon(Icons.send));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Layanan AI Bermasalah'), findsOneWidget);
    expect(find.textContaining('Koneksi ke layanan AI'), findsOneWidget);
  });
}
