import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/providers.dart';
import '../../../core/widgets.dart';
import '../../../domain/models.dart';

class LetterSoundScreen extends ConsumerStatefulWidget {
  const LetterSoundScreen({super.key});

  @override
  ConsumerState<LetterSoundScreen> createState() => _LetterSoundScreenState();
}

class _LetterSoundScreenState extends ConsumerState<LetterSoundScreen> {
  List<ActivityItem> _items = [];
  int _index = 0;
  int _hintsUsed = 0;
  bool _showHint = false;
  bool _busy = false;
  DateTime _startedAt = DateTime.now();

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    final lang = ref.read(authControllerProvider).activeLanguage;
    await ref.read(localDbProvider).seedBundledDatasetsIfEmpty();
    final items = await ref.read(localDbProvider).getActivities(languageCode: lang, gameType: 'letter_sound');
    if (mounted) {
      setState(() {
        _items = items;
        _index = 0;
        _startedAt = DateTime.now();
      });
      if (items.isNotEmpty) _speak(items.first);
    }
  }

  Future<void> _speak(ActivityItem item) async {
    await ref.read(speechServiceProvider).speak(item.audioText, languageCode: item.languageCode);
  }

  Future<void> _choose(String option) async {
    if (_busy || _items.isEmpty) return;
    setState(() => _busy = true);
    final item = _items[_index];
    final ms = DateTime.now().difference(_startedAt).inMilliseconds;
    final outcome = await ref.read(authControllerProvider.notifier).submitActivityAttempt(
          activity: item,
          userAnswer: option,
          hintsUsed: _hintsUsed,
          durationMs: ms,
          completed: true,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    await showOutcomeDialog(
      context,
      outcome: outcome,
      onNext: () {
        setState(() {
          _index = (_index + 1) % _items.length;
          _hintsUsed = 0;
          _showHint = false;
          _startedAt = DateTime.now();
        });
        _speak(_items[_index]);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(authControllerProvider).activeLanguage;
    final font = fontFamilyForLanguage(lang);

    if (_items.isEmpty) {
      return Scaffold(appBar: AppBar(title: const Text('Letter-Sound Matching')), body: const Center(child: CircularProgressIndicator()));
    }
    final item = _items[_index];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Letter-Sound Matching'),
        actions: [
          Center(child: Padding(padding: const EdgeInsets.only(right: 16), child: Text('${_index + 1}/${_items.length}', style: const TextStyle(fontWeight: FontWeight.w700)))),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              color: AksharaPalette.skySoft,
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    Text(imageClueEmoji(item.imageKey), style: const TextStyle(fontSize: 52)),
                    const SizedBox(height: 10),
                    Text(item.promptText, style: TextStyle(fontFamily: font, fontSize: 20, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: () => _speak(item),
                      icon: const Icon(Icons.volume_up_rounded, size: 28),
                      label: const Text('Hear Sound Again'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.35,
              children: [
                for (final opt in item.options)
                  ElevatedButton(
                    onPressed: _busy ? null : () => _choose(opt),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AksharaPalette.ink,
                      side: const BorderSide(color: AksharaPalette.skyBlue, width: 2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                    ),
                    child: Text(opt, style: TextStyle(fontFamily: font, fontSize: 38, fontWeight: FontWeight.w700)),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  if (!_showHint) _hintsUsed++;
                  _showHint = true;
                });
              },
              icon: const Icon(Icons.lightbulb_outline_rounded),
              label: const Text('Need a Hint?'),
            ),
            if (_showHint) ...[
              const SizedBox(height: 12),
              Card(
                color: AksharaPalette.amberSoft,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text('💡 ${item.hintText}', style: TextStyle(fontFamily: font, fontSize: 15.5)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
