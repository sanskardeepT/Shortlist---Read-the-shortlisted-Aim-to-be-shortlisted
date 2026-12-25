import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/ads_service.dart';
import 'core/notifications.dart';
import 'core/preferences.dart';
import 'core/router.dart';
import 'core/theme.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (_) {}

  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      child: const ShortlistApp(),
    ),
  );
}

class ShortlistApp extends ConsumerStatefulWidget {
  const ShortlistApp({super.key});

  @override
  ConsumerState<ShortlistApp> createState() => _ShortlistAppState();
}

class _ShortlistAppState extends ConsumerState<ShortlistApp> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      initNotifications(ref.read(routerProvider));
      AdsService.initWithConsent();
    });
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Shortlist',
      debugShowCheckedModeBanner: false,
      locale: Locale(profile.lang),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: ShortlistTheme.light(profile.lang),
      darkTheme: ShortlistTheme.dark(profile.lang),
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
