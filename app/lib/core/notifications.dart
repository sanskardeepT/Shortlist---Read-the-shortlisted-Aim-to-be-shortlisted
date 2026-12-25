import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import 'preferences.dart';

const _allTopics = [
  'news_upsc_en',
  'news_upsc_hi',
  'news_upsc_mr',
  'news_mpsc_en',
  'news_mpsc_hi',
  'news_mpsc_mr',
];

Future<void> initNotifications(GoRouter router) async {
  try {
    final messaging = FirebaseMessaging.instance;
    final initial = await messaging.getInitialMessage();
    final initialNewsId = initial?.data['news_id'] as String?;
    if (initialNewsId != null && initialNewsId.isNotEmpty) {
      router.go('/detail/$initialNewsId');
    }

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage msg) {
      final newsId = msg.data['news_id'] as String?;
      if (newsId != null && newsId.isNotEmpty) {
        router.push('/detail/$newsId');
      }
    });
  } catch (_) {
    // Firebase unavailable in widget tests or emulator without Play Services.
  }
}

Future<void> syncNotificationTopics({
  required bool enabled,
  required String exam,
  required String lang,
}) async {
  try {
    final messaging = FirebaseMessaging.instance;
    final target = 'news_${exam.toLowerCase()}_${lang.toLowerCase()}';
    for (final topic in _allTopics) {
      if (enabled && topic == target) {
        await messaging.subscribeToTopic(topic);
      } else {
        await messaging.unsubscribeFromTopic(topic);
      }
    }
  } catch (_) {}
}

Future<void> showNotificationPermissionDialog(
  BuildContext context,
  WidgetRef ref,
) async {
  final l10n = AppLocalizations.of(context)!;
  final allow = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.notificationRationaleTitle),
      content: Text(l10n.notificationRationaleBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.notNow),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.allowNotifications),
        ),
      ],
    ),
  );

  final profile = ref.read(userProfileProvider);
  if (allow == true) {
    try {
      await FirebaseMessaging.instance.requestPermission();
    } catch (_) {}
    await ref.read(userProfileProvider.notifier).setNotificationsEnabled(true);
    await syncNotificationTopics(
      enabled: true,
      exam: profile.exam,
      lang: profile.lang,
    );
  } else {
    await ref.read(userProfileProvider.notifier).setNotificationsEnabled(false);
    await syncNotificationTopics(
      enabled: false,
      exam: profile.exam,
      lang: profile.lang,
    );
  }
}
