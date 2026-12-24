import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/router.dart';
import 'app/theme.dart';
import 'core/providers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: AksharaPlayApp()));
}

class AksharaPlayApp extends ConsumerWidget {
  const AksharaPlayApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeLang = ref.watch(authControllerProvider.select((s) => s.activeLanguage));
    return MaterialApp.router(
      title: 'AksharaPlay',
      debugShowCheckedModeBanner: false,
      theme: buildAksharaTheme(languageCode: activeLang),
      routerConfig: appRouter,
    );
  }
}
