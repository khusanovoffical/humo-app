import 'package:dio/dio.dart';
import '../../core/config/app_config.dart';

/// Idempotent batch sync of learner progress to the Vercel backend.
/// Voice recordings are NEVER included in sync payloads.
class SyncService {
  SyncService({Dio? dio})
      : _dio = dio ?? Dio(BaseOptions(baseUrl: AppConfig.backendBaseUrl));

  final Dio _dio;

  Future<bool> syncEvents({
    required String accessToken,
    required List<Map<String, dynamic>> events,
  }) async {
    if (events.isEmpty) return true;
    final resp = await _dio.post<Map<String, dynamic>>(
      '/v1/sync',
      data: {
        'app_version': AppConfig.appVersion,
        'events': events,
      },
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );
    return resp.statusCode == 200;
  }
}
