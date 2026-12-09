import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/band_estimator.dart';
import '../../../shared/glass/glass.dart';
import '../../daily_plan/domain/daily_plan_engine.dart';
import '../../downloads/presentation/library_screen.dart';
import '../../progress/presentation/data_sent_screen.dart';
import '../../vocabulary/presentation/vocabulary_home_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.reduceEffects,
    required this.onReduceEffectsChanged,
    required this.reduceMotion,
    required this.onReduceMotionChanged,
    required this.kidsSkin,
    required this.onKidsSkinChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final bool reduceEffects;
  final ValueChanged<bool> onReduceEffectsChanged;
  final bool reduceMotion;
  final ValueChanged<bool> onReduceMotionChanged;
  final bool kidsSkin;
  final ValueChanged<bool> onKidsSkinChanged;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  int _planMinutes = 30;
  final _planEngine = const DailyPlanEngine();

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomeTab(context),
      _buildDailyPlanTab(context),
      const LibraryScreen(),
      _buildProgressTab(context),
      _buildSettingsTab(context),
    ];

    return GlassBackground(
      reduceEffects: widget.reduceEffects,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: pages[_tab],
        bottomNavigationBar: GlassBottomBar(
          currentIndex: _tab,
          onTap: (i) => setState(() => _tab = i),
          items: const [
            GlassBottomBarItem(icon: Icons.home_rounded, label: 'Home'),
            GlassBottomBarItem(icon: Icons.today_rounded, label: 'Plan'),
            GlassBottomBarItem(icon: Icons.download_rounded, label: 'Library'),
            GlassBottomBarItem(icon: Icons.insights_rounded, label: 'Progress'),
            GlassBottomBarItem(icon: Icons.settings_rounded, label: 'Settings'),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeTab(BuildContext context) {
    final overall = BandEstimator.overallBand(
      reading: 6.5,
      listening: 6.5,
      writing: 6.0,
      speaking: 6.0,
    );
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Humo English',
                        style: Theme.of(context).textTheme.displaySmall),
                    Text('Target: IELTS Academic Band 9.0',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              GlassProgressRing(
                progress: overall / 9.0,
                centerLabel: overall.toStringAsFixed(1),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GlassCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => VocabularyHomeScreen(kidsSkin: widget.kidsSkin),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.menu_book_rounded,
                    color: AppColors.skillVocabulary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('Vocabulary & 30 Methods',
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyPlanTab(BuildContext context) {
    final tasks = _planEngine.generate(
      diagnostic: const SkillDiagnostic(
        readingBand: 6.5,
        listeningBand: 6.5,
        writingBand: 6.0,
        speakingBand: 6.5,
      ),
      totalMinutes: _planMinutes,
      dayIndex: 1,
    );
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Text('Daily Band 9 Plan',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [20, 30, 45, 60].map((m) {
              return GlassChip(
                label: '$m min',
                selected: _planMinutes == m,
                onTap: () => setState(() => _planMinutes = m),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          ...tasks.map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GlassCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(t.title,
                            style: Theme.of(context).textTheme.bodyLarge),
                      ),
                      Text('${t.minutes}m',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildProgressTab(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Text('Progress & Transparency',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          GlassCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const DataSentScreen()),
            ),
            child: Row(
              children: [
                const Icon(Icons.shield_outlined, color: AppColors.successGreen),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('View "Data Sent to Admin"',
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTab(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Text('Settings', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: ThemeMode.values.map((m) {
              return GlassChip(
                label: m.name.toUpperCase(),
                selected: widget.themeMode == m,
                onTap: () => widget.onThemeModeChanged(m),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          GlassToggle(
            label: 'Reduce glass effects',
            value: widget.reduceEffects,
            onChanged: widget.onReduceEffectsChanged,
          ),
          const SizedBox(height: 8),
          GlassToggle(
            label: 'Reduce motion',
            value: widget.reduceMotion,
            onChanged: widget.onReduceMotionChanged,
          ),
          const SizedBox(height: 8),
          GlassToggle(
            label: 'Kids-friendly vocabulary skin',
            value: widget.kidsSkin,
            onChanged: widget.onKidsSkinChanged,
          ),
          const SizedBox(height: 12),
          GlassButton(
            label: 'Open Design Gallery',
            variant: GlassButtonVariant.ghost,
            onPressed: () => context.push('/debug/gallery'),
          ),
        ],
      ),
    );
  }
}
