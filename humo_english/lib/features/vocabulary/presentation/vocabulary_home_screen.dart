import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/glass/glass.dart';
import '../../../shared/widgets/skill_gym_screen.dart';
import '../data/vocab_methods.dart';

class VocabularyHomeScreen extends StatefulWidget {
  const VocabularyHomeScreen({
    super.key,
    this.dueCount = 18,
    this.newCount = 10,
    this.masteredCount = 240,
    this.weakCount = 7,
    this.kidsSkin = false,
    this.onStartSession,
  });

  final int dueCount;
  final int newCount;
  final int masteredCount;
  final int weakCount;
  final bool kidsSkin;
  final ValueChanged<int>? onStartSession;

  @override
  State<VocabularyHomeScreen> createState() => _VocabularyHomeScreenState();
}

class _VocabularyHomeScreenState extends State<VocabularyHomeScreen> {
  int _sessionMinutes = 5;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const GlassAppBar(title: 'Vocabulary'),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            GlassTextField(
              controller: _searchController,
              hintText: 'Offline search (EN / UZ)...',
              prefixIcon: Icons.search,
            ),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.kidsSkin ? 'Fun Daily Words' : 'Today\'s SRS Queue',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _StatPill(label: 'Due', value: '${widget.dueCount}', color: AppColors.primaryBlue),
                      _StatPill(label: 'New', value: '${widget.newCount}', color: AppColors.skillVocabulary),
                      _StatPill(label: 'Mastered', value: '${widget.masteredCount}', color: AppColors.successGreen),
                      _StatPill(label: 'Hard', value: '${widget.weakCount}', color: AppColors.warmStreak),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    children: [3, 5, 10].map((m) {
                      return GlassChip(
                        label: '$m min',
                        selected: _sessionMinutes == m,
                        accentColor: AppColors.skillVocabulary,
                        onTap: () => setState(() => _sessionMinutes = m),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  GlassButton(
                    label: 'Start $_sessionMinutes-min Session',
                    fullWidth: true,
                    onPressed: () => widget.onStartSession?.call(_sessionMinutes),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SkillGymScreen(
                      title: 'Vocabulary Gym (30 Methods)',
                      methods: vocabularyMethods,
                      accentColor: AppColors.skillVocabulary,
                    ),
                  ),
                );
              },
              child: Row(
                children: [
                  const Icon(Icons.fitness_center_rounded,
                      color: AppColors.skillVocabulary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Vocabulary Gym (30 Methods)',
                            style: Theme.of(context).textTheme.titleMedium),
                        Text(
                          'Each method has its own drill & offline pack.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(color: color, fontWeight: FontWeight.w700),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
