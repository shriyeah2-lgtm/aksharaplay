import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/local_demo_engine.dart';
import '../../core/providers.dart';
import '../../domain/models.dart';

class RewardsScreen extends ConsumerStatefulWidget {
  const RewardsScreen({super.key});

  @override
  ConsumerState<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends ConsumerState<RewardsScreen> {
  Map<String, dynamic>? _data;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      try {
        final r = await ref.read(apiClientProvider).dio.get('/learning/rewards');
        if (mounted) setState(() => _data = r.data as Map<String, dynamic>);
      } catch (_) {
        final child = ref.read(authControllerProvider).child;
        if (child != null) {
          final badges = await LocalDemoEngine.computeBadges(ref.read(localDbProvider), child);
          if (mounted) {
            setState(() {
              _data = {
                'badges': badges
                    .map((b) => {
                          'code': b.code,
                          'title': b.title,
                          'description': b.description,
                          'icon_key': b.iconKey,
                          'points_bonus': b.pointsBonus,
                          'earned': b.earned,
                        })
                    .toList(),
              };
            });
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final child = ref.watch(authControllerProvider).child;
    final badges = (_data?['badges'] as List<dynamic>? ?? [])
        .map((e) => BadgeInfo.fromJson(e as Map<String, dynamic>))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('My Rewards & Badges')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            color: AksharaPalette.amberSoft,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(children: [const Text('⭐', style: TextStyle(fontSize: 30)), Text('${child?.totalStars ?? 0}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)), const Text('Stars')]),
                  Column(children: [const Text('🎯', style: TextStyle(fontSize: 30)), Text('Lvl ${child?.currentLevel ?? 1}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)), const Text('Level')]),
                  Column(children: [const Text('🔥', style: TextStyle(fontSize: 30)), Text('${child?.currentStreak ?? 0}d', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)), const Text('Streak')]),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text('Badges', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          if (badges.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Connect online once to refresh your official backend-verified badges!'),
              ),
            )
          else
            for (final b in badges)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  color: b.earned ? AksharaPalette.greenSoft : AksharaPalette.creamCard,
                  child: ListTile(
                    leading: Text(b.earned ? '🏅' : '🔒', style: const TextStyle(fontSize: 28)),
                    title: Text(b.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(b.description),
                    trailing: Text(b.earned ? 'Earned!' : '+${b.pointsBonus} pts', style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class ChildProfileScreen extends ConsumerWidget {
  const ChildProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(authControllerProvider).child;
    if (child == null) {
      return Scaffold(body: Center(child: ElevatedButton(onPressed: () => context.go('/'), child: const Text('Home'))));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  Text(avatarEmoji(child.avatarKey), style: const TextStyle(fontSize: 64)),
                  const SizedBox(height: 8),
                  Text(child.nickname, style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 4),
                  Text('Age ${child.age} • Play Code: ${child.loginCode}', style: const TextStyle(color: AksharaPalette.inkMuted)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.translate_rounded),
                  title: const Text('Learning Language'),
                  subtitle: Text(child.preferredLanguageCode.toUpperCase()),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/child/language'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.sync_rounded),
                  title: const Text('Offline Sync Status'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/child/sync'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.emoji_events_outlined),
                  title: const Text('My Badges & Stars'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/child/rewards'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).logout();
              if (context.mounted) context.go('/');
            },
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Switch User / Log Out'),
          ),
        ],
      ),
    );
  }
}
