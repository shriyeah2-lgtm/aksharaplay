import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/providers.dart';

class LanguageSelectionScreen extends ConsumerWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(authControllerProvider).activeLanguage;
    final langs = [
      ('en', 'English', 'English', 'NotoSans', 'Speech recognition supported (device/internet dependent).'),
      ('ta', 'Tamil', 'தமிழ்', 'NotoSansTamil', 'STT unavailable offline on most devices — uses interactive listen-and-match reading mode.'),
      ('hi', 'Hindi', 'हिन्दी', 'NotoSansDevanagari', 'Speech recognition (hi-IN) depends on device pack & internet; offline match mode always ready.'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Choose Learning Language')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Changing language switches your actual letters, words, audio, and reading activities — not just labels.',
            style: TextStyle(fontSize: 15, color: AksharaPalette.inkMuted),
          ),
          const SizedBox(height: 16),
          for (final l in langs)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                color: active == l.$1 ? AksharaPalette.skySoft : AksharaPalette.creamCard,
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () async {
                    await ref.read(authControllerProvider.notifier).setChildLanguage(l.$1);
                    if (context.mounted) context.pop();
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.$3,
                                style: TextStyle(fontFamily: l.$4, fontSize: 26, fontWeight: FontWeight.w700),
                              ),
                              Text(l.$2, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 6),
                              Text(l.$5, style: const TextStyle(fontSize: 12.5, color: AksharaPalette.inkMuted)),
                            ],
                          ),
                        ),
                        Icon(
                          active == l.$1 ? Icons.check_circle_rounded : Icons.circle_outlined,
                          color: active == l.$1 ? AksharaPalette.lightGreen : AksharaPalette.inkMuted,
                          size: 30,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Card(
            color: AksharaPalette.lavenderSoft,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Coming soon: Malayalam (മലയാളം), Telugu (తెలుగు), and Kannada (ಕನ್ನಡ).',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
