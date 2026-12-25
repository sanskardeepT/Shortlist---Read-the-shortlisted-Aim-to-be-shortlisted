import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/preferences.dart';
import '../../data/api_client.dart';
import '../../data/database.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../feed/feed_provider.dart';

class _ChatMessage {
  final bool isUser;
  final String text;

  const _ChatMessage({required this.isUser, required this.text});
}

class DiscussScreen extends ConsumerStatefulWidget {
  final String newsId;

  const DiscussScreen({super.key, required this.newsId});

  @override
  ConsumerState<DiscussScreen> createState() => _DiscussScreenState();
}

class _DiscussScreenState extends ConsumerState<DiscussScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<_ChatMessage> _messages = [];

  NewsItemModel? _item;
  bool _loading = true;
  bool _sending = false;
  bool _showFallback = false;
  String? _fallbackReason;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final lang = ref.read(userProfileProvider).lang;
    final fromFeed = ref
        .read(feedProvider)
        .valueOrNull
        ?.items
        .where((e) => e.id == widget.newsId)
        .firstOrNull;
    final item =
        fromFeed ?? await ref.read(databaseProvider).getCachedItem(widget.newsId, lang);

    if (!mounted) return;
    setState(() {
      _item = item;
      _loading = false;
      if (item != null && item.interviewQuestions.isNotEmpty) {
        _messages.add(
          _ChatMessage(isUser: false, text: item.interviewQuestions.first.q),
        );
      }
    });
  }

  Future<void> _send() async {
    final text = _inputCtrl.text.trim();
    final item = _item;
    if (text.isEmpty || item == null || _sending) return;

    final profile = ref.read(userProfileProvider);
    final history = _messages
        .map((m) => {'role': m.isUser ? 'user' : 'model', 'text': m.text})
        .toList();

    setState(() {
      _messages.add(_ChatMessage(isUser: true, text: text));
      _inputCtrl.clear();
      _sending = true;
    });

    final res = await ref.read(apiClientProvider).discussNews(
          inviteCode: profile.inviteCode,
          deviceId: profile.deviceId,
          newsId: item.id,
          lang: profile.lang,
          profile: profile,
          history: history,
          message: text,
        );

    if (!mounted) return;
    setState(() {
      _sending = false;
      if (res.ok && res.reply != null) {
        _messages.add(_ChatMessage(isUser: false, text: res.reply!));
      } else {
        _showFallback = true;
        _fallbackReason = res.fallbackReason;
      }
    });

    Future.delayed(const Duration(milliseconds: 50), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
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
        title: Text(l10n.discussWithAi, style: theme.textTheme.titleMedium),
        actions: [
          TextButton(
            onPressed: () => setState(() => _showFallback = !_showFallback),
            child: Text(_showFallback ? 'Chat' : 'Model Q&A'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: theme.colorScheme.outline)),
              ),
              child: Text(
                '${item.title}\n${AppConstants.fallbackPrivacyNote}',
                style: theme.textTheme.bodySmall,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (_showFallback)
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (_fallbackReason != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          'Showing model interview questions (${_fallbackReason!}).',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    for (var i = 0; i < item.interviewQuestions.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Q${i + 1}. ${item.interviewQuestions[i].q}',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            for (final pt in item.interviewQuestions[i].points)
                              Padding(
                                padding: const EdgeInsets.only(left: 8, bottom: 4),
                                child: Text('• $pt', style: theme.textTheme.bodyMedium),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              )
            else ...[
              Expanded(
                child: ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.all(16),
                  itemCount: _messages.length + (_sending ? 1 : 0),
                  itemBuilder: (context, idx) {
                    if (idx == _messages.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: LinearProgressIndicator(),
                      );
                    }
                    final m = _messages[idx];
                    return Align(
                      alignment:
                          m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.82,
                        ),
                        decoration: BoxDecoration(
                          color: m.isUser
                              ? theme.colorScheme.primary.withValues(alpha: 0.12)
                              : theme.colorScheme.surface,
                          border: Border.all(color: theme.colorScheme.outline),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(m.text, style: theme.textTheme.bodyMedium),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: theme.colorScheme.outline)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _inputCtrl,
                        minLines: 1,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'Write your answer (no personal info)...',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: _sending ? null : _send,
                      icon: const Icon(Icons.send),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
