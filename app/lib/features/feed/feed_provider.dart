import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ads_service.dart';
import '../../core/preferences.dart';
import '../../data/api_client.dart';
import '../../data/database.dart';
import '../../data/models.dart';

class FeedState {
  final List<NewsItemModel> items;
  final bool isOffline;
  final bool isLoading;
  final String? error;

  const FeedState({
    this.items = const [],
    this.isOffline = false,
    this.isLoading = false,
    this.error,
  });

  int get readCount => items.where((e) => e.isRead).length;
  bool get allDone => items.isNotEmpty && readCount == items.length;
}

class FeedNotifier extends AsyncNotifier<FeedState> {
  @override
  Future<FeedState> build() async {
    final profile = ref.watch(userProfileProvider);
    return _load(profile.exam, profile.lang, profile.newsState);
  }

  Future<FeedState> _load(String exam, String lang, String newsState) async {
    final db = ref.read(databaseProvider);
    final api = ref.read(apiClientProvider);

    try {
      final remote =
          await api.fetchFeed(exam: exam, lang: lang, state: newsState);
      await db.upsertFeedItems(remote, lang);
      final cached = await db.getCachedFeed(lang);
      return FeedState(
        items: sortFeedItems(cached, exam, userState: newsState),
        isOffline: false,
      );
    } catch (e) {
      final cached = await db.getCachedFeed(lang);
      if (cached.isNotEmpty) {
        return FeedState(
          items: sortFeedItems(cached, exam, userState: newsState),
          isOffline: true,
        );
      }
      return FeedState(error: e.toString(), isOffline: true);
    }
  }

  Future<void> refresh() async {
    final profile = ref.read(userProfileProvider);
    state = const AsyncLoading();
    state = AsyncData(
      await _load(profile.exam, profile.lang, profile.newsState),
    );
  }

  Future<void> markAsRead(NewsItemModel item) async {
    final db = ref.read(databaseProvider);
    await db.markItemRead(item.id, item);
    final current = state.valueOrNull;
    if (current == null) return;
    final updated = current.items
        .map((e) => e.id == item.id ? e.copyWith(isRead: true) : e)
        .toList();
    final nextState = FeedState(items: updated, isOffline: current.isOffline);
    state = AsyncData(nextState);
    if (nextState.allDone) {
      await AdsService.showPostSessionInterstitialOncePerDay(
        ref.read(sharedPrefsProvider),
      );
    }
  }
}

final feedProvider =
    AsyncNotifierProvider<FeedNotifier, FeedState>(FeedNotifier.new);
