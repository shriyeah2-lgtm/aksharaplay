import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/providers.dart';

class ChildLoginScreen extends ConsumerStatefulWidget {
  const ChildLoginScreen({super.key});

  @override
  ConsumerState<ChildLoginScreen> createState() => _ChildLoginScreenState();
}

class _ChildLoginScreenState extends ConsumerState<ChildLoginScreen> {
  final _codeCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();

  @override
  void dispose() {
    _codeCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _codeCtrl.text.trim().toUpperCase();
    final pin = _pinCtrl.text.trim();
    if (code.length < 4 || pin.length < 4) return;
    final ok = await ref.read(authControllerProvider.notifier).loginChild(loginCode: code, pin: pin);
    if (!mounted || !ok) return;
    context.go('/child/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Kid Sign In')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            color: AksharaPalette.creamCard,
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('🎈 Ready to play?', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  const Text(
                    'Enter your secret Play Code and PIN from your parent.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: AksharaPalette.inkMuted),
                  ),
                  const SizedBox(height: 22),
                  TextField(
                    controller: _codeCtrl,
                    textCapitalization: TextCapitalization.characters,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: 4),
                    decoration: const InputDecoration(
                      labelText: 'Play Code (e.g. PLAY24)',
                      prefixIcon: Icon(Icons.vpn_key_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _pinCtrl,
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    maxLength: 6,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: 6),
                    decoration: const InputDecoration(
                      labelText: 'PIN (4–6 digits)',
                      prefixIcon: Icon(Icons.lock_outline),
                      counterText: '',
                    ),
                  ),
                  if (auth.error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      auth.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AksharaPalette.gentleCoral, fontWeight: FontWeight.w600),
                    ),
                  ],
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: auth.loading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AksharaPalette.lightGreen,
                      minimumSize: const Size.fromHeight(62),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded, size: 30),
                    label: auth.loading
                        ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                        : const Text('Start Playing!'),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Demo kids: PLAY24 / 1234 (English) • TAM123 / 4321 (Tamil)',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AksharaPalette.inkMuted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
