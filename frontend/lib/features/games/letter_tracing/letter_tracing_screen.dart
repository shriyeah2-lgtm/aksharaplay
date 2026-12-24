import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/providers.dart';
import '../../../core/widgets.dart';
import '../../../domain/models.dart';

class LetterTracingScreen extends ConsumerStatefulWidget {
  const LetterTracingScreen({super.key});

  @override
  ConsumerState<LetterTracingScreen> createState() => _LetterTracingScreenState();
}

class _LetterTracingScreenState extends ConsumerState<LetterTracingScreen> {
  List<ActivityItem> _items = [];
  int _index = 0;
  final List<List<Offset>> _strokes = [];
  Size _canvasSize = const Size(300, 300);
  DateTime _startedAt = DateTime.now();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    final lang = ref.read(authControllerProvider).activeLanguage;
    await ref.read(localDbProvider).seedBundledDatasetsIfEmpty();
    final items = await ref.read(localDbProvider).getActivities(languageCode: lang, gameType: 'letter_tracing');
    if (mounted) {
      setState(() {
        _items = items;
        _index = 0;
        _strokes.clear();
        _startedAt = DateTime.now();
      });
    }
  }

  double _computeCoverage(ActivityItem item) {
    final allDrawn = _strokes.expand((s) => s).toList();
    if (allDrawn.isEmpty) return 0.0;
    if (item.strokeGuides.isEmpty) {
      return (allDrawn.length / 40.0).clamp(0.0, 1.0);
    }

    int hit = 0;
    int total = 0;
    for (final guide in item.strokeGuides) {
      for (final pt in guide) {
        total++;
        final gx = pt[0] * _canvasSize.width;
        final gy = pt[1] * _canvasSize.height;
        final near = allDrawn.any((p) => sqrt(pow(p.dx - gx, 2) + pow(p.dy - gy, 2)) <= 56);
        if (near) hit++;
      }
    }
    return total > 0 ? (hit / total).clamp(0.0, 1.0) : 0.6;
  }

  Future<void> _finishTracing() async {
    if (_busy || _items.isEmpty) return;
    setState(() => _busy = true);
    final item = _items[_index];
    final cov = _computeCoverage(item);
    final ms = DateTime.now().difference(_startedAt).inMilliseconds;
    final outcome = await ref.read(authControllerProvider.notifier).submitActivityAttempt(
          activity: item,
          userAnswer: item.targetAnswer,
          hintsUsed: 0,
          durationMs: ms,
          completed: true,
          strokeCoverage: cov,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    await showOutcomeDialog(
      context,
      outcome: outcome,
      onNext: () {
        setState(() {
          _index = (_index + 1) % _items.length;
          _strokes.clear();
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
      return Scaffold(appBar: AppBar(title: const Text('Letter Tracing')), body: const Center(child: CircularProgressIndicator()));
    }
    final item = _items[_index];

    return Scaffold(
      appBar: AppBar(title: const Text('Letter Tracing')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(item.promptText, style: TextStyle(fontFamily: font, fontSize: 18, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
            const SizedBox(height: 6),
            const Text(
              'Visual practice guide only — trace calmly with your finger (no handwriting grading or medical claims).',
              style: TextStyle(fontSize: 12, color: AksharaPalette.inkMuted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            Center(
              child: LayoutBuilder(
                builder: (ctx, _) {
                  final side = min(MediaQuery.of(ctx).size.width - 40, 320.0);
                  _canvasSize = Size(side, side);
                  return Container(
                    width: side,
                    height: side,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AksharaPalette.lightGreen, width: 2.5),
                    ),
                    child: GestureDetector(
                      onPanStart: (d) => setState(() => _strokes.add([d.localPosition])),
                      onPanUpdate: (d) => setState(() => _strokes.last.add(d.localPosition)),
                      child: CustomPaint(
                        painter: _TracingPainter(
                          letter: item.targetAnswer,
                          fontFamily: font,
                          guides: item.strokeGuides,
                          strokes: _strokes,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            Card(
              color: AksharaPalette.greenSoft,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text('🧭 Formation Guide: ${item.hintText}', style: TextStyle(fontFamily: font, fontSize: 14)),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => setState(() => _strokes.clear()),
                    icon: const Icon(Icons.cleaning_services_outlined),
                    label: const Text('Clear'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => ref.read(speechServiceProvider).speak(item.audioText, languageCode: item.languageCode),
                    icon: const Icon(Icons.volume_up_rounded),
                    label: const Text('Hear'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: (_busy || _strokes.isEmpty) ? null : _finishTracing,
              style: ElevatedButton.styleFrom(backgroundColor: AksharaPalette.lightGreen, minimumSize: const Size.fromHeight(58)),
              child: const Text('Done Tracing!'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TracingPainter extends CustomPainter {
  final String letter;
  final String fontFamily;
  final List<List<List<double>>> guides;
  final List<List<Offset>> strokes;

  _TracingPainter({
    required this.letter,
    required this.fontFamily,
    required this.guides,
    required this.strokes,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Large faint watermark letter
    final tp = TextPainter(
      text: TextSpan(
        text: letter,
        style: TextStyle(
          fontFamily: fontFamily,
          fontSize: size.width * 0.62,
          color: const Color(0xFFE5EEF5),
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2));

    // Formation guide dots
    final guidePaint = Paint()
      ..color = AksharaPalette.skyBlue.withValues(alpha: 0.55)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final g in guides) {
      if (g.length < 2) continue;
      final path = Path()..moveTo(g[0][0] * size.width, g[0][1] * size.height);
      for (int i = 1; i < g.length; i++) {
        path.lineTo(g[i][0] * size.width, g[i][1] * size.height);
      }
      canvas.drawPath(path, guidePaint);
      // Starting dot
      canvas.drawCircle(
        Offset(g[0][0] * size.width, g[0][1] * size.height),
        9,
        Paint()..color = AksharaPalette.amberAccent,
      );
    }

    // Child's finger strokes
    final strokePaint = Paint()
      ..color = AksharaPalette.lavender
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final s in strokes) {
      if (s.isEmpty) continue;
      final p = Path()..moveTo(s[0].dx, s[0].dy);
      for (int i = 1; i < s.length; i++) {
        p.lineTo(s[i].dx, s[i].dy);
      }
      canvas.drawPath(p, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TracingPainter oldDelegate) => true;
}
