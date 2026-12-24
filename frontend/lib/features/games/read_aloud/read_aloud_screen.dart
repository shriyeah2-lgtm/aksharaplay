import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/providers.dart';
import '../../../core/widgets.dart';
import '../../../domain/models.dart';

class ReadAloudScreen extends ConsumerStatefulWidget {
  const ReadAloudScreen({super.key});

  @override
  ConsumerState<ReadAloudScreen> createState() => _ReadAloudScreenState();
}

class _ReadAloudScreenState extends ConsumerState<ReadAloudScreen> {
  List<ActivityItem> _items = [];
  int _index = 0;
  bool _sttAvailable = false;
  bool _listening = false;
  String _recognized = '';
  String? _statusNote;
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
    final items = await ref.read(localDbProvider).getActivities(languageCode: lang, gameType: 'read_aloud');
    final online = await checkIsOnline();
    final sttOk = await ref.read(speechServiceProvider).isSttAvailableForLanguage(
          languageCode: lang,
          isOnline: online,
        );
    if (mounted) {
      setState(() {
        _items = items;
        _index = 0;
        _sttAvailable = sttOk;
        _statusNote = lang == 'ta'
            ? 'Tamil speech recognition is unavailable offline on most devices. Try our calm listen-and-match reading activity below!'
            : (!online
                ? 'You are offline — microphone speech recognition is paused. Use listen-and-match mode or self-check!'
                : (sttOk
                    ? 'Tap the mic to read aloud, or choose listen-and-match anytime. Accents are never penalized!'
                    : 'Speech recognition is unavailable on this device. Use listen-and-match mode below!'));
        _startedAt = DateTime.now();
      });
    }
  }

  Future<void> _listen() async {
    final item = _items[_index];
    setState(() {
      _listening = true;
      _recognized = '';
    });
    await ref.read(speechServiceProvider).listenOnce(
          languageCode: item.languageCode,
          onResult: (words) {
            if (mounted) {
              setState(() {
                _listening = false;
                _recognized = words;
              });
            }
          },
          onError: (err) {
            if (mounted) {
              setState(() {
                _listening = false;
                _statusNote = 'No worries! $err You can use listen-and-match below.';
              });
            }
          },
        );
  }

  Future<void> _submit({
    required String answer,
    bool altMode = false,
    bool? selfChecked,
  }) async {
    if (_busy || _items.isEmpty) return;
    setState(() => _busy = true);
    final item = _items[_index];
    final ms = DateTime.now().difference(_startedAt).inMilliseconds;
    final outcome = await ref.read(authControllerProvider.notifier).submitActivityAttempt(
          activity: item,
          userAnswer: answer,
          hintsUsed: 0,
          durationMs: ms,
          completed: true,
          usedAlternativeMode: altMode,
          selfCheckedCorrect: selfChecked,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    await showOutcomeDialog(
      context,
      outcome: outcome,
      onNext: () {
        setState(() {
          _index = (_index + 1) % _items.length;
          _recognized = '';
          _startedAt = DateTime.now();
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(authControllerProvider).activeLanguage;
    final font = fontFamilyForLanguage(lang);

    if (_items.isEmpty) {
      return Scaffold(appBar: AppBar(title: const Text('Read-Aloud')), body: const Center(child: CircularProgressIndicator()));
    }
    final item = _items[_index];

    return Scaffold(
      appBar: AppBar(title: const Text('Read-Aloud & Reading')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              color: AksharaPalette.amberSoft,
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    Text(imageClueEmoji(item.imageKey), style: const TextStyle(fontSize: 48)),
                    const SizedBox(height: 10),
                    Text(item.promptText, style: TextStyle(fontFamily: font, fontSize: 28, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
                    const SizedBox(height: 10),
                    Text(item.hintText, style: TextStyle(fontFamily: font, fontSize: 14, color: AksharaPalette.inkMuted), textAlign: TextAlign.center),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: () => ref.read(speechServiceProvider).speak(item.audioText, languageCode: item.languageCode),
                      style: ElevatedButton.styleFrom(backgroundColor: AksharaPalette.skyBlue),
                      icon: const Icon(Icons.volume_up_rounded),
                      label: const Text('Hear Reference Audio'),
                    ),
                  ],
                ),
              ),
            ),
            if (_statusNote != null) ...[
              const SizedBox(height: 12),
              Card(
                color: AksharaPalette.lavenderSoft,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, color: AksharaPalette.lavender),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_statusNote!, style: const TextStyle(fontSize: 13))),
                    ],
                  ),
                ),
              ),
            ],
            if (_sttAvailable) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _listening ? () => ref.read(speechServiceProvider).stopListening() : _listen,
                style: ElevatedButton.styleFrom(backgroundColor: _listening ? AksharaPalette.gentleCoral : AksharaPalette.lightGreen, minimumSize: const Size.fromHeight(60)),
                icon: Icon(_listening ? Icons.stop_rounded : Icons.mic_rounded, size: 28),
                label: Text(_listening ? 'Listening... Tap to Stop' : 'Tap & Read Aloud'),
              ),
              if (_recognized.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text('We heard: "$_recognized"', textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: _busy ? null : () => _submit(answer: _recognized),
                  child: const Text('Check My Reading'),
                ),
              ],
            ],
            const SizedBox(height: 18),
            const Text('Alternative Reading Activity (works offline!):', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 8),
            for (final opt in item.options)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: OutlinedButton(
                  onPressed: _busy ? null : () => _submit(answer: opt, altMode: true),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(54), backgroundColor: Colors.white),
                  child: Text(opt, style: TextStyle(fontFamily: font, fontSize: 18)),
                ),
              ),
            const SizedBox(height: 6),
            TextButton.icon(
              onPressed: _busy ? null : () => _submit(answer: item.targetAnswer, selfChecked: true),
              icon: const Icon(Icons.thumb_up_alt_outlined),
              label: const Text('I read it aloud with a grown-up!'),
            ),
          ],
        ),
      ),
    );
  }
}
