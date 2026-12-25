import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/preferences.dart';
import '../../data/api_client.dart';
import '../../data/database.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../feed/feed_provider.dart';

class DetailScreen extends ConsumerStatefulWidget {
  final String newsId;

  const DetailScreen({super.key, required this.newsId});

  @override
  ConsumerState<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends ConsumerState<DetailScreen> {
  NewsItemModel? _item;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadItem();
  }

  Future<void> _loadItem() async {
    final lang = ref.read(userProfileProvider).lang;
    final feedState = ref.read(feedProvider).valueOrNull ??
        await ref.read(feedProvider.future).catchError((_) => const FeedState());
    final fromFeed =
        feedState.items.where((e) => e.id == widget.newsId).firstOrNull;
    final item =
        fromFeed ?? await ref.read(databaseProvider).getCachedItem(widget.newsId, lang);
    if (!mounted) return;
    setState(() {
      _item = item;
      _loading = false;
    });
  }

  Future<void> _reportMistake(NewsItemModel item) async {
    final l10n = AppLocalizations.of(context)!;
    final ctrl = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.reportMistake),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'What is inaccurate?',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Submit'),
          ),
        ],
      ),
    );

    if (reason == null || reason.isEmpty || !mounted) return;
    try {
      await ref.read(apiClientProvider).reportMistake(
            newsId: item.id,
            deviceId: ref.read(userProfileProvider).deviceId,
            reason: reason,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.reportSent)));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final item = _item;
    if (item == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Item not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${item.paper} · ${item.subject}',
            style: theme.textTheme.labelMedium),
        actions: [
          IconButton(
            icon: const Icon(Icons.flag_outlined),
            tooltip: l10n.reportMistake,
            onPressed: () => _reportMistake(item),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.imageUrl != null && item.imageUrl!.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: CachedNetworkImage(
                      imageUrl: item.imageUrl!,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                if (item.imageCredit != null && item.imageCredit!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Credit: ${item.imageCredit}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                const SizedBox(height: 12),
              ],
              if (item.isCorrection)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '${l10n.correctionBadge}: ${item.correctionNote ?? ''}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              Text(item.title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 10),
              Text(item.summary, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.06),
                  border: Border(
                    left: BorderSide(
                      width: 4,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(8),
                    bottomRight: Radius.circular(8),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.whyItMatters.toUpperCase(),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(item.whyItMatters, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  Chip(label: Text(item.exam)),
                  Chip(label: Text(item.paper)),
                  Chip(label: Text(item.questionType)),
                  if (item.maharashtraFlag) const Chip(label: Text('Maharashtra')),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: () {
                      final uri = Uri.tryParse(item.sourceUrl);
                      if (uri != null) {
                        launchUrl(uri, mode: LaunchMode.externalApplication);
                      }
                    },
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: Text(l10n.sourceLink),
                  ),
                  const Spacer(),
                  OutlinedButton(
                    onPressed: item.isRead
                        ? null
                        : () async {
                            await ref.read(feedProvider.notifier).markAsRead(item);
                            if (mounted) {
                              setState(() => _item = item.copyWith(isRead: true));
                            }
                          },
                    child: Text(item.isRead ? l10n.alreadyRead : l10n.markAsRead),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => context.push('/discuss/${item.id}'),
                  child: Text(l10n.discussWithAi),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
