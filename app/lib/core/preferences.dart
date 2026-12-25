import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models.dart';

final sharedPrefsProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Must be overridden in main()');
});

class UserProfileNotifier extends Notifier<UserProfile> {
  @override
  UserProfile build() {
    final prefs = ref.watch(sharedPrefsProvider);
    var deviceId = prefs.getString('device_id') ?? '';
    if (deviceId.isEmpty) {
      deviceId = 'dev_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(9999)}';
      prefs.setString('device_id', deviceId);
    }
    return UserProfile(
      onboarded: prefs.getBool('onboarded') ?? false,
      inviteCode: prefs.getString('invite_code') ?? '',
      exam: prefs.getString('exam') ?? 'UPSC',
      lang: prefs.getString('lang') ?? 'en',
      newsState: prefs.getString('news_state') ?? 'Maharashtra',
      homeDistrict: prefs.getString('home_district') ?? '',
      degree: prefs.getString('degree') ?? '',
      hobby: prefs.getString('hobby') ?? '',
      notificationsEnabled: prefs.getBool('notifications_enabled') ?? true,
      deviceId: deviceId,
    );
  }

  Future<void> saveOnboarding({
    required String inviteCode,
    required String exam,
    required String lang,
    String newsState = 'Maharashtra',
    String homeDistrict = '',
    String degree = '',
    String hobby = '',
  }) async {
    final prefs = ref.read(sharedPrefsProvider);
    await prefs.setBool('onboarded', true);
    await prefs.setString('invite_code', inviteCode.trim().toUpperCase());
    await prefs.setString('exam', exam);
    await prefs.setString('lang', lang);
    await prefs.setString('news_state', newsState);
    await prefs.setString('home_district', homeDistrict.trim());
    await prefs.setString('degree', degree.trim());
    await prefs.setString('hobby', hobby.trim());

    state = state.copyWith(
      onboarded: true,
      inviteCode: inviteCode.trim().toUpperCase(),
      exam: exam,
      lang: lang,
      newsState: newsState,
      homeDistrict: homeDistrict.trim(),
      degree: degree.trim(),
      hobby: hobby.trim(),
    );
  }

  Future<void> setNewsState(String newsState) async {
    await ref.read(sharedPrefsProvider).setString('news_state', newsState);
    state = state.copyWith(newsState: newsState);
  }

  Future<void> setExam(String exam) async {
    await ref.read(sharedPrefsProvider).setString('exam', exam);
    state = state.copyWith(exam: exam);
  }

  Future<void> setLanguage(String lang) async {
    await ref.read(sharedPrefsProvider).setString('lang', lang);
    state = state.copyWith(lang: lang);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    await ref.read(sharedPrefsProvider).setBool('notifications_enabled', enabled);
    state = state.copyWith(notificationsEnabled: enabled);
  }

  Future<void> resetAll() async {
    final prefs = ref.read(sharedPrefsProvider);
    await prefs.clear();
    state = const UserProfile();
  }
}

final userProfileProvider =
    NotifierProvider<UserProfileNotifier, UserProfile>(UserProfileNotifier.new);
