import 'dart:math';

import 'package:gocitcan/core/data/question_repository.dart';
import 'package:gocitcan/core/models/question.dart';
import 'package:gocitcan/core/progress/progress_models.dart';
import 'package:gocitcan/core/settings/settings_provider.dart';
import 'package:gocitcan/features/practice/practice_count_selector.dart';
import 'package:gocitcan/features/practice/practice_models.dart';
import 'package:gocitcan/features/practice/practice_quiz_screen.dart';
import 'package:gocitcan/features/practice/practice_screen.dart';
import 'package:gocitcan/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Builds [count] true/false questions of the given [theme] starting at [from].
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

Widget _selectorApp({
  required int availableCount,
  required PracticeQuestionCount selected,
  required ValueChanged<PracticeQuestionCount> onChanged,
  Locale locale = const Locale('fr'),
}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: PracticeCountSelector(
        selected: selected,
        availableCount: availableCount,
        onChanged: onChanged,
      ),
    ),
  );
}

Future<Widget> _screenApp(GoRouter router) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      questionRepositoryProvider.overrideWith(
        (ref) async => QuestionRepository.fromQuestions(_pool()),
      ),
    ],
    child: MaterialApp.router(
      locale: const Locale('fr'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}

GoRouter _router() => GoRouter(
  initialLocation: '/practice',
  routes: [
    GoRoute(
      path: '/practice',
      builder: (_, _) => const PracticeScreen(),
      routes: [
        GoRoute(
          path: 'quiz',
          builder: (_, _) => PracticeQuizScreen(random: Random(5)),
        ),
      ],
    ),
  ],
);

bool _enabled(WidgetTester tester, String key) {
  final pressable = find.descendant(
    of: find.byKey(Key(key)),
    matching: find.byType(InkWell),
  );
  return tester.widget<InkWell>(pressable).onTap != null;
}

void main() {
  group('PracticeConfig count parsing', () {
    test('parses count=30, 20, 10 and all', () {
      expect(
        PracticeConfig.fromQueryParameters({'count': '30'}).questionCount,
        PracticeQuestionCount.thirty,
      );
      expect(
        PracticeConfig.fromQueryParameters({'count': '20'}).questionCount,
        PracticeQuestionCount.twenty,
      );
      expect(
        PracticeConfig.fromQueryParameters({'count': '10'}).questionCount,
        PracticeQuestionCount.ten,
      );
      expect(
        PracticeConfig.fromQueryParameters({'count': '40'}).questionCount,
        PracticeQuestionCount.forty,
      );
      expect(
        PracticeConfig.fromQueryParameters({'count': 'all'}).questionCount,
        PracticeQuestionCount.all,
      );
    });

    test('falls back to 10 (or all in errors mode) on unknown values', () {
      expect(
        PracticeConfig.fromQueryParameters({'count': '25'}).questionCount,
        PracticeQuestionCount.ten,
      );
      expect(
        PracticeConfig.fromQueryParameters({}).questionCount,
        PracticeQuestionCount.ten,
      );
      expect(
        PracticeConfig.fromQueryParameters({'mode': 'errors'}).questionCount,
        PracticeQuestionCount.all,
      );
    });

    test('count round-trips through the quiz route', () {
      const config = PracticeConfig(
        theme: 'histoire',
        questionCount: PracticeQuestionCount.thirty,
      );
      final uri = Uri.parse(config.toQuizRoute());
      expect(uri.path, '/practice/quiz');
      expect(uri.queryParameters['count'], '30');
      final parsed = PracticeConfig.fromQueryParameters(uri.queryParameters);
      expect(parsed.questionCount, PracticeQuestionCount.thirty);
      expect(parsed.theme, 'histoire');
    });

    test('availability and fallback of each step', () {
      expect(PracticeQuestionCount.thirty.isAvailableFor(34), isTrue);
      expect(PracticeQuestionCount.thirty.isAvailableFor(30), isTrue);
      expect(PracticeQuestionCount.thirty.isAvailableFor(29), isFalse);
      expect(PracticeQuestionCount.forty.isAvailableFor(39), isFalse);
      expect(PracticeQuestionCount.forty.isAvailableFor(40), isTrue);
      expect(PracticeQuestionCount.ten.isAvailableFor(5), isTrue);
      expect(PracticeQuestionCount.all.isAvailableFor(0), isTrue);
      expect(
        PracticeQuestionCount.twenty.effectiveFor(5),
        PracticeQuestionCount.ten,
      );
      expect(
        PracticeQuestionCount.forty.effectiveFor(34),
        PracticeQuestionCount.thirty,
      );
      expect(
        PracticeQuestionCount.twenty.effectiveFor(34),
        PracticeQuestionCount.twenty,
      );
    });
  });

  group('buildPracticeSession with a chosen count', () {
    test('draws 20 questions of a 34-question theme', () {
      final session = buildPracticeSession(
        _pool(),
        const ProgressState(),
        const PracticeConfig(
          theme: 'histoire',
          questionCount: PracticeQuestionCount.twenty,
        ),
        random: Random(1),
      );
      expect(session.length, 20);
      expect(session.map((q) => q.id).toSet().length, 20);
      expect(session.every((q) => q.id < 100), isTrue);
    });

    test('draws every question of the theme with "all"', () {
      final session = buildPracticeSession(
        _pool(),
        const ProgressState(),
        const PracticeConfig(
          theme: 'histoire',
          questionCount: PracticeQuestionCount.all,
        ),
        random: Random(1),
      );
      expect(session.length, 34);
      expect(session.map((q) => q.id).toSet().length, 34);
    });

    test('30 on a 5-question theme is capped at 5', () {
      final session = buildPracticeSession(
        _pool(),
        const ProgressState(),
        const PracticeConfig(
          theme: 'gouvernement',
          questionCount: PracticeQuestionCount.thirty,
        ),
        random: Random(1),
      );
      expect(session.length, 5);
    });
  });

  group('PracticeCountSelector', () {
    testWidgets('offers 10 / 20 / 30 / 40 and no "Toutes" step', (
      tester,
    ) async {
      await tester.pumpWidget(
        _selectorApp(
          availableCount: 50,
          selected: PracticeQuestionCount.ten,
          onChanged: (_) {},
        ),
      );
      expect(find.text('10'), findsOneWidget);
      expect(find.text('20'), findsOneWidget);
      expect(find.text('30'), findsOneWidget);
      expect(find.text('40'), findsOneWidget);
      expect(find.textContaining('Toutes'), findsNothing);
      expect(find.byKey(const Key('practice_count_all')), findsNothing);
      for (final key in [
        'practice_count_10',
        'practice_count_20',
        'practice_count_30',
        'practice_count_40',
      ]) {
        expect(_enabled(tester, key), isTrue, reason: key);
      }
    });

    testWidgets('disables steps larger than the available count', (
      tester,
    ) async {
      final chosen = <PracticeQuestionCount>[];
      await tester.pumpWidget(
        _selectorApp(
          availableCount: 15,
          selected: PracticeQuestionCount.ten,
          onChanged: chosen.add,
        ),
      );
      expect(_enabled(tester, 'practice_count_10'), isTrue);
      expect(_enabled(tester, 'practice_count_20'), isFalse);
      expect(_enabled(tester, 'practice_count_30'), isFalse);
      expect(_enabled(tester, 'practice_count_40'), isFalse);

      await tester.tap(find.text('40'));
      await tester.tap(find.text('30'));
      await tester.tap(find.text('20'));
      expect(chosen, isEmpty);

      await tester.tap(find.text('10'));
      expect(chosen, [PracticeQuestionCount.ten]);
    });

    testWidgets('labels the first step with a pool smaller than 10', (
      tester,
    ) async {
      await tester.pumpWidget(
        _selectorApp(
          availableCount: 5,
          selected: PracticeQuestionCount.ten,
          onChanged: (_) {},
        ),
      );
      expect(find.text('5'), findsOneWidget);
      expect(find.text('10'), findsNothing);
      expect(_enabled(tester, 'practice_count_10'), isTrue);
    });

    testWidgets('reports taps on enabled steps', (tester) async {
      final chosen = <PracticeQuestionCount>[];
      await tester.pumpWidget(
        _selectorApp(
          availableCount: 40,
          selected: PracticeQuestionCount.ten,
          onChanged: chosen.add,
          locale: const Locale('en'),
        ),
      );
      await tester.tap(find.text('20'));
      await tester.tap(find.text('30'));
      await tester.tap(find.text('40'));
      expect(chosen, [
        PracticeQuestionCount.twenty,
        PracticeQuestionCount.thirty,
        PracticeQuestionCount.forty,
      ]);
    });
  });

  group('PracticeScreen count selection', () {
    void useTallSurface(WidgetTester tester) {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    testWidgets('start button follows the count and theme, choice is kept', (
      tester,
    ) async {
      useTallSurface(tester);
      await tester.pumpWidget(await _screenApp(_router()));
      await tester.pumpAndSettle();

      // All themes: 39 questions, default step 10; 40 is too many.
      expect(_enabled(tester, 'practice_count_40'), isFalse);
      expect(find.text('Commencer (10)'), findsOneWidget);

      await tester.tap(find.byKey(const Key('practice_count_30')));
      await tester.pumpAndSettle();
      expect(find.text('Commencer (30)'), findsOneWidget);

      // Small theme (5 questions): larger steps are disabled, the first step
      // draws all 5.
      await tester.tap(find.byKey(const Key('practice_theme_gouvernement')));
      await tester.pumpAndSettle();
      expect(_enabled(tester, 'practice_count_10'), isTrue);
      expect(_enabled(tester, 'practice_count_20'), isFalse);
      expect(_enabled(tester, 'practice_count_30'), isFalse);
      expect(find.text('Commencer (5)'), findsOneWidget);

      // Back to a large theme: the remembered choice (30) is restored.
      await tester.tap(find.byKey(const Key('practice_theme_histoire')));
      await tester.pumpAndSettle();
      expect(find.text('Commencer (30)'), findsOneWidget);
    });

    testWidgets('starts a session of 20 questions', (tester) async {
      useTallSurface(tester);
      await tester.pumpWidget(await _screenApp(_router()));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('practice_theme_histoire')));
      await tester.tap(find.byKey(const Key('practice_count_20')));
      await tester.pumpAndSettle();
      expect(find.text('Commencer (20)'), findsOneWidget);

      await tester.tap(find.byKey(const Key('practice_start_button')));
      await tester.pumpAndSettle();
      expect(find.text('Question 1 / 20'), findsOneWidget);
    });

    testWidgets('a remembered 40 falls back to 30 on a 34-question theme', (
      tester,
    ) async {
      useTallSurface(tester);
      await tester.pumpWidget(await _screenApp(_router()));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('practice_theme_histoire')));
      await tester.pumpAndSettle();
      expect(_enabled(tester, 'practice_count_40'), isFalse);
      await tester.tap(find.byKey(const Key('practice_count_30')));
      await tester.pumpAndSettle();
      expect(find.text('Commencer (30)'), findsOneWidget);

      await tester.tap(find.byKey(const Key('practice_start_button')));
      await tester.pumpAndSettle();
      expect(find.text('Question 1 / 30'), findsOneWidget);
    });
  });
}
