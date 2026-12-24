import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/providers.dart';
import '../../../core/widgets.dart';
import '../../../domain/models.dart';

class WordBuildingScreen extends ConsumerStatefulWidget {
  const WordBuildingScreen({super.key});

  @override
  ConsumerState<WordBuildingScreen> createState() => _WordBuildingScreenState();
}

class _WordBuildingScreenState extends ConsumerState<WordBuildingScreen> {
  List<ActivityItem> _items = [];
  int _index = 0;
  List<String> _bank = [];
  List<String> _built = [];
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
    final items = await ref.read(localDbProvider).getActivities(languageCode: lang, gameType: 'word_building');
    if (mounted) {
      setState(() {
        _items = items;
        _index = 0;
        _setupCurrent();
      });
    }
  }

  void _setupCurrent() {
    if (_items.isEmpty) return;
    final item = _items[_index];
    _bank = List<String>.from(item.options);
    _built = [];
    _hintsUsed = 0;
    _showHint = false;
    _startedAt = DateTime.now();
  }

  void _placeTile(int bankIdx) {
    setState(() {
      _built.add(_bank.removeAt(bankIdx));
    });
  }

  void _returnTile(int builtIdx) {
    setState(() {
      _bank.add(_built.removeAt(builtIdx));
    });
  }

  Future<void> _check() async {
    if (_busy || _items.isEmpty || _built.isEmpty) return;
    setState(() => _busy = true);
    final item = _items[_index];
    final word = _built.join('');
    final ms = DateTime.now().difference(_startedAt).inMilliseconds;
    final outcome = await ref.read(authControllerProvider.notifier).submitActivityAttempt(
          activity: item,
          userAnswer: word,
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
          _setupCurrent();
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(authControllerProvider).activeLanguage;
    final font = fontFamilyForLanguage(lang);

    if (_items.isEmpty) {
      return Scaffold(appBar: AppBar(title: const Text('Word Building')), body: const Center(child: CircularProgressIndicator()));
    }
    final item = _items[_index];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Word Building'),
        actions: [
          Center(child: Padding(padding: const EdgeInsets.only(right: 16), child: Chip(label: Text(item.difficulty == 1 ? 'Beginner' : 'Level ${item.difficulty}')))),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              color: AksharaPalette.lavenderSoft,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(imageClueEmoji(item.imageKey), style: const TextStyle(fontSize: 64)),
                    const SizedBox(height: 8),
                    Text(item.promptText, style: TextStyle(fontFamily: font, fontSize: 19, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
                    const SizedBox(height: 10),
                    TextButton.icon(
                      onPressed: () => ref.read(speechServiceProvider).speak(item.audioText, languageCode: item.languageCode),
                      icon: const Icon(Icons.volume_up_rounded),
                      label: const Text('Hear Word'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Drag target / Answer tray
            DragTarget<int>(
              onAcceptWithDetails: (details) => _placeTile(details.data),
              builder: (context, candidates, rejected) => Container(
                constraints: const BoxConstraints(minHeight: 88),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: candidates.isNotEmpty ? AksharaPalette.greenSoft : Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: candidates.isNotEmpty ? AksharaPalette.lightGreen : AksharaPalette.lavender,
                    width: 2.2,
                  ),
                ),
                child: _built.isEmpty
                    ? const Center(child: Text('Drag or tap letters below to build the word', style: TextStyle(color: AksharaPalette.inkMuted)))
                    : Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: [
                          for (int i = 0; i < _built.length; i++)
                            ActionChip(
                              backgroundColor: AksharaPalette.greenSoft,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              label: Text(_built[i], style: TextStyle(fontFamily: font, fontSize: 28, fontWeight: FontWeight.w700)),
                              onPressed: () => _returnTile(i),
                            ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Available Tiles (drag or tap):', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                for (int i = 0; i < _bank.length; i++)
                  Draggable<int>(
                    data: i,
                    feedback: Material(
                      color: Colors.transparent,
                      child: _TileChip(text: _bank[i], font: font, highlight: true),
                    ),
                    childWhenDragging: Opacity(opacity: 0.3, child: _TileChip(text: _bank[i], font: font)),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => _placeTile(i),
                      child: _TileChip(text: _bank[i], font: font),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        if (!_showHint) _hintsUsed++;
                        _showHint = true;
                      });
                    },
                    icon: const Icon(Icons.lightbulb_outline_rounded),
                    label: const Text('Hint'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => setState(_setupCurrent),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Reset'),
                  ),
                ),
              ],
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
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: (_busy || _built.isEmpty) ? null : _check,
              style: ElevatedButton.styleFrom(backgroundColor: AksharaPalette.lightGreen, minimumSize: const Size.fromHeight(60)),
              child: const Text('Check My Word'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TileChip extends StatelessWidget {
  final String text;
  final String font;
  final bool highlight;
  const _TileChip({required this.text, required this.font, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      decoration: BoxDecoration(
        color: highlight ? AksharaPalette.skySoft : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AksharaPalette.lavender, width: 2),
      ),
      child: Text(text, style: TextStyle(fontFamily: font, fontSize: 30, fontWeight: FontWeight.w700, color: AksharaPalette.ink)),
    );
  }
}
