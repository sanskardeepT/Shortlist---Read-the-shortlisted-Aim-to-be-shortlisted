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
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/api/feed',
      queryParameters: {'exam': exam, 'lang': lang},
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
}

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());
