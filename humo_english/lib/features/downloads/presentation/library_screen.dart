import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/glass/glass.dart';
import '../domain/content_pack.dart';

/// Content Library & Download Manager UI for all 6 IELTS skills + 30 methods each.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({
    super.key,
    this.packs = const [],
    this.progressMap = const {},
    this.onDownloadPack,
    this.onPausePack,
    this.onCancelPack,
    this.onDownloadAllForSkill,
    this.onDeletePack,
  });

  final List<ContentPack> packs;
  final Map<String, DownloadProgress> progressMap;
  final ValueChanged<ContentPack>? onDownloadPack;
  final ValueChanged<String>? onPausePack;
  final ValueChanged<String>? onCancelPack;
  final ValueChanged<String>? onDownloadAllForSkill;
  final ValueChanged<String>? onDeletePack;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  static const _skills = [
    'reading',
    'listening',
    'vocabulary',
    'writing',
    'speaking',
    'translation',
  ];
  String _selectedSkill = 'reading';

  String _formatMb(int bytes) =>
      '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.packs
        .where((p) => p.skill == _selectedSkill)
        .toList(growable: false);

    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const GlassAppBar(title: 'Content Library'),
        body: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: _skills.map((skill) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GlassChip(
                      label: skill[0].toUpperCase() + skill.substring(1),
                      selected: skill == _selectedSkill,
                      onTap: () => setState(() => _selectedSkill = skill),
                    ),
                  );
                }).toList(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${filtered.length} packs available offline after download',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  GlassButton(
                    label: 'Download all',
                    variant: GlassButtonVariant.secondary,
                    onPressed: () =>
                        widget.onDownloadAllForSkill?.call(_selectedSkill),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final pack = filtered[index];
                  final prog = widget.progressMap[pack.id];
                  final state = prog?.state ?? PackDownloadState.notDownloaded;

                  return GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                pack.method != null
                                    ? 'Method ${pack.method}: ${pack.title}'
                                    : pack.title,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            if (pack.isNew)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.successGreen
                                      .withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  'NEW',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.successGreen,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'v${pack.version} • ${_formatMb(pack.sizeBytes)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        if (prog != null &&
                            (state == PackDownloadState.downloading ||
                                state == PackDownloadState.paused)) ...[
                          const SizedBox(height: 10),
                          LinearProgressIndicator(
                            value: prog.fraction,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${_formatMb(prog.downloadedBytes)} / ${_formatMb(prog.totalBytes)} (${prog.percentage}%)'
                            '${prog.eta != null ? ' • ${prog.eta!.inSeconds}s left' : ''}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (state == PackDownloadState.downloading) ...[
                              GlassButton(
                                label: 'Pause',
                                variant: GlassButtonVariant.secondary,
                                onPressed: () =>
                                    widget.onPausePack?.call(pack.id),
                              ),
                              const SizedBox(width: 8),
                              GlassButton(
                                label: 'Cancel',
                                variant: GlassButtonVariant.ghost,
                                onPressed: () =>
                                    widget.onCancelPack?.call(pack.id),
                              ),
                            ] else if (state == PackDownloadState.paused) ...[
                              GlassButton(
                                label: 'Resume (${prog?.percentage ?? 0}%)',
                                onPressed: () =>
                                    widget.onDownloadPack?.call(pack),
                              ),
                            ] else if (state == PackDownloadState.downloaded) ...[
                              GlassButton(
                                label: 'Delete',
                                variant: GlassButtonVariant.ghost,
                                onPressed: () =>
                                    widget.onDeletePack?.call(pack.id),
                              ),
                            ] else ...[
                              GlassButton(
                                label: state == PackDownloadState.updateAvailable
                                    ? 'Update'
                                    : 'Download',
                                onPressed: () =>
                                    widget.onDownloadPack?.call(pack),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
