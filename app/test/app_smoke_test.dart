import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shortlist/core/preferences.dart';
import 'package:shortlist/main.dart';

void main() {
  testWidgets('ShortlistApp boots to Onboarding with pre-filled invite code',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: const ShortlistApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Shortlist'), findsOneWidget);
    expect(find.text('SHORTLIST2026'), findsOneWidget);
    expect(find.text('Maharashtra'), findsOneWidget);
    expect(find.text('All India'), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
  });
}
