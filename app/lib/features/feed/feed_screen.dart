import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/ads_service.dart';
import '../../core/preferences.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import 'feed_provider.dart';

class FeedScreen extends ConsumerWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final profile = ref.watch(userProfileProvider);
    final feedAsync = ref.watch(feedProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.appTitle, style: theme.textTheme.titleLarge),
            Text(
              '${l10n.todayTitle} · ${profile.exam}',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: l10n.languageLabel,
            onSelected: (lang) =>
                ref.read(userProfileProvider.notifier).setLanguage(lang),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'en', child: Text('English')),
              PopupMenuItem(value: 'hi', child: Text('हिन्दी')),
              PopupMenuItem(value: 'mr', child: Text('मराठी')),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Text(
                profile.lang.toUpperCase(),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: l10n.settingsTitle,
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: feedAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => _ErrorState(
          message: l10n.errorFeed,
          retryLabel: l10n.retry,
          onRetry: () => ref.read(feedProvider.notifier).refresh(),
        ),
        data: (feed) {
          if (feed.error != null && feed.items.isEmpty) {
            return _ErrorState(
              message: l10n.errorFeed,
              retryLabel: l10n.retry,
              onRetry: () => ref.read(feedProvider.notifier).refresh(),
            );
          }

          if (feed.items.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => ref.read(feedProvider.notifier).refresh(),
              child: ListView(
                children: [
                  const SizedBox(height: 120),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(l10n.emptyFeed, textAlign: TextAlign.center),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => ref.read(feedProvider.notifier).refresh(),
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: [
                if (feed.isOffline)
                  Container(
                    width: double.infinity,
                    color: theme.colorScheme.primary.withValues(alpha: 0.12),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(l10n.offlineBanner,
                        style: theme.textTheme.bodySmall),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.readProgress(feed.readCount, feed.items.length),
                            style: theme.textTheme.labelMedium,
                          ),
                          SegmentedButton<String>(
                            showSelectedIcon: false,
                            style: const ButtonStyle(
                              visualDensity: VisualDensity.compact,
                            ),
                            segments: const [
                              ButtonSegment(
                                value: 'Maharashtra',
                                label: Text('Maharashtra'),
                              ),
                              ButtonSegment(
                                value: 'All India',
                                label: Text('All India'),
                              ),
                            ],
                            selected: {profile.newsState},
                            onSelectionChanged: (s) => ref
                                .read(userProfileProvider.notifier)
                                .setNewsState(s.first),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: feed.items.isEmpty
                            ? 0
                            : feed.readCount / feed.items.length,
                        minHeight: 4,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                // Lead story (Broadsheet Editorial)
                _LeadFeedItem(
                  item: feed.items.first,
                  onTap: () => context.push('/detail/${feed.items.first.id}'),
                ),
                const Divider(height: 1),
                // Remaining items
                for (final item in feed.items.skip(1)) ...[
                  _CompactFeedItem(
                    item: item,
                    onTap: () => context.push('/detail/${item.id}'),
                  ),
                  const Divider(height: 1),
                ],
                if (feed.allDone)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: theme.colorScheme.outline),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.doneForToday,
                              style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(l10n.doneForTodaySubtitle,
                              style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ),
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: FeedBannerAd(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LeadFeedItem extends StatelessWidget {
  final NewsItemModel item;
  final VoidCallback onTap;

  const _LeadFeedItem({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isMustRead = item.priority == 'must-read';

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.imageUrl != null && item.imageUrl!.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: CachedNetworkImage(
                    imageUrl: item.imageUrl!,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => _CategoryFallbackBanner(
                      subject: item.subject,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ] else ...[
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item.subject.toUpperCase(),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    Text(
                      item.sourceId.toUpperCase(),
                      style: theme.textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            _TagRow(item: item, mustReadLabel: l10n.mustRead, skimLabel: l10n.skim),
            const SizedBox(height: 6),
            Text(
              item.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: item.isRead
                    ? theme.textTheme.bodySmall?.color
                    : theme.textTheme.headlineSmall?.color,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              item.summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodySmall?.color,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${item.sourceId.toUpperCase()} · ${isMustRead ? l10n.mustRead : l10n.skim}',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactFeedItem extends StatelessWidget {
  final NewsItemModel item;
  final VoidCallback onTap;

  const _CompactFeedItem({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isMustRead = item.priority == 'must-read';

    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              width: isMustRead ? 4 : 0,
              color: isMustRead
                  ? theme.colorScheme.primary
                  : Colors.transparent,
            ),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _TagRow(
                    item: item,
                    mustReadLabel: l10n.mustRead,
                    skimLabel: l10n.skim,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: item.isRead
                          ? theme.textTheme.bodySmall?.color
                          : theme.textTheme.titleMedium?.color,
                    ),
                  ),
                ],
              ),
            ),
            if (item.isRead)
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 4),
                child: Icon(
                  Icons.check_circle_outline,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TagRow extends StatelessWidget {
  final NewsItemModel item;
  final String mustReadLabel;
  final String skimLabel;

  const _TagRow({
    required this.item,
    required this.mustReadLabel,
    required this.skimLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMustRead = item.priority == 'must-read';
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        Text(
          isMustRead ? mustReadLabel : skimLabel,
          style: theme.textTheme.labelMedium?.copyWith(
            color: isMustRead ? theme.colorScheme.primary : null,
          ),
        ),
        Text('· ${item.paper}', style: theme.textTheme.labelMedium),
        Text('· ${item.subject}', style: theme.textTheme.labelMedium),
        if (item.maharashtraFlag)
          Text(
            '· MH',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
      ],
    );
  }
}

class _CategoryFallbackBanner extends StatelessWidget {
  final String subject;

  const _CategoryFallbackBanner({required this.subject});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: theme.colorScheme.outline.withValues(alpha: 0.25),
      alignment: Alignment.center,
      child: Text(subject.toUpperCase(), style: theme.textTheme.labelMedium),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  const _ErrorState({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: Text(retryLabel)),
          ],
        ),
      ),
    );
  }
}
