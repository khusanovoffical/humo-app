import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../../features/speaking/domain/speaking_models.dart';
import '../../features/writing/domain/writing_models.dart';

/// Client for online AI evaluation of Writing and Speaking.
/// Server keys stay on Vercel; audio is processed transiently and deleted.
class AiEvaluationClient {
  AiEvaluationClient({Dio? dio})
      : _dio = dio ?? Dio(BaseOptions(baseUrl: AppConfig.backendBaseUrl));

  final Dio _dio;

  Future<WritingEvaluationResult> evaluateWriting({
    required String accessToken,
    required String taskId,
    required String taskType,
    required String prompt,
    required String essayText,
  }) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/v1/writing/evaluate',
      data: {
        'task_id': taskId,
        'task_type': taskType,
        'prompt': prompt,
        'essay_text': essayText,
      },
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );
    return WritingEvaluationResult.fromJson(resp.data!);
  }

  Future<SpeakingEvaluationResult> evaluateSpeaking({
    required String accessToken,
    required String promptId,
    required String question,
    required String audioFilePath,
  }) async {
    final form = FormData.fromMap({
      'prompt_id': promptId,
      'question': question,
      'audio': await MultipartFile.fromFile(audioFilePath),
    });
    final resp = await _dio.post<Map<String, dynamic>>(
      '/v1/speaking/evaluate',
      data: form,
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );
    return SpeakingEvaluationResult.fromJson(resp.data!);
  }
}
