import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/glass/glass.dart';
import '../../../shared/widgets/skill_gym_screen.dart';
import '../data/translation_methods.dart';
import '../domain/translation_models.dart';

class TranslationPracticeScreen extends StatefulWidget {
  const TranslationPracticeScreen({super.key, required this.item});

  final TranslationItem item;

  @override
  State<TranslationPracticeScreen> createState() =>
      _TranslationPracticeScreenState();
}

class _TranslationPracticeScreenState extends State<TranslationPracticeScreen> {
  final _controller = TextEditingController();
  TranslationPracticeMode _mode = TranslationPracticeMode.typing;
  TranslationScoreResult? _result;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _check() {
    setState(() {
      _result = TranslationSelfScorer.score(
        _controller.text,
        widget.item.keyPhrases,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: GlassAppBar(
          title: 'Translation',
          actions: [
            IconButton(
              icon: const Icon(Icons.fitness_center_rounded),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SkillGymScreen(
                      title: 'Translation Gym (30 Methods)',
                      methods: translationMethods,
                      accentColor: AppColors.skillTranslation,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: TranslationPracticeMode.values.map((m) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GlassChip(
                      label: m.name,
                      selected: m == _mode,
                      accentColor: AppColors.skillTranslation,
                      onTap: () => setState(() => _mode = m),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${widget.item.grammarFocus} • Band ${widget.item.bandLevel}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Text(widget.item.sourceText,
                      style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            ),
            const SizedBox(height: 14),
            GlassTextField(
              controller: _controller,
              hintText: 'Write your translation...',
              maxLines: 3,
            ),
            const SizedBox(height: 14),
            GlassButton(
              label: 'Check Offline',
              fullWidth: true,
              onPressed: _check,
            ),
            if (_result != null) ...[
              const SizedBox(height: 16),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Key-phrase coverage: ${(_result!.coverage * 100).round()}%',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Models: ${widget.item.acceptableModels.join(" / ")}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.item.explanationUz,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
