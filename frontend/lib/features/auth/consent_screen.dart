import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/providers.dart';
import '../../core/widgets.dart';

class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key});

  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen> {
  bool _dataPolicy = false;
  bool _audioPolicy = false;
  bool _nonMedical = false;

  Future<void> _accept() async {
    final ok = await ref.read(authControllerProvider.notifier).acceptConsent();
    if (!mounted || !ok) return;
    context.go('/parent/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final ready = _dataPolicy && _audioPolicy && _nonMedical;
    return Scaffold(
      appBar: AppBar(title: const Text('Parental Consent')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const NonMedicalBanner(),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Before creating child profiles', style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      CheckboxListTile(
                        value: _dataPolicy,
                        onChanged: (v) => setState(() => _dataPolicy = v ?? false),
                        title: const Text('Minimal Child Data Policy'),
                        subtitle: const Text(
                          'I consent to storing only my child’s nickname, age, avatar, language preference, '
                          'PIN hash, and learning progress records.',
                        ),
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                      const Divider(),
                      CheckboxListTile(
                        value: _audioPolicy,
                        onChanged: (v) => setState(() => _audioPolicy = v ?? false),
                        title: const Text('Audio & Privacy Safety'),
                        subtitle: const Text(
                          'I understand voice recordings are NOT stored by AksharaPlay or sent to its backend. '
                          'Speech recognition (where available) uses the device OS engine.',
                        ),
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                      const Divider(),
                      CheckboxListTile(
                        value: _nonMedical,
                        onChanged: (v) => setState(() => _nonMedical = v ?? false),
                        title: const Text('Educational Support Only'),
                        subtitle: const Text(
                          'I understand scores and adaptive hints are NOT a dyslexia diagnosis or clinical report.',
                        ),
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                      if (auth.error != null) ...[
                        const SizedBox(height: 8),
                        Text(auth.error!, style: const TextStyle(color: AksharaPalette.gentleCoral)),
                      ],
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: (ready && !auth.loading) ? _accept : null,
                        child: auth.loading
                            ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                            : const Text('I Agree & Continue'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
