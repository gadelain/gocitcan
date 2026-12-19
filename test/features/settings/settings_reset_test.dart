import 'dart:convert';

import 'package:gocitcan/core/progress/progress_models.dart';
import 'package:gocitcan/core/progress/progress_provider.dart';
import 'package:gocitcan/core/settings/settings_provider.dart';
import 'package:gocitcan/core/theme/app_theme.dart';
import 'package:gocitcan/features/settings/settings_screen.dart';
import 'package:gocitcan/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('settings offers the progress reset with a confirmation dialog', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'progress_stats_v1': jsonEncode({
        '1': const QuestionStat(
          questionId: 1,
          seenCount: 2,
          correctCount: 1,
          lastCorrect: true,
        ).toJson(),
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('fr'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(container.read(progressProvider).stats, isNotEmpty);

    final resetTile = find.text('Réinitialiser la progression');
    await tester.ensureVisible(resetTile);
    await tester.pumpAndSettle();
    await tester.tap(resetTile);
    await tester.pumpAndSettle();

    // Cancelling keeps the progress.
    expect(find.text('Réinitialiser la progression ?'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(container.read(progressProvider).stats, isNotEmpty);

    // Confirming clears it.
    await tester.tap(resetTile);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Réinitialiser'));
    await tester.pumpAndSettle();

    expect(container.read(progressProvider).stats, isEmpty);
    expect(find.text('Progression réinitialisée.'), findsOneWidget);
  });
}
