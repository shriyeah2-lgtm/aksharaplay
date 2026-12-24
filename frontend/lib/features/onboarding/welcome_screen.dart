import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AksharaPalette.skySoft, AksharaPalette.lavenderSoft],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      children: [
                        const Text('🦉✨', style: TextStyle(fontSize: 56)),
                        const SizedBox(height: 12),
                        Text(
                          'AksharaPlay',
                          style: Theme.of(context).textTheme.displaySmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Learn at Your Pace. Play Your Way.',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: AksharaPalette.inkMuted,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 14),
                        const Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            Chip(backgroundColor: Colors.white, label: Text('English')),
                            Chip(backgroundColor: Colors.white, label: Text('தமிழ்')),
                            Chip(backgroundColor: Colors.white, label: Text('हिन्दी')),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  ElevatedButton.icon(
                    onPressed: () => context.push('/child/login'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AksharaPalette.lightGreen,
                      minimumSize: const Size.fromHeight(64),
                    ),
                    icon: const Icon(Icons.child_care_rounded, size: 28),
                    label: const Text("I'm a Kid — Let's Play!"),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: () => context.push('/parent/login'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AksharaPalette.skyBlue,
                      minimumSize: const Size.fromHeight(60),
                    ),
                    icon: const Icon(Icons.family_restroom_rounded, size: 26),
                    label: const Text('Parent Portal'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => context.push('/parent/register'),
                    child: const Text('New Parent? Create Account'),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'A calm, offline-friendly reading & writing practice companion for ages 5–10. '
                    'Not a medical diagnostic tool.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12.5, color: AksharaPalette.inkMuted, height: 1.4),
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
