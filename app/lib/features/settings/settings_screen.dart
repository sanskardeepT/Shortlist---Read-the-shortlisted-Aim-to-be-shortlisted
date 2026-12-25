import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants.dart';
import '../../core/notifications.dart';
import '../../core/preferences.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final profile = ref.watch(userProfileProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.priorityExamLabel,
              style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'UPSC', label: Text('UPSC')),
              ButtonSegment(value: 'MPSC', label: Text('MPSC')),
            ],
            selected: {profile.exam},
            onSelectionChanged: (s) async {
              await ref.read(userProfileProvider.notifier).setExam(s.first);
              await syncNotificationTopics(
                enabled: profile.notificationsEnabled,
                exam: s.first,
                lang: profile.lang,
              );
            },
          ),
          const SizedBox(height: 20),
          Text(l10n.languageLabel,
              style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'en', label: Text('English')),
              ButtonSegment(value: 'hi', label: Text('हिन्दी')),
              ButtonSegment(value: 'mr', label: Text('मराठी')),
            ],
            selected: {profile.lang},
            onSelectionChanged: (s) async {
              await ref.read(userProfileProvider.notifier).setLanguage(s.first);
              await syncNotificationTopics(
                enabled: profile.notificationsEnabled,
                exam: profile.exam,
                lang: s.first,
              );
            },
          ),
          const SizedBox(height: 20),
          Text('News state priority',
              style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Maharashtra', label: Text('Maharashtra')),
              ButtonSegment(value: 'All India', label: Text('All India')),
            ],
            selected: {profile.newsState},
            onSelectionChanged: (s) =>
                ref.read(userProfileProvider.notifier).setNewsState(s.first),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.notificationsLabel),
            value: profile.notificationsEnabled,
            onChanged: (val) async {
              await ref
                  .read(userProfileProvider.notifier)
                  .setNotificationsEnabled(val);
              await syncNotificationTopics(
                enabled: val,
                exam: profile.exam,
                lang: profile.lang,
              );
            },
          ),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.appVersion),
            subtitle: const Text(AppConstants.appVersion),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(l10n.deleteMyData),
                  content: Text(l10n.deleteConfirm),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: Text(l10n.cancel),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text(l10n.delete),
                    ),
                  ],
                ),
              );
              if (ok != true) return;
              await ref.read(databaseProvider).clearAllData();
              await ref.read(userProfileProvider.notifier).resetAll();
              if (context.mounted) context.go('/onboarding');
            },
            child: Text(l10n.deleteMyData),
          ),
        ],
      ),
    );
  }
}
