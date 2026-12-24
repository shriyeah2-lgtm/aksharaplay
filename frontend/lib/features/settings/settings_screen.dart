import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/providers.dart';
import '../../core/secure_store.dart';
import '../../core/widgets.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _urlCtrl = TextEditingController();
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      _urlCtrl.text = await ref.read(secureStoreProvider).getBaseUrl();
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Privacy')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Backend API Server', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 6),
                  const Text(
                    'Default for Android emulator: ${SecureStore.defaultBaseUrl}\n'
                    'On a real phone, use your computer LAN IP (e.g. http://192.168.1.5:8000).',
                    style: TextStyle(fontSize: 12.5, color: AksharaPalette.inkMuted),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _urlCtrl,
                    decoration: const InputDecoration(labelText: 'Server URL'),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () async {
                      await ref.read(secureStoreProvider).setBaseUrl(_urlCtrl.text);
                      setState(() => _saved = true);
                    },
                    child: Text(_saved ? 'Saved!' : 'Save Server URL'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const NonMedicalBanner(),
          const SizedBox(height: 12),
          Card(
            color: AksharaPalette.skySoft,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Privacy Summary:\n'
                '• Minimal child data (nickname, age, avatar, language, hashed PIN, progress).\n'
                '• Voice recordings are never saved or uploaded.\n'
                '• Tokens are stored securely using platform keystore encryption.',
                style: TextStyle(fontSize: 13, height: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
