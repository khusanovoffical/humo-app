import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/glass/glass.dart';
import '../../../shared/widgets/skill_gym_screen.dart';
import '../data/listening_methods.dart';
import '../domain/listening_models.dart';

/// Custom IELTS Listening player supporting speed 0.75x-1.25x, A-B loop,
/// exam mode (single-play), karaoke transcript reveal, and Listening Gym.
class ListeningPlayerScreen extends StatefulWidget {
  const ListeningPlayerScreen({
    super.key,
    required this.track,
    this.examMode = false,
  });

  final ListeningTrack track;
  final bool examMode;

  @override
  State<ListeningPlayerScreen> createState() => _ListeningPlayerScreenState();
}

class _ListeningPlayerScreenState extends State<ListeningPlayerScreen> {
  bool _isPlaying = false;
  double _speed = 1.0;
  int _positionMs = 0;
  int? _loopA;
  int? _loopB;
  bool _submitted = false;
  final Map<String, String> _answers = {};

  void _seekRelative(int deltaMs) {
    if (widget.examMode) return;
    setState(() {
      _positionMs = (_positionMs + deltaMs).clamp(0, 1800000);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: GlassAppBar(
          title: widget.track.title,
          actions: [
            IconButton(
              icon: const Icon(Icons.fitness_center_rounded),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SkillGymScreen(
                      title: 'Listening Gym (30 Methods)',
                      methods: listeningMethods,
                      accentColor: AppColors.skillListening,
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
              child: Column(
                children: [
                  Text(
                    '${widget.track.part.name.toUpperCase()} • ${widget.track.accent.name.toUpperCase()}'
                    '${widget.examMode ? ' • EXAM MODE' : ''}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (!widget.examMode)
                        IconButton(
                          icon: const Icon(Icons.replay_5_rounded),
                          onPressed: () => _seekRelative(-5000),
                        ),
                      IconButton.filled(
                        iconSize: 32,
                        icon: Icon(_isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded),
                        onPressed: () =>
                            setState(() => _isPlaying = !_isPlaying),
                      ),
                      if (!widget.examMode)
                        IconButton(
                          icon: const Icon(Icons.forward_10_rounded),
                          onPressed: () => _seekRelative(10000),
                        ),
                    ],
                  ),
                  if (!widget.examMode) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final s in [0.75, 1.0, 1.15, 1.25])
                          GlassChip(
                            label: '${s}x',
                            selected: _speed == s,
                            accentColor: AppColors.skillListening,
                            onTap: () => setState(() => _speed = s),
                          ),
                        GlassChip(
                          label: _loopA == null
                              ? 'Set A'
                              : (_loopB == null ? 'Set B' : 'Clear A-B'),
                          selected: _loopA != null,
                          accentColor: AppColors.skillListening,
                          onTap: () => setState(() {
                            if (_loopA == null) {
                              _loopA = _positionMs;
                            } else if (_loopB == null) {
                              _loopB = _positionMs + 5000;
                            } else {
                              _loopA = null;
                              _loopB = null;
                            }
                          }),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            ...widget.track.questions.map((q) {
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
                          children: q.options.map((opt) {
                            return GlassChip(
                              label: opt,
                              selected: _answers[q.id] == opt,
                              accentColor: AppColors.skillListening,
                              onTap: _submitted
                                  ? null
                                  : () => setState(() => _answers[q.id] = opt),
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
                        if (!widget.examMode)
                          TextButton(
                            onPressed: () =>
                                setState(() => _positionMs = q.answerTimestampMs),
                            child: const Text('Jump to answer'),
                          ),
                      ],
                    ],
                  ),
                ),
              );
            }),
            if (_submitted) ...[
              const SizedBox(height: 8),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Transcript',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    ...widget.track.segments.map((seg) {
                      final active = _positionMs >= seg.startMs &&
                          _positionMs <= seg.endMs;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          '${seg.speaker}: ${seg.text}',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: active
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                color: active ? AppColors.skillListening : null,
                              ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ] else
              GlassButton(
                label: 'Submit & Reveal Transcript',
                fullWidth: true,
                onPressed: () => setState(() => _submitted = true),
              ),
          ],
        ),
      ),
    );
  }
}
