import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/preferences.dart';
import '../../data/database.dart';
import '../../data/models.dart';

class GlimpsesScreen extends ConsumerStatefulWidget {
  const GlimpsesScreen({super.key});

  @override
  ConsumerState<GlimpsesScreen> createState() => _GlimpsesScreenState();
}

class _GlimpsesScreenState extends ConsumerState<GlimpsesScreen> {
  int _days = 1; // 1=Yesterday, 7=Last 7 days, 30=Last month
  List<NewsItemModel> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final lang = ref.read(userProfileProvider).lang;
    final rows = await ref.read(databaseProvider).getGlimpses(lang, _days);
    if (!mounted) return;
    setState(() {
      _items = rows;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text('Glimpses', style: theme.textTheme.titleLarge)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 1, label: Text('Yesterday')),
                ButtonSegment(value: 7, label: Text('7 Days')),
                ButtonSegment(value: 30, label: Text('Month')),
              ],
              selected: {_days},
              onSelectionChanged: (s) {
                setState(() => _days = s.first);
                _load();
              },
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _items.isEmpty
                    ? Center(
                        child: Text(
                          'No cached items in this range yet.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      )
                    : ListView.separated(
                        itemCount: _items.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, idx) {
                          final item = _items[idx];
                          return ListTile(
                            title: Text(item.title, style: theme.textTheme.titleMedium),
                            subtitle: Text(
                              '${item.paper} · ${item.subject}',
                              style: theme.textTheme.bodySmall,
                            ),
                            onTap: () => context.push('/detail/${item.id}'),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
