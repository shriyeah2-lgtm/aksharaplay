import 'package:go_router/go_router.dart';

import '../domain/models.dart';
import '../features/auth/child_login_screen.dart';
import '../features/auth/consent_screen.dart';
import '../features/auth/parent_auth_screens.dart';
import '../features/child_dashboard/child_dashboard_screen.dart';
import '../features/games/letter_sound/letter_sound_screen.dart';
import '../features/games/letter_tracing/letter_tracing_screen.dart';
import '../features/games/read_aloud/read_aloud_screen.dart';
import '../features/games/word_building/word_building_screen.dart';
import '../features/language/language_selection_screen.dart';
import '../features/onboarding/welcome_screen.dart';
import '../features/parent_dashboard/parent_dashboard_screen.dart';
import '../features/rewards/rewards_and_profile_screens.dart';
import '../features/settings/settings_screen.dart';
import '../features/sync_status/sync_status_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, __) => const WelcomeScreen()),
    GoRoute(path: '/parent/login', builder: (_, __) => const ParentLoginScreen()),
    GoRoute(path: '/parent/register', builder: (_, __) => const ParentRegisterScreen()),
    GoRoute(path: '/parent/consent', builder: (_, __) => const ConsentScreen()),
    GoRoute(path: '/parent/dashboard', builder: (_, __) => const ParentDashboardScreen()),
    GoRoute(path: '/parent/children/new', builder: (_, __) => const ChildFormScreen()),
    GoRoute(
      path: '/parent/children/:id/edit',
      builder: (_, state) => ChildFormScreen(existing: state.extra as ChildProfile?),
    ),
    GoRoute(path: '/parent/analytics', builder: (_, __) => const ParentAnalyticsScreen()),
    GoRoute(path: '/parent/history', builder: (_, __) => const ParentHistoryScreen()),
    GoRoute(path: '/parent/recommendations', builder: (_, __) => const ParentRecommendationsScreen()),
    GoRoute(path: '/parent/settings', builder: (_, __) => const SettingsScreen()),
    GoRoute(path: '/child/login', builder: (_, __) => const ChildLoginScreen()),
    GoRoute(path: '/child/dashboard', builder: (_, __) => const ChildDashboardScreen()),
    GoRoute(path: '/child/language', builder: (_, __) => const LanguageSelectionScreen()),
    GoRoute(path: '/child/games/letter_sound', builder: (_, __) => const LetterSoundScreen()),
    GoRoute(path: '/child/games/word_building', builder: (_, __) => const WordBuildingScreen()),
    GoRoute(path: '/child/games/letter_tracing', builder: (_, __) => const LetterTracingScreen()),
    GoRoute(path: '/child/games/read_aloud', builder: (_, __) => const ReadAloudScreen()),
    GoRoute(path: '/child/rewards', builder: (_, __) => const RewardsScreen()),
    GoRoute(path: '/child/profile', builder: (_, __) => const ChildProfileScreen()),
    GoRoute(path: '/child/sync', builder: (_, __) => const SyncStatusScreen()),
  ],
);
