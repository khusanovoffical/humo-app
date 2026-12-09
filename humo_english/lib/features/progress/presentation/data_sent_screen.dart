import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/glass/glass.dart';

/// Transparency page showing exactly what data is synced to the admin backend.
class DataSentScreen extends StatelessWidget {
  const DataSentScreen({
    super.key,
    this.pendingEventsCount = 0,
    this.lastSyncedAt,
  });

  final int pendingEventsCount;
  final DateTime? lastSyncedAt;

  @override
  Widget build(BuildContext context) {
    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const GlassAppBar(title: 'Data Sent & Privacy'),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GlassCard(
              borderColor: AppColors.successGreen.withValues(alpha: 0.45),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Voice Recordings: NEVER Sent',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    'All Speaking practice recordings stay strictly on your phone unless you explicitly submit one for transient AI scoring (deleted right after processing).',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Synced to Admin Panel (when online)',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  const Text('• Practice attempts & accuracy scores'),
                  const Text('• Scores per IELTS criterion & band estimate'),
                  const Text('• Time spent, streaks, & daily plan completion'),
                  const Text('• Downloaded pack IDs & app version'),
                  const Text('• Written essays/answers (for AI check & progress)'),
                  const SizedBox(height: 12),
                  Text(
                    'Pending sync queue: $pendingEventsCount events'
                    '${lastSyncedAt != null ? ' • Last sync: $lastSyncedAt' : ''}',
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
