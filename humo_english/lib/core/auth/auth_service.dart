import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/app_config.dart';

class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.telegramId,
    required this.displayName,
    required this.lastValidatedAt,
    required this.offlineGraceDays,
  });

  final String accessToken;
  final String refreshToken;
  final String telegramId;
  final String displayName;
  final DateTime lastValidatedAt;
  final int offlineGraceDays;

  bool isWithinGracePeriod(DateTime now) {
    return now.difference(lastValidatedAt).inDays <= offlineGraceDays;
  }

  Map<String, dynamic> toJson() => {
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'telegramId': telegramId,
        'displayName': displayName,
        'lastValidatedAt': lastValidatedAt.toIso8601String(),
        'offlineGraceDays': offlineGraceDays,
      };

  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
        accessToken: json['accessToken'] as String,
        refreshToken: json['refreshToken'] as String,
        telegramId: json['telegramId'] as String,
        displayName: json['displayName'] as String? ?? 'Learner',
        lastValidatedAt: DateTime.parse(json['lastValidatedAt'] as String),
        offlineGraceDays: json['offlineGraceDays'] as int? ??
            AppConfig.defaultOfflineGraceDays,
      );
}

/// Manages Telegram-linked authentication, secure token storage,
/// offline grace period, and graceful sign-out.
class AuthService {
  AuthService({
    FlutterSecureStorage? storage,
    Dio? dio,
  })  : _storage = storage ?? const FlutterSecureStorage(),
        _dio = dio ?? Dio(BaseOptions(baseUrl: AppConfig.backendBaseUrl));

  static const _sessionKey = 'humo_auth_session_v1';
  final FlutterSecureStorage _storage;
  final Dio _dio;

  Future<AuthSession?> loadSession() async {
    final raw = await _storage.read(key: _sessionKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return AuthSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// Step 1: Request a one-time login token and return the Telegram deep link.
  Future<({String token, Uri telegramUrl})> startTelegramLogin() async {
    final resp = await _dio.post<Map<String, dynamic>>('/v1/auth/start');
    final token = resp.data?['token'] as String? ?? '';
    final url = Uri.parse(
      'https://t.me/${AppConfig.telegramBotUsername}?start=$token',
    );
    return (token: token, telegramUrl: url);
  }

  /// Step 2: Poll/exchange the confirmed one-time token for JWT + refresh token.
  Future<AuthSession?> pollTelegramLogin(String token) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/v1/auth/exchange',
      data: {'token': token},
    );
    final data = resp.data;
    if (data == null || data['status'] != 'confirmed') return null;

    final session = AuthSession(
      accessToken: data['accessToken'] as String,
      refreshToken: data['refreshToken'] as String,
      telegramId: data['telegramId'].toString(),
      displayName: data['displayName'] as String? ?? 'Learner',
      lastValidatedAt: DateTime.now().toUtc(),
      offlineGraceDays: data['offlineGraceDays'] as int? ??
          AppConfig.defaultOfflineGraceDays,
    );
    await _storage.write(key: _sessionKey, value: jsonEncode(session.toJson()));
    return session;
  }

  /// Signs out cleanly without deleting downloaded offline packs.
  Future<void> signOut() async {
    final session = await loadSession();
    if (session != null) {
      try {
        await _dio.post<void>(
          '/v1/auth/logout',
          options: Options(
            headers: {'Authorization': 'Bearer ${session.accessToken}'},
          ),
        );
      } catch (_) {
        // Offline sign-out still clears local tokens safely.
      }
    }
    await _storage.delete(key: _sessionKey);
  }
}
