import 'package:gocitcan/app.dart';
import 'package:gocitcan/core/data/question_repository.dart';
import 'package:gocitcan/core/models/question.dart';
import 'package:gocitcan/core/settings/settings_provider.dart';
import 'package:gocitcan/features/practice/practice_count_selector.dart';
import 'package:gocitcan/features/practice/practice_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<Question> _questions(String theme, int count, {required int from}) => [
  for (var i = 0; i < count; i++)
    Question(
      id: from + i,
      type: QuestionType.trueFalse,
      theme: theme,
      province: null,
      scope: Scope.national,
      questionFr: 'Question $theme ${from + i}',
      questionEn: 'Question $theme ${from + i}',
      optionsFr: const ['Vrai', 'Faux'],
      optionsEn: const ['True', 'False'],
      correctIndex: 0,
      explanationFr: 'Explication',
      explanationEn: 'Explanation',
      timeSensitive: false,
    ),
];

/// 34 "histoire" questions and 5 "gouvernement" questions.
List<Question> _pool() => [
  ..._questions('histoire', 34, from: 1),
  ..._questions('gouvernement', 5, from: 100),
];

Future<void> _pumpHome(
  WidgetTester tester, {
  PracticeQuestionCount? remembered,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({
    'settings_onboarding_completed': true,
  });
  final prefs = await SharedPreferences.getInstance();
  final repo = QuestionRepository.fromQuestions(_pool());

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        questionRepositoryProvider.overrideWith((ref) async => repo),
        if (remembered != null)
          practiceQuestionCountProvider.overrideWith((ref) => remembered),
      ],
      child: const CitizenshipApp(),
    ),
  );
  await tester.pumpAndSettle();
}

bool _enabled(WidgetTester tester, String key) {
  final inkWell = find.descendant(
    of: find.byKey(Key(key)),
    matching: find.byType(InkWell),
  );
  return tester.widget<InkWell>(inkWell).onTap != null;
}

PracticeQuestionCount _remembered(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(CitizenshipApp)))
        .read(practiceQuestionCountProvider);

void main() {
  group('Home theme launch sheet', () {
    testWidgets('opens from a theme row with the count selector', (
      tester,
    ) async {
      await _pumpHome(tester);

      expect(find.byKey(const Key('theme_sheet_title')), findsNothing);
      await tester.tap(find.text('Histoire'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('theme_sheet_title')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('theme_sheet_title'))).data,
        'Histoire',
      );
      expect(find.text('Nombre de questions'), findsOneWidget);
      for (final key in [
        'practice_count_10',
        'practice_count_20',
        'practice_count_30',
      ]) {
        expect(_enabled(tester, key), isTrue, reason: key);
      }
      // 34 questions only: the 40 step is disabled.
      expect(_enabled(tester, 'practice_count_40'), isFalse);
      expect(find.byKey(const Key('theme_sheet_start_button')), findsOneWidget);
      expect(find.text('Commencer'), findsWidgets);
    });

    testWidgets('dismissing the sheet starts nothing', (tester) async {
      await _pumpHome(tester);

      await tester.tap(find.text('Histoire'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(400, 20));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('theme_sheet_title')), findsNothing);
      expect(find.textContaining('Question 1 /'), findsNothing);
    });

    testWidgets('choosing 20 launches a 20-question session', (tester) async {
      await _pumpHome(tester);

      await tester.tap(find.text('Histoire'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('practice_count_20')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('theme_sheet_start_button')));
      await tester.pumpAndSettle();

      expect(find.text('Question 1 / 20'), findsOneWidget);
    });

    testWidgets('a remembered 40 falls back to 30 on a 34-question theme', (
      tester,
    ) async {
      await _pumpHome(tester, remembered: PracticeQuestionCount.forty);

      await tester.tap(find.text('Histoire'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('theme_sheet_start_button')));
      await tester.pumpAndSettle();

      expect(find.text('Question 1 / 30'), findsOneWidget);
    });

    testWidgets('disables steps larger than a small theme', (tester) async {
      await _pumpHome(tester);

      await tester.tap(find.text('Gouvernement'));
      await tester.pumpAndSettle();

      expect(_enabled(tester, 'practice_count_10'), isTrue);
      expect(_enabled(tester, 'practice_count_20'), isFalse);
      expect(_enabled(tester, 'practice_count_30'), isFalse);
      expect(_enabled(tester, 'practice_count_40'), isFalse);

      // The first step (10) draws the 5 available questions.
      await tester.tap(find.byKey(const Key('theme_sheet_start_button')));
      await tester.pumpAndSettle();
      expect(find.text('Question 1 / 5'), findsOneWidget);
    });

    testWidgets('saves the choice as the remembered count', (tester) async {
      await _pumpHome(tester);
      expect(_remembered(tester), PracticeQuestionCount.ten);

      await tester.tap(find.text('Histoire'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('practice_count_30')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('theme_sheet_start_button')));
      await tester.pumpAndSettle();

      expect(find.text('Question 1 / 30'), findsOneWidget);
      expect(_remembered(tester), PracticeQuestionCount.thirty);
    });

    testWidgets('a remembered count too large for the theme falls back', (
      tester,
    ) async {
      await _pumpHome(tester, remembered: PracticeQuestionCount.thirty);

      await tester.tap(find.text('Gouvernement'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('theme_sheet_start_button')));
      await tester.pumpAndSettle();

      expect(find.text('Question 1 / 5'), findsOneWidget);
    });
  });

  group('Home "Continuer" button', () {
    testWidgets('uses 10 questions by default', (tester) async {
      await _pumpHome(tester);

      expect(find.text('Histoire, 10 questions'), findsOneWidget);
      await tester.tap(find.byKey(const Key('home_continue_button')));
      await tester.pumpAndSettle();

      expect(find.text('Question 1 / 10'), findsOneWidget);
    });

    testWidgets('uses the remembered count', (tester) async {
      await _pumpHome(tester, remembered: PracticeQuestionCount.twenty);

      expect(find.text('Histoire, 20 questions'), findsOneWidget);
      await tester.tap(find.byKey(const Key('home_continue_button')));
      await tester.pumpAndSettle();

      expect(find.text('Question 1 / 20'), findsOneWidget);
    });

    testWidgets('uses "all" questions of the next theme when remembered', (
      tester,
    ) async {
      await _pumpHome(tester, remembered: PracticeQuestionCount.all);

      expect(find.text('Histoire, 34 questions'), findsOneWidget);
      await tester.tap(find.byKey(const Key('home_continue_button')));
      await tester.pumpAndSettle();

      expect(find.text('Question 1 / 34'), findsOneWidget);
    });
  });
}
