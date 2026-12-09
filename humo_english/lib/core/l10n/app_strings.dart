import 'package:flutter/material.dart';

/// Bilingual (Uzbek & English) string lookup.
/// Works immediately offline and in tests without waiting for gen-l10n.
class AppStrings {
  AppStrings(this.locale);

  final Locale locale;

  bool get isUzbek => locale.languageCode == 'uz';

  String tr(String en, String uz) => isUzbek ? uz : en;

  String get appTitle => 'Humo English';
  String get tagline => tr(
        'Your path to IELTS Academic Band 9',
        'IELTS Academic 9.0 ball sari aniq yo\'l',
      );

  // Navigation
  String get navHome => tr('Home', 'Bosh sahifa');
  String get navPlan => tr('Daily Plan', 'Kunlik reja');
  String get navDownloads => tr('Library', 'Kutubxona');
  String get navProgress => tr('Progress', 'Natijalar');
  String get navSettings => tr('Settings', 'Sozlamalar');

  // Skills
  String get reading => tr('Reading', 'Reading (O\'qish)');
  String get listening => tr('Listening', 'Listening (Tinglash)');
  String get writing => tr('Writing', 'Writing (Yozish)');
  String get speaking => tr('Speaking', 'Speaking (Gapirish)');
  String get vocabulary => tr('Vocabulary', 'Lug\'at');
  String get translation => tr('Translation', 'Tarjima');

  // Common states
  String get loading => tr('Loading...', 'Yuklanmoqda...');
  String get offlineBanner => tr(
        'Offline mode — downloaded packs work normally.',
        'Oflayn rejim — yuklangan paketlar to\'liq ishlaydi.',
      );
  String get retry => tr('Retry', 'Qayta urinish');
  String get download => tr('Download', 'Yuklab olish');
  String get update => tr('Update', 'Yangilash');
  String get downloaded => tr('Downloaded', 'Yuklangan');
  String get pause => tr('Pause', 'To\'xtatish');
  String get resume => tr('Resume', 'Davom ettirish');
  String get cancel => tr('Cancel', 'Bekor qilish');
}
