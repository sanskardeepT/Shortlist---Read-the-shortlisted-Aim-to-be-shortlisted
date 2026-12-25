import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/database.dart';
import 'srs.dart';

class RevisionScreen extends ConsumerStatefulWidget {
  const RevisionScreen({super.key});

  @override
  ConsumerState<RevisionScreen> createState() => _RevisionScreenState();
}

class _RevisionScreenState extends ConsumerState<RevisionScreen> {
  List<SrsCardState> _queue = [];
  bool _loading = true;
  int _selectedConfidence = 2; // 1=Guessing, 2=Somewhat, 3=Sure
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final cards = await ref.read(databaseProvider).getDueRevisionCards();
    if (!mounted) return;
    setState(() {
      _queue = cards;
      _loading = false;
      _revealed = false;
      _selectedConfidence = 2;
    });
  }

  Future<void> _grade(bool isCorrect) async {
    if (_queue.isEmpty) return;
    final card = _queue.first;
    final next = scheduleNextReview(
      currentIntervalDays: card.intervalDays,
      confidence: _selectedConfidence,
      isCorrect: isCorrect,
    );

    await ref.read(databaseProvider).updateRevisionCard(
          newsId: card.newsId,
          questionIndex: card.questionIndex,
          nextIntervalDays: next.nextIntervalDays,
          nextDueAt: next.nextDueAt,
          confidence: next.storedConfidence,
        );

    if (!mounted) return;
    setState(() {
      _queue = _queue.sublist(1);
      _revealed = false;
      _selectedConfidence = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Revision', style: theme.textTheme.titleLarge),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _queue.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'No cards due right now.\nRead news items and mark them read to build your revision deck.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_queue.length} due · Day ${_queue.first.intervalDays} interval',
                        style: theme.textTheme.labelMedium,
                      ),
                      if (_queue.first.confidence == 4) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Previously missed when confident — prioritized',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          border: Border.all(color: theme.colorScheme.outline),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _queue.first.question,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (!_revealed) ...[
                        Text('How sure are you?',
                            style: theme.textTheme.labelMedium),
                        const SizedBox(height: 8),
                        SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(value: 1, label: Text('Guessing')),
                            ButtonSegment(value: 2, label: Text('Somewhat')),
                            ButtonSegment(value: 3, label: Text('Sure')),
                          ],
                          selected: {_selectedConfidence},
                          onSelectionChanged: (s) =>
                              setState(() => _selectedConfidence = s.first),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: () => setState(() => _revealed = true),
                            child: const Text('Show Answer'),
                          ),
                        ),
                      ] else ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: theme.colorScheme.outline),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_queue.first.answer,
                                  style: theme.textTheme.bodyLarge),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () =>
                                    context.push('/detail/${_queue.first.newsId}'),
                                child: const Text('Open Original News'),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Text('Did you get it right?',
                            style: theme.textTheme.labelMedium),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _grade(false),
                                child: const Text('Wrong'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FilledButton(
                                onPressed: () => _grade(true),
                                child: const Text('Right'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
    );
  }
}
