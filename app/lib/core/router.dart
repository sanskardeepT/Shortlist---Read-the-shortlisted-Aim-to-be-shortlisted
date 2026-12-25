import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/detail/detail_screen.dart';
import '../features/discuss/discuss_screen.dart';
import '../features/feed/feed_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/settings/settings_screen.dart';
import 'preferences.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final profile = ref.read(userProfileProvider);
  return GoRouter(
    initialLocation: profile.onboarded ? '/feed' : '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/feed',
        builder: (_, __) => const FeedScreen(),
      ),
      GoRoute(
        path: '/detail/:id',
        builder: (_, state) =>
            DetailScreen(newsId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: '/discuss/:id',
        builder: (_, state) =>
            DiscussScreen(newsId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: '/settings',
        builder: (_, __) => const SettingsScreen(),
      ),
    ],
  );
});
