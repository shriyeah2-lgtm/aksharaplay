import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/local_demo_engine.dart';
import '../../core/providers.dart';
import '../../core/widgets.dart';
import '../../domain/models.dart';

class ChildDashboardScreen extends ConsumerStatefulWidget {
  const ChildDashboardScreen({super.key});

  @override
  ConsumerState<ChildDashboardScreen> createState() => _ChildDashboardScreenState();
}

class _ChildDashboardScreenState extends ConsumerState<ChildDashboardScreen> {
  Map<String, dynamic>? _dashboard;
  int _localCompletedToday = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    final child = ref.read(authControllerProvider).child;
    if (child == null) return;
    await ref.read(localDbProvider).seedBundledDatasetsIfEmpty();
    await ref.read(syncControllerProvider.notifier).refreshCounts(child.id);

    final localAll = await ref.read(localDbProvider).getAllAttemptsForChild(child.id);
    final today = DateTime.now().toUtc();
    _localCompletedToday = localAll.where((a) {
      final d = a.attemptedAt.toUtc();
      return a.completed && d.year == today.year && d.month == today.month && d.day == today.day;
    }).length;

    try {
      final res = await ref.read(apiClientProvider).dio.get('/learning/dashboard');
      if (mounted) {
        setState(() => _dashboard = res.data as Map<String, dynamic>);
      }
      await ref.read(authControllerProvider.notifier).refreshChildProfile();
    } catch (_) {
      final localDash = await LocalDemoEngine.buildChildDashboard(ref.read(localDbProvider), child);
      if (mounted) setState(() => _dashboard = localDash);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final sync = ref.watch(syncControllerProvider);
    final child = auth.child;
    if (child == null) {
      return Scaffold(
        body: Center(
          child: ElevatedButton(onPressed: () => context.go('/'), child: const Text('Go Home')),
        ),
      );
    }

    final langLabel = switch (child.preferredLanguageCode) {
      'ta' => 'தமிழ்',
      'hi' => 'हिन्दी',
      _ => 'English',
    };

    final daily = _dashboard?['daily_goal'] as Map<String, dynamic>?;
    final targetDaily = (daily?['target_activities'] as num?)?.toInt() ?? child.dailyGoalActivities;
    final doneDaily = (daily?['completed_today'] as num?)?.toInt() ?? _localCompletedToday;
    final progressRatio = targetDaily > 0 ? (doneDaily / targetDaily).clamp(0.0, 1.0) : 0.0;
    final badges = (_dashboard?['badges'] as List<dynamic>? ?? [])
        .map((b) => BadgeInfo.fromJson(b as Map<String, dynamic>))
        .toList();
    final recommended = (_dashboard?['recommended'] as List<dynamic>? ?? []);

    final games = [
      ('letter_sound', 'Letter-Sound', 'Hear & match', Icons.hearing_rounded, AksharaPalette.skySoft, AksharaPalette.skyBlue),
      ('word_building', 'Word Builder', 'Drag & spell', Icons.extension_rounded, AksharaPalette.lavenderSoft, AksharaPalette.lavender),
      ('letter_tracing', 'Letter Tracing', 'Trace & draw', Icons.gesture_rounded, AksharaPalette.greenSoft, AksharaPalette.lightGreen),
      ('read_aloud', 'Read-Aloud', 'Listen & read', Icons.record_voice_over_rounded, AksharaPalette.amberSoft, AksharaPalette.amberAccent),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text(avatarEmoji(child.avatarKey), style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 8),
            Expanded(
              child: Text('Hi, ${child.nickname}!', overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Rewards',
            onPressed: () => context.push('/child/rewards'),
            icon: const Icon(Icons.emoji_events_outlined),
          ),
          IconButton(
            tooltip: 'My Profile',
            onPressed: () => context.push('/child/profile'),
            icon: const Icon(Icons.person_outline_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            Row(
              children: [
                ActionChip(
                  avatar: const Icon(Icons.translate_rounded, size: 18),
                  label: Text(langLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
                  backgroundColor: AksharaPalette.skySoft,
                  onPressed: () async {
                    await context.push('/child/language');
                    _load();
                  },
                ),
                const SizedBox(width: 8),
                SyncStatusChip(
                  statusLabel: sync.statusLabel,
                  pendingCount: sync.pendingCount,
                  onTap: () => context.push('/child/sync'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Stats strip
            Card(
              color: AksharaPalette.creamCard,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatPill(icon: '⭐', value: '${child.totalStars}', label: 'Stars'),
                        _StatPill(icon: '🎯', value: 'Lvl ${child.currentLevel}', label: 'Level'),
                        _StatPill(icon: '🔥', value: '${child.currentStreak}d', label: 'Streak'),
                        _StatPill(icon: '🏅', value: '${badges.length}', label: 'Badges'),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Daily Goal: $doneDaily / $targetDaily', style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text('${child.dailyGoalMinutes} min calm pace', style: const TextStyle(fontSize: 12, color: AksharaPalette.inkMuted)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progressRatio,
                        minHeight: 12,
                        backgroundColor: AksharaPalette.skySoft,
                        color: AksharaPalette.lightGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Play & Learn ($langLabel)', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.04,
              children: [
                for (final g in games)
                  InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () async {
                      await context.push('/child/games/${g.$1}');
                      _load();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: g.$5,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: g.$6.withValues(alpha: 0.35), width: 1.5),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: Colors.white,
                            child: Icon(g.$4, color: g.$6, size: 30),
                          ),
                          const SizedBox(height: 10),
                          Text(g.$2, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
                          const SizedBox(height: 3),
                          Text(g.$3, style: const TextStyle(fontSize: 12.5, color: AksharaPalette.inkMuted)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            if (recommended.isNotEmpty) ...[
              const SizedBox(height: 22),
              Text('Recommended For You', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 10),
              for (final r in recommended.take(2))
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: const CircleAvatar(
                        backgroundColor: AksharaPalette.lavenderSoft,
                        child: Icon(Icons.auto_awesome_rounded, color: AksharaPalette.lavender),
                      ),
                      title: Text(gameDisplayTitle(r['game_type'] as String), style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(r['reason']?.toString() ?? 'Ready to play!'),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                      onTap: () => context.push('/child/games/${r['game_type']}'),
                    ),
                  ),
                ),
            ],
            if (badges.isNotEmpty) ...[
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recent Badges', style: Theme.of(context).textTheme.titleLarge),
                  TextButton(onPressed: () => context.push('/child/rewards'), child: const Text('See all')),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final b in badges.take(4))
                    Chip(
                      backgroundColor: AksharaPalette.greenSoft,
                      avatar: const Text('🏅'),
                      label: Text(b.title),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String icon;
  final String value;
  final String label;
  const _StatPill({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        Text(label, style: const TextStyle(fontSize: 12, color: AksharaPalette.inkMuted)),
      ],
    );
  }
}
