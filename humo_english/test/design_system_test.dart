import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:humo_english/core/theme/app_theme.dart';
import 'package:humo_english/features/profile_settings/component_gallery_screen.dart';

void main() {
  testWidgets('ComponentGalleryScreen renders in Light and Dark themes',
      (tester) async {
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const ComponentGalleryScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Design System Gallery'), findsOneWidget);
      expect(find.text('Primary Action'), findsOneWidget);
      expect(find.text('7.5'), findsOneWidget);
    }
  });
}
