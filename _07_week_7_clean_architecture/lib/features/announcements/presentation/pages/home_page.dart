import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../infrastructure/messaging/push_provider.dart';
import '../../../../infrastructure/network/api_error_mapper.dart';
import '../../../../routes.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/announcement.dart';
import '../providers/announcement_providers.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final token = ref.watch(fcmTokenProvider);
    final announcements = ref.watch(announcementsProvider);
    final filtered = ref.watch(filteredAnnouncementsProvider);

    final itemCount = announcements.when(
      loading: () => 2,
      error: (error, _) => 2,
      data: (_) => filtered.isEmpty ? 2 : filtered.length + 2,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Notify'),
        actions: [
          IconButton(
            tooltip: 'Asisten AI',
            // Event Analytics non-sensitif (Minggu 14): hanya nama layar,
            // tanpa isi chat atau identitas pengguna.
            onPressed: () {
              FirebaseAnalytics.instance.logEvent(
                name: 'assistant_opened',
                parameters: {'screen_name': 'home'},
              );
              context.go(AppRoute.assistant);
            },
            icon: const Icon(Icons.smart_toy_outlined),
          ),
          IconButton(
            tooltip: 'Keluar',
            onPressed: () => ref.read(authStateProvider.notifier).logout(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        // Daftar dibangun lazy (optimasi Minggu 11): hanya item yang masuk
        // viewport yang di-build, bukan seluruh 30 pengumuman sekaligus.
        itemCount: itemCount,
        itemBuilder: (context, index) {
          // Header: judul + kolom pencarian.
          if (index == 0) {
            return const _HomeHeader();
          }
          if (itemCount == 2) {
            // Tidak ada item daftar: tampilkan state (loading/error/kosong).
            return announcements.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Text(messageForError(error)),
              data: (_) => const _EmptyState(),
            );
          }
          // Footer: debug FCM.
          if (index == itemCount - 1) {
            return DebugFcmCard(token: token);
          }
          final item = filtered[index - 1];
          return AnnouncementTile(
            announcement: item,
            onTap: () {
              FirebaseAnalytics.instance.logEvent(
                name: 'announcement_opened',
                parameters: {'screen_name': 'home'},
              );
              context.go(AppRoute.announcementOf(item.id));
            },
          );
        },
      ),
    );
  }
}

/// Header beranda: judul section dan kolom pencarian. Dibuat widget terpisah
/// supaya subtree-nya tidak ikut rebuild saat daftar item berganti.
class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Pengumuman', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Consumer(
          builder: (context, ref, _) => TextField(
            onChanged: (value) =>
                ref.read(searchQueryProvider.notifier).set(value),
            decoration: const InputDecoration(
              hintText: 'Cari judul pengumuman...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// State kosong saat hasil pencarian tidak ada yang cocok.
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(Icons.search_off, size: 48),
          SizedBox(height: 12),
          Text('Tidak ada pengumuman yang cocok'),
        ],
      ),
    );
  }
}

/// Tile satu pengumuman (extract widget — optimasi Minggu 11): constructor
/// konstan membuat elemen dapat direuse Flutter tanpa rebuild subtree.
class AnnouncementTile extends StatelessWidget {
  const AnnouncementTile({
    super.key,
    required this.announcement,
    required this.onTap,
  });

  final Announcement announcement;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(announcement.title),
        subtitle: Text(announcement.body),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

/// Kartu debug FCM di footer beranda.
class DebugFcmCard extends StatelessWidget {
  const DebugFcmCard({super.key, required this.token});

  final String? token;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text('Debug FCM', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Registration token (terpotong)'),
                const SizedBox(height: 4),
                Text(
                  _truncate(token),
                  style: const TextStyle(fontFamily: 'monospace'),
                ),
                // Alat verifikasi telemetry (Minggu 14): mengirim satu error
                // non-fatal buatan ke Crashlytics. Hanya ada di build debug,
                // tidak pernah ikut build rilis.
                if (kDebugMode)
                  TextButton(
                    onPressed: () => FirebaseCrashlytics.instance.recordError(
                      StateError('uji non-fatal telemetry week 14'),
                      StackTrace.current,
                      reason: 'verifikasi crashlytics',
                    ),
                    child: const Text('Uji laporan error non-fatal'),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

String _truncate(String? token) {
  if (token == null) return 'Belum tersedia';
  return token.length <= 12 ? token : '${token.substring(0, 12)}...';
}
