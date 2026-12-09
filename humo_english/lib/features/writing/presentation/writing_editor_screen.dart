import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/glass/glass.dart';
import '../../../shared/widgets/skill_gym_screen.dart';
import '../data/writing_methods.dart';
import '../domain/writing_models.dart';

class WritingEditorScreen extends StatefulWidget {
  const WritingEditorScreen({
    super.key,
    required this.task,
    this.isOnline = false,
    this.onSubmitOnline,
    this.onQueueOffline,
  });

  final WritingTask task;
  final bool isOnline;
  final ValueChanged<String>? onSubmitOnline;
  final ValueChanged<String>? onQueueOffline;

  @override
  State<WritingEditorScreen> createState() => _WritingEditorScreenState();
}

class _WritingEditorScreenState extends State<WritingEditorScreen> {
  final _controller = TextEditingController();
  int _wordCount = 0;
  bool _showChecklist = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _updateWords(String text) {
    final words = text.trim().isEmpty
        ? 0
        : text.trim().split(RegExp(r'\s+')).length;
    setState(() => _wordCount = words);
  }

  @override
  Widget build(BuildContext context) {
    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: GlassAppBar(
          title: widget.task.isTask1 ? 'Writing Task 1' : 'Writing Task 2',
          actions: [
            IconButton(
              icon: const Icon(Icons.fitness_center_rounded),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SkillGymScreen(
                      title: 'Writing Gym (30 Methods)',
                      methods: writingMethods,
                      accentColor: AppColors.skillWriting,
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
            if (!widget.isOnline)
              GlassCard(
                borderColor: AppColors.warmStreak.withValues(alpha: 0.5),
                child: Text(
                  'Offline: you can write, check models & rubric offline. AI evaluation will run when online.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Target: ${widget.task.minimumWords}+ words • ${widget.task.recommendedMinutes} min',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Text(widget.task.prompt,
                      style: Theme.of(context).textTheme.bodyLarge),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GlassTextField(
              controller: _controller,
              hintText: 'Write your IELTS response here...',
              maxLines: 10,
              onChanged: _updateWords,
            ),
            const SizedBox(height: 8),
            Text(
              'Words: $_wordCount / ${widget.task.minimumWords}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            GlassToggle(
              label: '4-Criteria Self-Assessment Checklist',
              value: _showChecklist,
              onChanged: (v) => setState(() => _showChecklist = v),
            ),
            if (_showChecklist) ...[
              const SizedBox(height: 8),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('• Task Achievement / Response: all parts addressed'),
                    Text('• Coherence & Cohesion: clear paragraphing & overview'),
                    Text('• Lexical Resource: Band 8-9 collocations, no repetition'),
                    Text('• Grammatical Range & Accuracy: complex clauses, articles'),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            GlassButton(
              label: widget.isOnline
                  ? 'Submit for AI Evaluation'
                  : 'Save Draft (Check When Online)',
              fullWidth: true,
              onPressed: () {
                if (widget.isOnline) {
                  widget.onSubmitOnline?.call(_controller.text);
                } else {
                  widget.onQueueOffline?.call(_controller.text);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
