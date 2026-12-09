import 'dart:io';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:humo_english/features/downloads/data/download_manager.dart';
import 'package:humo_english/features/downloads/domain/content_pack.dart';
import 'package:path/path.dart' as p;

class _FakeStorageChecker implements StorageChecker {
  _FakeStorageChecker(this.bytes);
  final int bytes;

  @override
  Future<int> availableBytes(String directoryPath) async => bytes;
}

void main() {
  late Directory tempDir;
  late HttpServer server;
  late Uint8List payload;
  late String validSha;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('humo_dl_test_');
    payload = Uint8List.fromList(List.generate(4096, (i) => i % 251));
    validSha = sha256.convert(payload).toString();
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  });

  tearDown(() async {
    await server.close(force: true);
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('resumes interrupted download via HTTP Range and verifies sha256',
      () async {
    server.listen((req) async {
      final range = req.headers.value('range');
      if (range != null && range.startsWith('bytes=')) {
        final start = int.parse(range.replaceAll('bytes=', '').split('-').first);
        req.response.statusCode = HttpStatus.partialContent;
        req.response.headers.set('content-range', 'bytes $start-${payload.length - 1}/${payload.length}');
        req.response.add(payload.sublist(start));
      } else {
        req.response.statusCode = HttpStatus.ok;
        req.response.add(payload);
      }
      await req.response.close();
    });

    // Simulate a previous 1024-byte .part file left after app restart
    final partFile = File(p.join(tempDir.path, 'pack-1.part'));
    await partFile.writeAsBytes(payload.sublist(0, 1024));

    final manager = DownloadManager(packsDir: tempDir);
    final pack = ContentPack(
      id: 'pack-1',
      skill: 'reading',
      method: 1,
      title: 'Skimming Pack',
      version: '1.0.0',
      sizeBytes: payload.length,
      sha256: validSha,
      url: 'http://${server.address.host}:${server.port}/pack-1.zip',
    );

    final installed = await manager.downloadPack(pack);
    expect(await installed.exists(), isTrue);
    expect(await installed.readAsBytes(), equals(payload));
    expect(await partFile.exists(), isFalse);
  });

  test('deletes corrupt download on sha256 mismatch', () async {
    server.listen((req) async {
      req.response.statusCode = HttpStatus.ok;
      req.response.add(payload);
      await req.response.close();
    });

    final manager = DownloadManager(packsDir: tempDir);
    final pack = ContentPack(
      id: 'pack-bad',
      skill: 'listening',
      title: 'Bad Checksum Pack',
      version: '1.0.0',
      sizeBytes: payload.length,
      sha256: '0000000000000000000000000000000000000000000000000000000000000000',
      url: 'http://${server.address.host}:${server.port}/bad.zip',
    );

    await expectLater(
      manager.downloadPack(pack, maxRetries: 1),
      throwsA(isA<DownloadException>()),
    );
    expect(File(p.join(tempDir.path, 'pack-bad.part')).existsSync(), isFalse);
  });

  test('rejects download when disk space is insufficient', () async {
    final manager = DownloadManager(
      packsDir: tempDir,
      storageChecker: _FakeStorageChecker(100),
    );
    final pack = ContentPack(
      id: 'pack-big',
      skill: 'vocabulary',
      title: 'Large Pack',
      version: '1.0.0',
      sizeBytes: 5000,
      sha256: validSha,
      url: 'http://127.0.0.1:1/unused.zip',
    );

    await expectLater(
      manager.downloadPack(pack),
      throwsA(isA<DownloadException>()),
    );
  });
}
