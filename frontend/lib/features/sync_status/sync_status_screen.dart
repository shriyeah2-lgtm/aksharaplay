import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/providers.dart';
import '../../data/local/local_db.dart';

class SyncStatusScreen extends ConsumerStatefulWidget {
  const SyncStatusScreen({super.key});

  @override
  ConsumerState<SyncStatusScreen> createState() => _SyncStatusScreenState();
}

class _SyncStatusScreenState extends ConsumerState<SyncStatusScreen> {
  List<LocalAttemptsQueueData> _rows = [];

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    final child = ref.read(authControllerProvider).child;
    if (child == null) return;
    final rows = await ref.read(localDbProvider).getAllAttemptsForChild(child.id);
    await ref.read(syncControllerProvider.notifier).refreshCounts(child.id);
    if (mounted) setState(() => _rows = rows);
  }

  @override
  Widget build(BuildContext context) {
    final sync = ref.watch(syncControllerProvider);
    final onlineAsync = ref.watch(connectivityProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Offline Sync Status')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            color: sync.pendingCount == 0 ? AksharaPalette.greenSoft : AksharaPalette.amberSoft,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    sync.pendingCount == 0 ? 'All caught up!' : '${sync.pendingCount} activities waiting to sync',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  onlineAsync.when(
                    data: (online) => Text(online ? 'Network: Online' : 'Network: Offline (core games still work!)'),
                    loading: () => const Text('Checking network...'),
                    error: (_, __) => const Text('Network status unavailable'),
                  ),
                  if (sync.lastSyncedAt != null)
                    Text('Last synced: ${sync.lastSyncedAt!.toLocal()}', style: const TextStyle(fontSize: 12, color: AksharaPalette.inkMuted)),
                  if (sync.lastError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(sync.lastError!, style: const TextStyle(fontSize: 12.5)),
                    ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: sync.isSyncing
                        ? null
                        : () async {
                            await ref.read(syncControllerProvider.notifier).syncNow();
                            await _load();
                          },
                    icon: const Icon(Icons.sync_rounded),
                    label: Text(sync.isSyncing ? 'Syncing...' : 'Sync Now'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text('Recent Local Queue (${_rows.length})', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (_rows.isEmpty)
            const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('No local activities recorded yet.')))
          else
            for (final r in _rows.take(25))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    leading: Icon(
                      r.syncStatus == 'synced' ? Icons.cloud_done_rounded : Icons.cloud_upload_outlined,
                      color: r.syncStatus == 'synced' ? AksharaPalette.lightGreen : AksharaPalette.amberAccent,
                    ),
                    title: Text('${r.gameType} (${r.languageCode.toUpperCase()})'),
                    subtitle: Text('Status: ${r.syncStatus} • Retries: ${r.retryCount}'),
                    trailing: Text(r.localIsCorrect ? '⭐ ${r.localStars}' : 'Tried!'),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
