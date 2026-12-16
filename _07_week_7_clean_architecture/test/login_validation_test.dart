import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:_07_week_7_clean_architecture/core/failures.dart';
import 'package:_07_week_7_clean_architecture/features/auth/domain/entities/auth_session.dart';
import 'package:_07_week_7_clean_architecture/features/auth/domain/repositories/auth_repository.dart';
import 'package:_07_week_7_clean_architecture/features/auth/domain/repositories/session_repository.dart';
import 'package:_07_week_7_clean_architecture/features/auth/domain/usecases/login.dart';
import 'package:_07_week_7_clean_architecture/features/auth/presentation/pages/login_page.dart';
import 'package:_07_week_7_clean_architecture/features/auth/presentation/providers/auth_providers.dart';

class _FakeSessionRepository implements SessionRepository {
  @override
  Future<void> save(AuthSession session) async {}

  @override
  Future<String?> readAccess() async => null;

  @override
  Future<String?> readRefresh() async => null;

  @override
  Future<void> clear() async {}
}

class _NeverAuthRepository implements AuthRepository {
  @override
  Future<({AuthSession? session, Failure? failure})> authenticate({
    required String email,
    required String password,
  }) async {
    return (
      session: null,
      failure: const AuthFailure('simulasi: kredensial ditolak'),
    );
  }

  @override
  Future<({String? access, Failure? failure})> refresh(String refreshToken) {
    throw UnimplementedError();
  }
}

void main() {
  Future<void> pumpLogin(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // Secure storage & jaringan tidak tersedia di environment test.
          sessionRepositoryProvider.overrideWith(
            (ref) => _FakeSessionRepository(),
          ),
          loginProvider.overrideWith(
            (ref) => Login(_NeverAuthRepository(), _FakeSessionRepository()),
          ),
        ],
        child: const MaterialApp(home: LoginPage()),
      ),
    );
    // Tunggu authStateProvider selesai build (state awal = AsyncLoading).
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> fillForm(
    WidgetTester tester, {
    String? email,
    String? password,
  }) async {
    if (email != null) {
      await tester.enterText(find.widgetWithText(TextField, 'Email'), email);
    }
    if (password != null) {
      await tester.enterText(
        find.widgetWithText(TextField, 'Kata sandi'),
        password,
      );
    }
  }

  testWidgets('email dan sandi kosong memunculkan pesan error lokal', (
    tester,
  ) async {
    await pumpLogin(tester);
    await fillForm(tester, email: '  ', password: '');

    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(find.text('Email tidak boleh kosong'), findsOneWidget);
    expect(find.text('Kata sandi tidak boleh kosong'), findsOneWidget);
  });

  testWidgets('sandi berisi spasi saja dianggap kosong', (tester) async {
    await pumpLogin(tester);
    await fillForm(tester, email: 'mahasiswa@kampus.ac.id', password: '   ');

    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(find.text('Kata sandi tidak boleh kosong'), findsOneWidget);
  });

  testWidgets('format email salah memunculkan pesan format tidak valid', (
    tester,
  ) async {
    await pumpLogin(tester);
    await fillForm(tester, email: 'bukan-email', password: 'rahasia123');

    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(find.text('Format email tidak valid'), findsOneWidget);
    expect(find.text('Email tidak boleh kosong'), findsNothing);
  });

  testWidgets('input valid tidak menampilkan pesan error lokal', (
    tester,
  ) async {
    await pumpLogin(tester);
    await fillForm(
      tester,
      email: 'mahasiswa@kampus.ac.id',
      password: 'rahasia123',
    );

    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(find.text('Email tidak boleh kosong'), findsNothing);
    expect(find.text('Format email tidak valid'), findsNothing);
    expect(find.text('Kata sandi tidak boleh kosong'), findsNothing);
  });
}
