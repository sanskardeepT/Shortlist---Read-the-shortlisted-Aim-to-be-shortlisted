import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import 'models.dart';

class ApiClient {
  final Dio _dio;

  ApiClient()
      : _dio = Dio(
          BaseOptions(
            baseUrl: AppConstants.apiBaseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 15),
          ),
        );

  Future<bool> verifyInviteCode(String code) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/api/verify-invite',
      data: {'code': code.trim().toUpperCase()},
    );
    return res.data?['valid'] == true;
  }

  Future<List<NewsItemModel>> fetchFeed({
    required String exam,
    required String lang,
    String state = 'Maharashtra',
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/api/feed',
      queryParameters: {'exam': exam, 'lang': lang, 'state': state},
    );
    final rawList = (res.data?['items'] as List?) ?? const [];
    return rawList
        .map((e) => NewsItemModel.fromApi(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> reportMistake({
    required String newsId,
    required String deviceId,
    required String reason,
  }) async {
    await _dio.post<void>(
      '/api/report',
      data: {'news_id': newsId, 'device_id': deviceId, 'reason': reason},
    );
  }

  Future<({bool ok, String? reply, String? fallbackReason})> discussNews({
    required String inviteCode,
    required String deviceId,
    required String newsId,
    required String lang,
    required UserProfile profile,
    required List<Map<String, String>> history,
    required String message,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/api/discuss',
        data: {
          'invite_code': inviteCode,
          'device_id': deviceId,
          'news_id': newsId,
          'lang': lang,
          'profile': {
            'exam': profile.exam,
            'home_district': profile.homeDistrict,
            'degree': profile.degree,
            'hobby': profile.hobby,
          },
          'history': history.length > 6
              ? history.sublist(history.length - 6)
              : history,
          'message': message,
        },
      );
      final data = res.data ?? {};
      if (data['ok'] == true && data['reply'] is String) {
        return (ok: true, reply: data['reply'] as String, fallbackReason: null);
      }
      return (
        ok: false,
        reply: null,
        fallbackReason: (data['reason'] ?? 'AI unavailable') as String,
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      final reason = data is Map ? data['reason']?.toString() : null;
      return (
        ok: false,
        reply: null,
        fallbackReason: reason ?? 'Offline or AI quota reached',
      );
    }
  }
}

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());
