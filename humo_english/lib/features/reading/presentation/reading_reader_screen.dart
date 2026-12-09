import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/glass/glass.dart';
import '../../../shared/widgets/skill_gym_screen.dart';
import '../data/reading_methods.dart';
import '../domain/reading_models.dart';

/// Split-view Academic Reading screen with tap-to-highlight, font scaling,
/// locate-in-text after submission, and Reading Gym access.
class ReadingReaderScreen extends StatefulWidget {
  const ReadingReaderScreen({
    super.key,
    required this.passage,
    this.onWordTap,
    this.onSubmitted,
  });

  final ReadingPassage passage;
  final ValueChanged<String>? onWordTap;
  final ValueChanged<int>? onSubmitted;

  @override
  State<ReadingReaderScreen> createState() => _ReadingReaderScreenState();
}

class _ReadingReaderScreenState extends State<ReadingReaderScreen> {
  double _fontSize = 16;
  bool _submitted = false;
  int? _locatedParagraph;
  final Set<int> _highlightedParagraphs = {};
  final Map<String, String> _answers = {};

  void _submit() {
    var correct = 0;
    for (final q in widget.passage.questions) {
      final userAns = (_answers[q.id] ?? '').trim().toLowerCase();
      if (userAns == q.correctAnswer.trim().toLowerCase()) {
        correct++;
      }
    }
    setState(() => _submitted = true);
    widget.onSubmitted?.call(correct);
  }

  @override
  Widget build(BuildContext context) {
    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: GlassAppBar(
          title: widget.passage.title,
          actions: [
            IconButton(
              icon: const Icon(Icons.text_fields_rounded),
              onPressed: () => setState(() {
                _fontSize = _fontSize >= 20 ? 14 : _fontSize + 2;
              }),
            ),
            IconButton(
              icon: const Icon(Icons.fitness_center_rounded),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SkillGymScreen(
                      title: 'Reading Gym (30 Methods)',
                      methods: readingMethods,
                      accentColor: AppColors.skillReading,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              flex: 5,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: widget.passage.paragraphs.length,
                itemBuilder: (context, idx) {
                  final text = widget.passage.paragraphs[idx];
                  final isLocated = _locatedParagraph == idx;
                  final isHighlighted = _highlightedParagraphs.contains(idx);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GlassCard(
                      borderColor: isLocated
                          ? AppColors.successGreen
                          : (isHighlighted ? AppColors.primaryBlue : null),
                      onTap: () {
                        setState(() {
                          if (!isHighlighted) {
                            _highlightedParagraphs.add(idx);
                          } else {
                            _highlightedParagraphs.remove(idx);
                          }
                        });
                      },
                      child: Text(
                        text,
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(fontSize: _fontSize),
                      ),
                    ),
                  );
                },
              ),
            ),
            Expanded(
              flex: 4,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  ...widget.passage.questions.map((q) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(q.prompt,
                                style: Theme.of(context).textTheme.bodyLarge),
                            const SizedBox(height: 8),
                            if (q.options.isNotEmpty)
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: q.options.map((opt) {
                                  return GlassChip(
                                    label: opt,
                                    selected: _answers[q.id] == opt,
                                    onTap: _submitted
                                        ? null
                                        : () => setState(
                                            () => _answers[q.id] = opt),
                                  );
                                }).toList(),
                              ),
                            if (_submitted) ...[
                              const SizedBox(height: 8),
                              Text(
                                'Answer: ${q.correctAnswer} — ${q.explanation}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: AppColors.successGreen),
                              ),
                              if (q.evidenceParagraphIndex != null)
                                TextButton(
                                  onPressed: () => setState(() =>
                                      _locatedParagraph =
                                          q.evidenceParagraphIndex),
                                  child: const Text('Locate in text'),
                                ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
                  if (!_submitted)
                    GlassButton(
                      label: 'Submit Answers',
                      fullWidth: true,
                      onPressed: _submit,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
