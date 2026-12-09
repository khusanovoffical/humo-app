import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/glass/glass.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onCompleted,
    this.onLanguageChanged,
  });

  final void Function({
    required String languageCode,
    required double targetBand,
    required double placementBand,
  }) onCompleted;
  final ValueChanged<String>? onLanguageChanged;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  String _lang = 'uz';
  bool _consentAccepted = false;
  bool _telegramLinked = false;
  double _targetBand = 8.0;
  int _placementScore = 0;

  @override
  Widget build(BuildContext context) {
    final isUz = _lang == 'uz';
    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const GlassAppBar(title: 'Humo English'),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: GlassCard(
                  child: _buildStep(context, isUz),
                ),
              ),
              const SizedBox(height: 14),
              GlassButton(
                label: _step < 3
                    ? (isUz ? 'Davom etish' : 'Continue')
                    : (isUz ? 'Boshlash (Band 9 sari)' : 'Start Band 9 Journey'),
                fullWidth: true,
                onPressed: (_step == 1 && !_consentAccepted)
                    ? null
                    : () {
                        if (_step < 3) {
                          setState(() => _step++);
                        } else {
                          widget.onCompleted(
                            languageCode: _lang,
                            targetBand: _targetBand,
                            placementBand: 5.5 + (_placementScore * 0.5),
                          );
                        }
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(BuildContext context, bool isUz) {
    switch (_step) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isUz ? 'Tilni tanlang' : 'Choose your language',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              children: [
                GlassChip(
                  label: "O'zbekcha",
                  selected: _lang == 'uz',
                  onTap: () {
                    setState(() => _lang = 'uz');
                    widget.onLanguageChanged?.call('uz');
                  },
                ),
                GlassChip(
                  label: 'English',
                  selected: _lang == 'en',
                  onTap: () {
                    setState(() => _lang = 'en');
                    widget.onLanguageChanged?.call('en');
                  },
                ),
              ],
            ),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isUz ? 'Maxfiylik va rozilik' : 'Privacy & Consent',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text(
              isUz
                  ? 'Natijalar, faollik va yozma matnlar o\'qituvchi/admin paneliga yuboriladi. Ovozli yozuvlaringiz esa qurilmangizda qoladi.'
                  : 'Results, activity, and written texts are synced to the admin panel. Your voice recordings stay on your device.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            GlassToggle(
              label: isUz ? 'Roziman' : 'I accept',
              value: _consentAccepted,
              onChanged: (v) => setState(() => _consentAccepted = v),
            ),
            const SizedBox(height: 12),
            GlassButton(
              label: _telegramLinked
                  ? (isUz ? 'Telegram ulandi ✓' : 'Telegram Linked ✓')
                  : (isUz ? 'Telegram orqali kirish' : 'Continue with Telegram'),
              variant: GlassButtonVariant.secondary,
              onPressed: () => setState(() => _telegramLinked = true),
            ),
          ],
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isUz ? 'Tezkor daraja testi' : 'Quick Placement Check',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Text(
              'Choose the Band 8-9 academic synonym for "increase rapidly":',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['go up', 'surge', 'make big'].map((opt) {
                return GlassChip(
                  label: opt,
                  selected: _placementScore > 0 && opt == 'surge',
                  accentColor: AppColors.successGreen,
                  onTap: () => setState(() => _placementScore = opt == 'surge' ? 2 : 0),
                );
              }).toList(),
            ),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isUz ? 'Maqsadli IELTS balli' : 'Target IELTS Band',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Center(
              child: GlassProgressRing(
                progress: _targetBand / 9.0,
                centerLabel: _targetBand.toStringAsFixed(1),
                color: AppColors.primaryBlue,
              ),
            ),
            const SizedBox(height: 12),
            GlassSlider(
              value: _targetBand,
              min: 6.5,
              max: 9.0,
              divisions: 5,
              label: _targetBand.toStringAsFixed(1),
              onChanged: (v) => setState(() => _targetBand = v),
            ),
          ],
        );
    }
  }
}
