import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/glass/glass.dart';
import '../../../shared/widgets/skill_gym_screen.dart';
import '../data/speaking_methods.dart';
import '../domain/speaking_models.dart';

class SpeakingPracticeScreen extends StatefulWidget {
  const SpeakingPracticeScreen({
    super.key,
    required this.prompt,
    this.isOnline = false,
  });

  final SpeakingPrompt prompt;
  final bool isOnline;

  @override
  State<SpeakingPracticeScreen> createState() => _SpeakingPracticeScreenState();
}

class _SpeakingPracticeScreenState extends State<SpeakingPracticeScreen> {
  bool _recording = false;
  bool _hasLocalRecording = false;

  @override
  Widget build(BuildContext context) {
    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: GlassAppBar(
          title: 'Speaking ${widget.prompt.part.name.toUpperCase()}',
          actions: [
            IconButton(
              icon: const Icon(Icons.fitness_center_rounded),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SkillGymScreen(
                      title: 'Speaking Gym (30 Methods)',
                      methods: speakingMethods,
                      accentColor: AppColors.skillSpeaking,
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
            GlassCard(
              borderColor: AppColors.skillSpeaking.withValues(alpha: 0.45),
              child: Text(
                widget.isOnline
                    ? 'Online: AI speech feedback is available (audio is deleted from server after scoring).'
                    : 'Offline: recordings stay strictly on your device. Connect to internet for AI feedback.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.prompt.topic,
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 6),
                  Text(widget.prompt.question,
                      style: Theme.of(context).textTheme.titleMedium),
                  if (widget.prompt.cueBullets.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    ...widget.prompt.cueBullets.map((b) => Text('• $b')),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                children: [
                  if (widget.prompt.part == SpeakingPart.part2)
                    Text(
                      'Part 2 Timer: 1 min prep • 2 min speaking',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  const SizedBox(height: 12),
                  IconButton.filled(
                    iconSize: 36,
                    style: IconButton.styleFrom(
                      backgroundColor: _recording
                          ? AppColors.errorRed
                          : AppColors.skillSpeaking,
                    ),
                    icon: Icon(_recording ? Icons.stop_rounded : Icons.mic_rounded),
                    onPressed: () {
                      setState(() {
                        if (_recording) {
                          _recording = false;
                          _hasLocalRecording = true;
                        } else {
                          _recording = true;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _recording
                        ? 'Recording locally...'
                        : (_hasLocalRecording
                            ? 'Saved locally on device'
                            : 'Tap mic to record'),
                    style: Theme.of(context).textTheme.bodySmall,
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
