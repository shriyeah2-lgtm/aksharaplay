import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/local_demo_engine.dart';
import '../../core/providers.dart';
import '../../core/widgets.dart';
import '../../domain/models.dart';

final selectedParentChildIdProvider = StateProvider<String?>((ref) => null);

class ParentDashboardScreen extends ConsumerStatefulWidget {
  const ParentDashboardScreen({super.key});

  @override
  ConsumerState<ParentDashboardScreen> createState() => _ParentDashboardScreenState();
}

class _ParentDashboardScreenState extends ConsumerState<ParentDashboardScreen> {
  List<ChildProfile> _children = [];
  Map<String, dynamic>? _overview;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = ref.read(apiClientProvider);
      final res = await api.dio.get('/children');
      final list = (res.data as List<dynamic>).map((e) => ChildProfile.fromJson(e as Map<String, dynamic>)).toList();
      _children = list;
      String? selected = ref.read(selectedParentChildIdProvider);
      if (list.isNotEmpty && (selected == null || !list.any((c) => c.id == selected))) {
        selected = list.first.id;
        ref.read(selectedParentChildIdProvider.notifier).state = selected;
      }
      if (selected != null && list.isNotEmpty) {
        final ov = await api.dio.get('/parent/children/$selected/overview');
        _overview = ov.data as Map<String, dynamic>;
      } else {
        _overview = null;
      }
    } catch (_) {
      final db = ref.read(localDbProvider);
      final list = await LocalDemoEngine.listChildren(db);
      _children = list;
      String? selected = ref.read(selectedParentChildIdProvider);
      if (list.isNotEmpty && (selected == null || !list.any((c) => c.id == selected))) {
        selected = list.first.id;
        ref.read(selectedParentChildIdProvider.notifier).state = selected;
      }
      if (selected != null && list.isNotEmpty) {
        final ch = list.firstWhere((c) => c.id == selected);
        _overview = await LocalDemoEngine.buildParentOverview(db, ch);
      } else {
        _overview = null;
      }
      _error = null;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPin(ChildProfile child) async {
    final pinCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Reset PIN for ${child.nickname}'),
        content: TextField(
          controller: pinCtrl,
          keyboardType: TextInputType.number,
          maxLength: 6,
          decoration: const InputDecoration(labelText: 'New PIN (4–6 digits)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save PIN')),
        ],
      ),
    );
    if (confirmed != true || pinCtrl.text.trim().length < 4) return;
    try {
      await ref.read(apiClientProvider).dio.post('/children/${child.id}/reset-pin', data: {'new_pin': pinCtrl.text.trim()});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('PIN updated for ${child.nickname} (Code: ${child.loginCode})')));
      }
    } catch (_) {
      await LocalDemoEngine.updateChild(ref.read(localDbProvider), child.id, {'pin': pinCtrl.text.trim()});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('PIN updated locally for ${child.nickname} (Code: ${child.loginCode})')));
      }
    }
  }

  Future<void> _deleteChild(ChildProfile child) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${child.nickname}?'),
        content: const Text('This removes the child profile and its learning records permanently.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AksharaPalette.gentleCoral),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(apiClientProvider).dio.delete('/children/${child.id}');
      await _load();
    } catch (_) {
      await LocalDemoEngine.deleteChild(ref.read(localDbProvider), child.id);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedId = ref.watch(selectedParentChildIdProvider);
    final selectedChild = _children.where((c) => c.id == selectedId).firstOrNull;
    final weekly = (_overview?['weekly_activity'] as List<dynamic>? ?? []);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Parent Dashboard'),
        actions: [
          IconButton(onPressed: () => context.push('/parent/settings'), icon: const Icon(Icons.settings_outlined)),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).logout();
              if (context.mounted) context.go('/');
            },
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AksharaPalette.skyBlue,
        foregroundColor: Colors.white,
        onPressed: () async {
          await context.push('/parent/children/new');
          _load();
        },
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add Child'),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 90),
                children: [
                  NonMedicalBanner(text: _overview?['disclaimer']?.toString()),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Card(color: AksharaPalette.coralSoft, child: Padding(padding: const EdgeInsets.all(14), child: Text(_error!))),
                  ],
                  const SizedBox(height: 16),
                  if (_children.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            const Text('👨‍👩‍👧', style: TextStyle(fontSize: 44)),
                            const SizedBox(height: 10),
                            const Text('No child profiles yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            const Text('Tap "Add Child" to create a profile and generate their unique Play Code & PIN.', textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    SizedBox(
                      height: 48,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (final c in _children)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                selected: c.id == selectedId,
                                label: Text('${avatarEmoji(c.avatarKey)} ${c.nickname}'),
                                onSelected: (_) {
                                  ref.read(selectedParentChildIdProvider.notifier).state = c.id;
                                  _load();
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (selectedChild != null) ...[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(avatarEmoji(selectedChild.avatarKey), style: const TextStyle(fontSize: 38)),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('${selectedChild.nickname} (Age ${selectedChild.age})', style: Theme.of(context).textTheme.titleLarge),
                                        Text('Play Code: ${selectedChild.loginCode} • Lang: ${selectedChild.preferredLanguageCode.toUpperCase()}', style: const TextStyle(fontSize: 13, color: AksharaPalette.inkMuted)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  ActionChip(label: const Text('Reset PIN'), avatar: const Icon(Icons.lock_reset, size: 16), onPressed: () => _resetPin(selectedChild)),
                                  ActionChip(
                                    label: const Text('Edit'),
                                    avatar: const Icon(Icons.edit_outlined, size: 16),
                                    onPressed: () async {
                                      await context.push('/parent/children/${selectedChild.id}/edit', extra: selectedChild);
                                      _load();
                                    },
                                  ),
                                  ActionChip(label: const Text('Delete'), avatar: const Icon(Icons.delete_outline, size: 16), onPressed: () => _deleteChild(selectedChild)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(child: _MiniMetric('Sessions', '${_overview?['total_sessions'] ?? 0}', AksharaPalette.skySoft)),
                          const SizedBox(width: 10),
                          Expanded(child: _MiniMetric('Completed', '${_overview?['total_completed'] ?? 0}', AksharaPalette.greenSoft)),
                          const SizedBox(width: 10),
                          Expanded(child: _MiniMetric('Stars', '${selectedChild.totalStars}', AksharaPalette.amberSoft)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (weekly.isNotEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Weekly Activity (Real Recorded Attempts)', style: Theme.of(context).textTheme.titleMedium),
                                const SizedBox(height: 16),
                                SizedBox(
                                  height: 170,
                                  child: BarChart(
                                    BarChartData(
                                      borderData: FlBorderData(show: false),
                                      gridData: const FlGridData(show: false),
                                      titlesData: FlTitlesData(
                                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                        bottomTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: true,
                                            getTitlesWidget: (val, _) {
                                              final i = val.toInt();
                                              if (i < 0 || i >= weekly.length) return const SizedBox();
                                              final d = (weekly[i]['date'] as String).substring(5);
                                              return Text(d, style: const TextStyle(fontSize: 10));
                                            },
                                          ),
                                        ),
                                      ),
                                      barGroups: [
                                        for (int i = 0; i < weekly.length; i++)
                                          BarChartGroupData(
                                            x: i,
                                            barRods: [
                                              BarChartRodData(
                                                toY: ((weekly[i]['count'] as num?)?.toDouble() ?? 0),
                                                width: 18,
                                                borderRadius: BorderRadius.circular(6),
                                                color: AksharaPalette.skyBlue,
                                              ),
                                            ],
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => context.push('/parent/analytics'),
                            icon: const Icon(Icons.bar_chart_rounded),
                            label: const Text('Analytics'),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => context.push('/parent/history'),
                            style: ElevatedButton.styleFrom(backgroundColor: AksharaPalette.lavender),
                            icon: const Icon(Icons.history_rounded),
                            label: const Text('History'),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => context.push('/parent/recommendations'),
                            style: ElevatedButton.styleFrom(backgroundColor: AksharaPalette.lightGreen),
                            icon: const Icon(Icons.tips_and_updates_outlined),
                            label: const Text('Tips & Weak Areas'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ],
              ),
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color bg;
  const _MiniMetric(this.label, this.value, this.bg);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(18)),
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          Text(label, style: const TextStyle(fontSize: 12, color: AksharaPalette.inkMuted)),
        ],
      ),
    );
  }
}

class ChildFormScreen extends ConsumerStatefulWidget {
  final ChildProfile? existing;
  const ChildFormScreen({super.key, this.existing});

  @override
  ConsumerState<ChildFormScreen> createState() => _ChildFormScreenState();
}

class _ChildFormScreenState extends ConsumerState<ChildFormScreen> {
  late final TextEditingController _nickCtrl;
  final _pinCtrl = TextEditingController();
  int _age = 7;
  String _lang = 'en';
  String _avatar = 'owl';
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nickCtrl = TextEditingController(text: widget.existing?.nickname ?? '');
    _age = widget.existing?.age ?? 7;
    _lang = widget.existing?.preferredLanguageCode ?? 'en';
    _avatar = widget.existing?.avatarKey ?? 'owl';
  }

  Future<void> _save() async {
    if (_nickCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Please enter a nickname.');
      return;
    }
    if (widget.existing == null && _pinCtrl.text.trim().length < 4) {
      setState(() => _error = 'Please enter a 4–6 digit PIN.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final api = ref.read(apiClientProvider);
      if (widget.existing == null) {
        await api.dio.post('/children', data: {
          'nickname': _nickCtrl.text.trim(),
          'age': _age,
          'avatar_key': _avatar,
          'preferred_language_code': _lang,
          'pin': _pinCtrl.text.trim(),
        });
      } else {
        await api.dio.patch('/children/${widget.existing!.id}', data: {
          'nickname': _nickCtrl.text.trim(),
          'age': _age,
          'avatar_key': _avatar,
          'preferred_language_code': _lang,
        });
      }
      if (mounted) context.pop();
    } catch (_) {
      final db = ref.read(localDbProvider);
      if (widget.existing == null) {
        await LocalDemoEngine.createChild(db, {
          'nickname': _nickCtrl.text.trim(),
          'age': _age,
          'avatar_key': _avatar,
          'preferred_language_code': _lang,
          'pin': _pinCtrl.text.trim(),
        });
      } else {
        await LocalDemoEngine.updateChild(db, widget.existing!.id, {
          'nickname': _nickCtrl.text.trim(),
          'age': _age,
          'avatar_key': _avatar,
          'preferred_language_code': _lang,
        });
      }
      if (mounted) context.pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final avatars = ['owl', 'fox', 'cat', 'panda', 'elephant', 'dolphin'];
    return Scaffold(
      appBar: AppBar(title: Text(widget.existing == null ? 'Create Child Profile' : 'Edit Child Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(controller: _nickCtrl, decoration: const InputDecoration(labelText: 'Nickname (no full legal name needed)')),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<int>(
                    initialValue: _age,
                    decoration: const InputDecoration(labelText: 'Age (5–10)'),
                    items: [for (int a = 5; a <= 10; a++) DropdownMenuItem(value: a, child: Text('$a years'))],
                    onChanged: (v) => setState(() => _age = v ?? 7),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _lang,
                    decoration: const InputDecoration(labelText: 'Learning Language'),
                    items: const [
                      DropdownMenuItem(value: 'en', child: Text('English')),
                      DropdownMenuItem(value: 'ta', child: Text('Tamil (தமிழ்)')),
                      DropdownMenuItem(value: 'hi', child: Text('Hindi (हिन्दी)')),
                    ],
                    onChanged: (v) => setState(() => _lang = v ?? 'en'),
                  ),
                  const SizedBox(height: 14),
                  const Text('Choose Avatar:', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    children: [
                      for (final a in avatars)
                        ChoiceChip(
                          selected: _avatar == a,
                          label: Text(avatarEmoji(a), style: const TextStyle(fontSize: 22)),
                          onSelected: (_) => setState(() => _avatar = a),
                        ),
                    ],
                  ),
                  if (widget.existing == null) ...[
                    const SizedBox(height: 14),
                    TextField(
                      controller: _pinCtrl,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: const InputDecoration(labelText: 'Child PIN (4–6 digits)'),
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(_error!, style: const TextStyle(color: AksharaPalette.gentleCoral)),
                  ],
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: _saving ? null : _save,
                    child: Text(widget.existing == null ? 'Create Profile' : 'Save Changes'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ParentAnalyticsScreen extends ConsumerStatefulWidget {
  const ParentAnalyticsScreen({super.key});

  @override
  ConsumerState<ParentAnalyticsScreen> createState() => _ParentAnalyticsScreenState();
}

class _ParentAnalyticsScreenState extends ConsumerState<ParentAnalyticsScreen> {
  Map<String, dynamic>? _data;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final cid = ref.read(selectedParentChildIdProvider);
      if (cid == null) return;
      try {
        final r = await ref.read(apiClientProvider).dio.get('/parent/children/$cid/analytics');
        if (mounted) setState(() => _data = r.data as Map<String, dynamic>);
      } catch (_) {
        final local = await LocalDemoEngine.buildParentAnalytics(ref.read(localDbProvider), cid);
        if (mounted) setState(() => _data = local);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final skills = (_data?['skills'] as List<dynamic>? ?? []);
    return Scaffold(
      appBar: AppBar(title: const Text('Skill Analytics')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          NonMedicalBanner(text: _data?['disclaimer']?.toString()),
          const SizedBox(height: 16),
          if (skills.isEmpty)
            const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('No analytics recorded yet.')))
          else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Accuracy by Skill (%)', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 200,
                      child: BarChart(
                        BarChartData(
                          maxY: 100,
                          borderData: FlBorderData(show: false),
                          titlesData: FlTitlesData(
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (val, _) {
                                  final i = val.toInt();
                                  if (i < 0 || i >= skills.length) return const SizedBox();
                                  final label = (skills[i]['label'] as String).split(' ').first;
                                  return Text(label, style: const TextStyle(fontSize: 11));
                                },
                              ),
                            ),
                          ),
                          barGroups: [
                            for (int i = 0; i < skills.length; i++)
                              BarChartGroupData(
                                x: i,
                                barRods: [
                                  BarChartRodData(
                                    toY: (skills[i]['accuracy'] as num?)?.toDouble() ?? 0,
                                    width: 24,
                                    borderRadius: BorderRadius.circular(6),
                                    color: AksharaPalette.lavender,
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            for (final s in skills)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    title: Text(s['label'] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('Attempts: ${s['attempts']} • Avg hints: ${s['avg_hints']}'),
                    trailing: Text('${s['accuracy']}%', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class ParentHistoryScreen extends ConsumerStatefulWidget {
  const ParentHistoryScreen({super.key});

  @override
  ConsumerState<ParentHistoryScreen> createState() => _ParentHistoryScreenState();
}

class _ParentHistoryScreenState extends ConsumerState<ParentHistoryScreen> {
  List<dynamic> _items = [];

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final cid = ref.read(selectedParentChildIdProvider);
      if (cid == null) return;
      try {
        final r = await ref.read(apiClientProvider).dio.get('/parent/children/$cid/history');
        if (mounted) setState(() => _items = (r.data as Map<String, dynamic>)['items'] as List<dynamic>? ?? []);
      } catch (_) {
        final local = await LocalDemoEngine.buildParentHistory(ref.read(localDbProvider), cid);
        if (mounted) setState(() => _items = local);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Activity History')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (_items.isEmpty)
            const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('No completed activities recorded yet.')))
          else
            for (final item in _items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    leading: Text(item['is_correct'] == true ? '🌟' : '💛', style: const TextStyle(fontSize: 24)),
                    title: Text('${item['game_label']} • ${item['target_answer']}'),
                    subtitle: Text('${item['language_code'].toString().toUpperCase()} • Lvl ${item['difficulty']} • Hints: ${item['hints_used']}'),
                    trailing: Text('${item['score']} pts', style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class ParentRecommendationsScreen extends ConsumerStatefulWidget {
  const ParentRecommendationsScreen({super.key});

  @override
  ConsumerState<ParentRecommendationsScreen> createState() => _ParentRecommendationsScreenState();
}

class _ParentRecommendationsScreenState extends ConsumerState<ParentRecommendationsScreen> {
  List<dynamic> _recs = [];
  List<dynamic> _weak = [];
  String? _disclaimer;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final cid = ref.read(selectedParentChildIdProvider);
      if (cid == null) return;
      try {
        final api = ref.read(apiClientProvider);
        final r1 = await api.dio.get('/parent/children/$cid/recommendations');
        final r2 = await api.dio.get('/parent/children/$cid/weak-areas');
        if (mounted) {
          setState(() {
            _disclaimer = r1.data['disclaimer']?.toString();
            _recs = r1.data['recommendations'] as List<dynamic>? ?? [];
            _weak = r2.data['items'] as List<dynamic>? ?? [];
          });
        }
      } catch (_) {
        final local = await LocalDemoEngine.buildParentRecommendations(ref.read(localDbProvider), cid);
        if (mounted) {
          setState(() {
            _disclaimer = local['disclaimer']?.toString();
            _recs = local['recommendations'] as List<dynamic>? ?? [];
            _weak = local['weak'] as List<dynamic>? ?? [];
          });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tips & Practice Areas')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          NonMedicalBanner(text: _disclaimer),
          const SizedBox(height: 16),
          Text('Practical Next Steps', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          for (final r in _recs)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                color: AksharaPalette.greenSoft,
                child: ListTile(
                  leading: const Icon(Icons.tips_and_updates_rounded, color: AksharaPalette.lightGreen),
                  title: Text('${r['game_label']} (Level ${r['current_difficulty']})', style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(r['suggestion']?.toString() ?? ''),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Text('Letters & Words Needing Extra Practice', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (_weak.isEmpty)
            const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('No tricky letters or words recorded yet.')))
          else
            for (final w in _weak)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  color: AksharaPalette.amberSoft,
                  child: ListTile(
                    title: Text('${w['item_label']} (${w['game_label']})', style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(w['plain_note']?.toString() ?? ''),
                    trailing: Text('${w['retry_count']} tries'),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
