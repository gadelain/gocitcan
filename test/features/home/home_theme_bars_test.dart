import 'dart:convert';

import 'package:gocitcan/app.dart';
import 'package:gocitcan/core/data/question_repository.dart';
import 'package:gocitcan/core/models/question.dart';
import 'package:gocitcan/core/settings/settings_provider.dart';
import 'package:gocitcan/core/theme/app_theme.dart';
import 'package:gocitcan/core/widgets/erable_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<Question> _pool() => [
  for (var i = 1; i <= 4; i++)
    Question(
      id: i,
      type: QuestionType.trueFalse,
      theme: 'histoire',
      province: null,
      scope: Scope.national,
      questionFr: 'Question $i',
      questionEn: 'Question $i',
      optionsFr: const ['Vrai', 'Faux'],
      optionsEn: const ['True', 'False'],
      correctIndex: 0,
      explanationFr: 'Explication',
      explanationEn: 'Explanation',
      timeSensitive: false,
    ),
];

/// Accueil avec 2 questions d'histoire sur 4 maîtrisées (50 %).
Future<void> _pumpHome(
  WidgetTester tester, {
  bool animations = true,
  List<int> mastered = const [1, 2],
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({
    'settings_onboarding_completed': true,
    'settings_animations_enabled': animations,
    'progress_stats_v1': jsonEncode({
      for (final id in mastered)
        '$id': {
          'questionId': id,
          'seenCount': 1,
          'correctCount': 1,
          'lastCorrect': true,
        },
    }),
  });
  final prefs = await SharedPreferences.getInstance();
  final repo = QuestionRepository.fromQuestions(_pool());

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        questionRepositoryProvider.overrideWith((ref) async => repo),
      ],
      child: const CitizenshipApp(),
    ),
  );
}

void main() {
  testWidgets('theme bars fill up from 0 when home appears', (tester) async {
    await _pumpHome(tester);
    // Attend l'affichage des lignes de thème, sans terminer l'animation.
    for (var i = 0; i < 20 && find.text('Histoire').evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 1));
    }
    expect(find.text('Histoire'), findsOneWidget);

    // Le hero affiche aussi « 50 % » de maîtrise globale : on cible la ligne.
    Finder rowPercent(String text) => find.descendant(
      of: find.ancestor(of: find.text('Histoire'), matching: find.byType(Row)),
      matching: find.text(text),
    );
    expect(rowPercent('0 %'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(rowPercent('50 %'), findsOneWidget);
  });

  testWidgets('home no longer explains how the leaf fills up', (tester) async {
    await _pumpHome(tester);
    await tester.pumpAndSettle();
    expect(find.textContaining('La feuille se remplit'), findsNothing);
  });

  testWidgets('theme bar turns gold once it reaches 100 %', (tester) async {
    await _pumpHome(tester, mastered: const [1, 2, 3, 4]);
    await tester.pumpAndSettle();

    final bar = tester.widget<ChunkyProgressBar>(
      find.descendant(
        of: find.ancestor(
          of: find.text('Histoire'),
          matching: find.byType(Row),
        ),
        matching: find.byType(ChunkyProgressBar),
      ),
    );
    expect(bar.value, 1);
    expect(bar.color, kStreakGold);
  });
}
