import 'dart:math';

import 'package:gocitcan/core/data/question_repository.dart';
import 'package:gocitcan/core/models/question.dart';
import 'package:gocitcan/core/settings/settings_provider.dart';
import 'package:gocitcan/core/theme/app_theme.dart';
import 'package:gocitcan/core/widgets/erable_widgets.dart';
import 'package:gocitcan/core/widgets/question_card.dart';
import 'package:gocitcan/features/practice/practice_beaver.dart';
import 'package:gocitcan/features/practice/practice_models.dart';
import 'package:gocitcan/features/practice/practice_quiz_screen.dart';
import 'package:gocitcan/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<Question> _questions(int count) => [
  for (var i = 1; i <= count; i++)
    Question(
      id: i,
      type: QuestionType.multipleChoice,
      theme: 'histoire',
      province: null,
      scope: Scope.national,
      questionFr: 'Question $i sur le Canada ?',
      questionEn: 'Question $i about Canada?',
      optionsFr: ['Bonne $i', 'Fausse A$i', 'Fausse B$i', 'Fausse C$i'],
      optionsEn: ['Right $i', 'Wrong A$i', 'Wrong B$i', 'Wrong C$i'],
      correctIndex: 0,
      explanationFr: 'Explication $i.',
      explanationEn: 'Explanation $i.',
      timeSensitive: false,
    ),
];

const _bubbleBox = Key('practice_beaver_bubble_box');
const _progressBar = Key('practice_progress_bar');

Future<void> _pumpQuiz(
  WidgetTester tester, {
  bool animationsEnabled = true,
  bool disableSystemAnimations = false,
  ThemeData? theme,
}) async {
  SharedPreferences.setMockInitialValues({
    'settings_language': 'fr',
    'settings_animations_enabled': animationsEnabled,
  });
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        questionRepositoryProvider.overrideWith(
          (ref) async => QuestionRepository.fromQuestions(_questions(8)),
        ),
      ],
      child: MaterialApp(
        theme: theme ?? AppTheme.light(),
        locale: const Locale('fr'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: disableSystemAnimations),
          child: child!,
        ),
        home: PracticeQuizScreen(
          initialConfig: const PracticeConfig(
            questionCount: PracticeQuestionCount.all,
            prioritizeUnseenOrWrong: false,
          ),
          random: Random(1),
          mascotBuilder: buildPracticeBeaver,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _answer(WidgetTester tester, {required bool correct}) async {
  final card = tester.widget<QuestionCard>(find.byType(QuestionCard));
  final options = card.question.options('fr');
  final index = correct
      ? card.question.correctIndex
      : (card.question.correctIndex + 1) % options.length;
  await tester.tap(find.text(options[index]));
}

Future<void> _next(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('practice_next_button')));
  await tester.pumpAndSettle();
}

Color _bubbleBorder(WidgetTester tester) {
  final box = tester.widget<Container>(find.byKey(_bubbleBox));
  final decoration = box.decoration! as BoxDecoration;
  return (decoration.border! as Border).top.color;
}

Color _bubbleFill(WidgetTester tester) {
  final box = tester.widget<Container>(find.byKey(_bubbleBox));
  return (box.decoration! as BoxDecoration).color!;
}

Color _barColor(WidgetTester tester) =>
    tester.widget<SpringChunkyProgressBar>(find.byKey(_progressBar)).color;

void main() {
  const gold = kStreakGold;
  final palette = ErablePalette.light;

  testWidgets('gold constant is defined once in the theme', (tester) async {
    expect(kStreakGold, const Color(0xFFF2A516));
  });

  testWidgets(
    'bubble and progress bar are gold during a streak: ×3, next, correct, '
    'wrong, next',
    (tester) async {
      await _pumpQuiz(tester);

      // Start: neutral bubble, normal red bar.
      expect(_bubbleBorder(tester), palette.tileBorder);
      expect(_barColor(tester), palette.red);

      // Correct #1 and #2: green bubble, normal bar.
      for (var i = 0; i < 2; i++) {
        await _answer(tester, correct: true);
        await tester.pumpAndSettle();
        expect(_bubbleBorder(tester), palette.success);
        expect(_barColor(tester), palette.red);
        await _next(tester);
        expect(_bubbleBorder(tester), palette.tileBorder);
        expect(_barColor(tester), palette.red);
      }

      // Correct #3: streak reached -> gold bubble (milestone) and gold bar.
      await _answer(tester, correct: true);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('practice_streak_badge')), findsOneWidget);
      expect(_bubbleBorder(tester), gold);
      expect(_bubbleFill(tester), isNot(palette.red));
      expect(_barColor(tester), gold);

      // Next question: the idle message stays gold, the bar stays gold.
      await _next(tester);
      expect(_bubbleBorder(tester), gold);
      expect(_barColor(tester), gold);

      // Correct #4 on the streak: the bubble keeps its green "correct" style.
      await _answer(tester, correct: true);
      await tester.pumpAndSettle();
      expect(_bubbleBorder(tester), palette.success);
      expect(_barColor(tester), gold);

      // Next question: back to gold while the streak lasts.
      await _next(tester);
      expect(_bubbleBorder(tester), gold);
      expect(_barColor(tester), gold);

      // Wrong answer: red error bubble, the streak ends, the bar is normal.
      await _answer(tester, correct: false);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('practice_streak_badge')), findsNothing);
      expect(_bubbleBorder(tester), palette.red);
      expect(_barColor(tester), palette.red);

      // Next question: neutral bubble, normal bar.
      await _next(tester);
      expect(_bubbleBorder(tester), palette.tileBorder);
      expect(
        _bubbleFill(tester),
        Theme.of(tester.element(find.byKey(_bubbleBox))).colorScheme.surface,
      );
      expect(_barColor(tester), palette.red);
    },
  );

  testWidgets('colours are tweened when animations are enabled', (
    tester,
  ) async {
    await _pumpQuiz(tester);

    for (var i = 0; i < 2; i++) {
      await _answer(tester, correct: true);
      await tester.pumpAndSettle();
      await _next(tester);
    }
    await _answer(tester, correct: true);
    // Mid-transition: neither the old (green) nor the new (gold) colour yet.
    await tester.pump(const Duration(milliseconds: 20));
    await tester.pump(const Duration(milliseconds: 100));
    expect(_barColor(tester), isNot(palette.red));
    expect(_barColor(tester), isNot(gold));
    await tester.pumpAndSettle();
    expect(_barColor(tester), gold);
    expect(_bubbleBorder(tester), gold);
  });

  testWidgets('colours change instantly when animations are disabled', (
    tester,
  ) async {
    await _pumpQuiz(tester, animationsEnabled: false);

    for (var i = 0; i < 2; i++) {
      await _answer(tester, correct: true);
      await tester.pumpAndSettle();
      await _next(tester);
    }
    await _answer(tester, correct: true);
    await tester.pump();
    await tester.pump();
    expect(_barColor(tester), gold);
    expect(_bubbleBorder(tester), gold);

    await _next(tester);
    await _answer(tester, correct: false);
    await tester.pump();
    await tester.pump();
    expect(_barColor(tester), palette.red);
    expect(_bubbleBorder(tester), palette.red);
  });

  testWidgets('colours change instantly with system disableAnimations', (
    tester,
  ) async {
    await _pumpQuiz(tester, disableSystemAnimations: true);

    for (var i = 0; i < 3; i++) {
      await _answer(tester, correct: true);
      await tester.pumpAndSettle();
      if (i < 2) await _next(tester);
    }
    expect(_barColor(tester), gold);
    expect(_bubbleBorder(tester), gold);
  });
}
