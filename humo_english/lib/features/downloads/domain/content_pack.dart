enum PackDownloadState {
  notDownloaded,
  updateAvailable,
  downloaded,
  downloading,
  paused,
  failed,
}

class ContentPack {
  const ContentPack({
    required this.id,
    required this.skill,
    this.method,
    required this.title,
    required this.version,
    required this.sizeBytes,
    required this.sha256,
    required this.url,
    this.minAppVersion = '1.0.0',
    this.dependsOn = const [],
    this.changelog = '',
    this.isNew = false,
  });

  final String id;
  final String skill; // reading, listening, vocabulary, writing, speaking, translation
  final int? method; // 1..30 or null for general pack
  final String title;
  final String version;
  final int sizeBytes;
  final String sha256;
  final String url;
  final String minAppVersion;
  final List<String> dependsOn;
  final String changelog;
  final bool isNew;

  factory ContentPack.fromJson(Map<String, dynamic> json) {
    return ContentPack(
      id: json['id'] as String,
      skill: json['skill'] as String,
      method: json['method'] as int?,
      title: json['title'] as String,
      version: json['version'] as String,
      sizeBytes: (json['size_bytes'] as num).toInt(),
      sha256: json['sha256'] as String,
      url: json['url'] as String,
      minAppVersion: json['min_app_version'] as String? ?? '1.0.0',
      dependsOn: (json['depends_on'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      changelog: json['changelog'] as String? ?? '',
      isNew: json['is_new'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'skill': skill,
        'method': method,
        'title': title,
        'version': version,
        'size_bytes': sizeBytes,
        'sha256': sha256,
        'url': url,
        'min_app_version': minAppVersion,
        'depends_on': dependsOn,
        'changelog': changelog,
      };
}

class ContentManifest {
  const ContentManifest({
    required this.manifestVersion,
    required this.updatedAt,
    required this.packs,
  });

  final int manifestVersion;
  final DateTime updatedAt;
  final List<ContentPack> packs;

  factory ContentManifest.fromJson(Map<String, dynamic> json) {
    final rawPacks = json['packs'] as List<dynamic>? ?? [];
    return ContentManifest(
      manifestVersion: (json['manifest_version'] as num?)?.toInt() ?? 1,
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? '') ??
          DateTime.now().toUtc(),
      packs: rawPacks
          .map((e) => ContentPack.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class DownloadProgress {
  const DownloadProgress({
    required this.packId,
    required this.downloadedBytes,
    required this.totalBytes,
    required this.bytesPerSecond,
    required this.state,
    this.errorMessage,
  });

  final String packId;
  final int downloadedBytes;
  final int totalBytes;
  final double bytesPerSecond;
  final PackDownloadState state;
  final String? errorMessage;

  double get fraction =>
      totalBytes > 0 ? (downloadedBytes / totalBytes).clamp(0.0, 1.0) : 0.0;

  int get percentage => (fraction * 100).round();

  Duration? get eta {
    if (bytesPerSecond <= 0 || totalBytes <= downloadedBytes) return null;
    final remaining = totalBytes - downloadedBytes;
    return Duration(seconds: (remaining / bytesPerSecond).ceil());
  }
}
