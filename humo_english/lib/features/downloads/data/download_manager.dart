import 'dart:async';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import '../domain/content_pack.dart';

/// Abstracts free disk space checks so tests can simulate low storage.
abstract class StorageChecker {
  Future<int> availableBytes(String directoryPath);
}

class DefaultStorageChecker implements StorageChecker {
  @override
  Future<int> availableBytes(String directoryPath) async {
    // Platform-specific disk space checks can be wired via MethodChannel on Android;
    // returns generous fallback on desktop/test environments.
    return 1024 * 1024 * 1024;
  }
}

class DownloadException implements Exception {
  DownloadException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Resumable, SHA-256 verified pack downloader using HTTP Range requests.
class DownloadManager {
  DownloadManager({
    required this.packsDir,
    Dio? dio,
    StorageChecker? storageChecker,
  })  : _dio = dio ?? Dio(),
        _storageChecker = storageChecker ?? DefaultStorageChecker();

  final Directory packsDir;
  final Dio _dio;
  final StorageChecker _storageChecker;

  final Map<String, CancelToken> _activeTokens = {};
  final Map<String, bool> _pausedFlags = {};

  Future<File> downloadPack(
    ContentPack pack, {
    void Function(DownloadProgress progress)? onProgress,
    int maxRetries = 3,
  }) async {
    await packsDir.create(recursive: true);

    final freeBytes = await _storageChecker.availableBytes(packsDir.path);
    // Require pack size + 10% headroom
    if (freeBytes < (pack.sizeBytes * 1.1).ceil()) {
      throw DownloadException(
        'Insufficient storage space: need ${pack.sizeBytes} bytes, have $freeBytes bytes.',
      );
    }

    final partFile = File(p.join(packsDir.path, '${pack.id}.part'));
    final finalFile = File(p.join(packsDir.path, '${pack.id}.zip'));
    _pausedFlags[pack.id] = false;

    var attempt = 0;
    while (true) {
      attempt++;
      final cancelToken = CancelToken();
      _activeTokens[pack.id] = cancelToken;

      try {
        final existingBytes =
            await partFile.exists() ? await partFile.length() : 0;

        final response = await _dio.get<ResponseBody>(
          pack.url,
          cancelToken: cancelToken,
          options: Options(
            responseType: ResponseType.stream,
            headers: existingBytes > 0
                ? {'Range': 'bytes=$existingBytes-'}
                : null,
            validateStatus: (status) =>
                status != null && (status == 200 || status == 206),
          ),
        );

        final isPartial = response.statusCode == 206;
        var downloaded = isPartial ? existingBytes : 0;
        final sink = partFile.openWrite(
          mode: isPartial ? FileMode.append : FileMode.write,
        );

        final startedAt = DateTime.now();
        try {
          await for (final chunk in response.data!.stream) {
            if (_pausedFlags[pack.id] == true) {
              await sink.flush();
              await sink.close();
              onProgress?.call(DownloadProgress(
                packId: pack.id,
                downloadedBytes: downloaded,
                totalBytes: pack.sizeBytes,
                bytesPerSecond: 0,
                state: PackDownloadState.paused,
              ));
              throw DownloadException('Paused by user');
            }
            sink.add(chunk);
            downloaded += chunk.length;
            final elapsedSec =
                DateTime.now().difference(startedAt).inMilliseconds / 1000.0;
            final speed = elapsedSec > 0 ? downloaded / elapsedSec : 0.0;

            onProgress?.call(DownloadProgress(
              packId: pack.id,
              downloadedBytes: downloaded,
              totalBytes: pack.sizeBytes,
              bytesPerSecond: speed,
              state: PackDownloadState.downloading,
            ));
          }
          await sink.flush();
        } finally {
          await sink.close();
        }

        // Verify SHA-256 checksum before installing
        final digest = await sha256.bind(partFile.openRead()).first;
        if (digest.toString().toLowerCase() != pack.sha256.toLowerCase()) {
          if (await partFile.exists()) {
            await partFile.delete();
          }
          throw DownloadException(
            'Checksum mismatch for ${pack.id}: expected ${pack.sha256}, got $digest',
          );
        }

        // Atomic install: replace final file without touching user progress DB
        if (await finalFile.exists()) {
          await finalFile.delete();
        }
        await partFile.rename(finalFile.path);

        onProgress?.call(DownloadProgress(
          packId: pack.id,
          downloadedBytes: pack.sizeBytes,
          totalBytes: pack.sizeBytes,
          bytesPerSecond: 0,
          state: PackDownloadState.downloaded,
        ));
        return finalFile;
      } on DioException catch (e) {
        final code = e.response?.statusCode;
        if (e.type == DioExceptionType.cancel) {
          rethrow;
        }
        if (attempt >= maxRetries) {
          throw DownloadException(
            'Download failed after $attempt attempts (HTTP $code): ${e.message}',
          );
        }
        // Handle GitHub rate limiting (403/429) or transient drop with backoff
        final backoffSec = (code == 403 || code == 429) ? attempt * 5 : attempt;
        await Future<void>.delayed(Duration(milliseconds: backoffSec * 200));
      } finally {
        _activeTokens.remove(pack.id);
      }
    }
  }

  void pause(String packId) {
    _pausedFlags[packId] = true;
    _activeTokens[packId]?.cancel('paused');
  }

  Future<void> cancel(String packId) async {
    _activeTokens[packId]?.cancel('cancelled');
    final partFile = File(p.join(packsDir.path, '$packId.part'));
    if (await partFile.exists()) {
      await partFile.delete();
    }
  }

  Future<void> deleteInstalledPack(String packId) async {
    final finalFile = File(p.join(packsDir.path, '$packId.zip'));
    if (await finalFile.exists()) {
      await finalFile.delete();
    }
  }
}
