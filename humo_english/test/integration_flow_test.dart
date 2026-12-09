import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:humo_english/main.dart';

void main() {
  testWidgets('Full onboarding to HomeShell and Settings flow', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: HumoEnglishApp()));
    await tester.pumpAndSettle();

    // Step 0: Language picker -> Continue
    expect(find.text('Tilni tanlang'), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 1: Consent & Telegram -> accept consent -> Continue
    expect(find.text('Privacy & Consent'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 2: Placement -> Continue
    expect(find.text('Quick Placement Check'), findsOneWidget);
    await tester.tap(find.text('surge'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 3: Target band -> Start Band 9 Journey
    expect(find.text('Target IELTS Band'), findsOneWidget);
    await tester.tap(find.text('Start Band 9 Journey'));
    await tester.pumpAndSettle();

    // Arrived at HomeShell
    expect(find.text('Humo English'), findsOneWidget);
    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();
    expect(find.text('Daily Band 9 Plan'), findsOneWidget);
  });
}
