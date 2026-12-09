import 'package:flutter/material.dart';
import '../../features/downloads/domain/content_pack.dart';
import '../glass/glass.dart';

class SkillMethod {
  const SkillMethod({
    required this.number,
    required this.skill,
    required this.titleEn,
    required this.titleUz,
    required this.descriptionEn,
    required this.descriptionUz,
    this.isPriority = false,
  });

  final int number;
  final String skill;
  final String titleEn;
  final String titleUz;
  final String descriptionEn;
  final String descriptionUz;
  final bool isPriority;

  String get packId =>
      '$skill-method-${number.toString().padLeft(2, '0')}';
}

/// Reusable "Gym" screen for all 30 methods of a skill.
/// Each method has its own explanation, drill launcher, and individual Download/Resume button.
class SkillGymScreen extends StatelessWidget {
  const SkillGymScreen({
    super.key,
    required this.title,
    required this.methods,
    required this.accentColor,
    this.isUzbek = false,
    this.progressMap = const {},
    this.onDownloadMethod,
    this.onPauseMethod,
    this.onStartDrill,
  });

  final String title;
  final List<SkillMethod> methods;
  final Color accentColor;
  final bool isUzbek;
  final Map<String, DownloadProgress> progressMap;
  final ValueChanged<SkillMethod>? onDownloadMethod;
  final ValueChanged<SkillMethod>? onPauseMethod;
  final ValueChanged<SkillMethod>? onStartDrill;

  @override
  Widget build(BuildContext context) {
    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: GlassAppBar(title: title),
        body: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          itemCount: methods.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final method = methods[index];
            final prog = progressMap[method.packId];
            final state = prog?.state ?? PackDownloadState.notDownloaded;

            return GlassCard(
              borderColor: method.isPriority
                  ? accentColor.withValues(alpha: 0.45)
                  : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '#${method.number}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: accentColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          isUzbek ? method.titleUz : method.titleEn,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isUzbek ? method.descriptionUz : method.descriptionEn,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (prog != null &&
                      (state == PackDownloadState.downloading ||
                          state == PackDownloadState.paused)) ...[
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: prog.fraction),
                    const SizedBox(height: 4),
                    Text(
                      '${prog.percentage}%',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (state == PackDownloadState.downloaded)
                        GlassButton(
                          label: isUzbek ? 'Mashq qilish' : 'Practice Drill',
                          onPressed: () => onStartDrill?.call(method),
                        )
                      else if (state == PackDownloadState.downloading)
                        GlassButton(
                          label: isUzbek ? 'To\'xtatish' : 'Pause',
                          variant: GlassButtonVariant.secondary,
                          onPressed: () => onPauseMethod?.call(method),
                        )
                      else
                        GlassButton(
                          label: state == PackDownloadState.paused
                              ? (isUzbek
                                  ? 'Davom (${prog?.percentage ?? 0}%)'
                                  : 'Resume (${prog?.percentage ?? 0}%)')
                              : (isUzbek ? 'Yuklab olish' : 'Download Pack'),
                          variant: GlassButtonVariant.secondary,
                          onPressed: () => onDownloadMethod?.call(method),
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
