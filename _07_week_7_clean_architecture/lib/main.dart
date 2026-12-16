import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/scheduler.dart';

import 'infrastructure/messaging/push_provider.dart';
import 'infrastructure/messaging/push_service.dart';
import 'router.dart';

/// Kolektor FrameTiming (Minggu 11): mengumpulkan metrik build/raster per
/// frame dari engine — data yang sama yang ditampilkan DevTools — lalu
/// menulis ringkasan per jendela 60 frame ke file agar bisa dievaluasi
/// dengan `adb shell cat` (console print tidak andal di profile mode).
class _PerfCollector {
  static final String _perfPath = () {
    try {
      return '${Directory.systemTemp.path}/perf.jsonl';
    } catch (_) {
      return '/data/user/0/com.example.u_07_week_7_clean_architecture/cache/perf.jsonl';
    }
  }();
  static final _window = <FrameTiming>[];

  static void onTimings(List<FrameTiming> timings) {
    _window.addAll(timings);
    if (_window.length < 60) return;
    final builds =
        _window.map((f) => f.buildDuration.inMicroseconds / 1000).toList()
          ..sort();
    final rasters =
        _window.map((f) => f.rasterDuration.inMicroseconds / 1000).toList()
          ..sort();
    final p95 = builds[(builds.length - 1) * 95 ~/ 100];
    final avgB = builds.fold<double>(0, (a, b) => a + b) / builds.length;
    final avgR = rasters.fold<double>(0, (a, b) => a + b) / rasters.length;
    final j16 = builds.where((b) => b > 16.7).length;
    final j32 = builds.where((b) => b > 32.0).length;
    _window.clear();

    final json =
        '{"frames":60,'
        '"avg_build_ms":${avgB.toStringAsFixed(2)},'
        '"p95_build_ms":${p95.toStringAsFixed(2)},'
        '"avg_raster_ms":${avgR.toStringAsFixed(2)},'
        '"jank16":$j16,"jank32":$j32}';
    try {
      final file = File(_perfPath);
      file.parent.createSync(recursive: true);
      file.writeAsStringSync('$json\n', mode: FileMode.append);
    } catch (_) {
      // Profiling tidak boleh mengganggu aplikasi.
    }
  }

  static void install() {
    try {
      File(_perfPath).parent.createSync(recursive: true);
      File(_perfPath)
          .writeAsStringSync('{"event":"installed"}\n', mode: FileMode.append);
    } catch (_) {}
    SchedulerBinding.instance.addTimingsCallback(onTimings);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  // Harus terdaftar sebelum runApp supaya pesan saat app tidak aktif tertangani.
  registerBackgroundHandler();

  if (!kReleaseMode) _PerfCollector.install();

  final container = ProviderContainer();
  final router = container.read(routerProvider);

  runApp(UncontrolledProviderScope(container: container, child: const MyApp()));

  // Deep link dari notifikasi butuh router yang sudah terpasang, jadi dipasang
  // setelah frame pertama; handleTerminated mengambil pesan pembuka aplikasi.
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    attachRouter(router.go);
    listenOpened();
    await handleTerminated();
  });

  // FCM diinisialisasi setelah UI tampil supaya jaringan yang lambat atau
  // layanan Firebase yang tidak terjangkau tidak memblokir startup.
  unawaited(_initPush(container));
}

Future<void> _initPush(ProviderContainer container) async {
  try {
    await requestNotificationPermission();
    await initLocalNotifications();
    listenForeground();
    await initFcmToken(
      onToken: (token) async {
        container.read(fcmTokenProvider.notifier).setToken(token);
        // Endpoint backend kampus: POST /devices
        //   { "fcm_token": token, "platform": "android" }
      },
    );
  } catch (_) {
    // FCM tidak tersedia; aplikasi tetap berjalan tanpa notifikasi.
  }
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Campus Notify',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
