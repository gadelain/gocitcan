import 'dart:math';

import 'package:gocitcan/core/data/question_repository.dart';
import 'package:gocitcan/core/models/question.dart';
import 'package:gocitcan/core/progress/progress_models.dart';
import 'package:gocitcan/core/progress/progress_provider.dart';
import 'package:gocitcan/core/settings/settings_provider.dart';
import 'package:gocitcan/features/practice/practice_models.dart';
import 'package:gocitcan/features/practice/practice_quiz_screen.dart';
import 'package:gocitcan/features/practice/practice_screen.dart';
import 'package:gocitcan/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<Question> _sampleQuestions() => const [
  Question(
    id: 1,
    type: QuestionType.multipleChoice,
    theme: 'histoire',
    province: null,
    scope: Scope.national,
    questionFr: 'En quelle année a eu lieu la Confédération ?',
    questionEn: 'In what year did Confederation occur?',
    optionsFr: ['1867', '1776', '1905', '1982'],
    optionsEn: ['1867', '1776', '1905', '1982'],
    correctIndex: 0,
    explanationFr: 'La Confédération canadienne a eu lieu le 1er juillet 1867.',
    explanationEn: 'Canadian Confederation occurred on July 1, 1867.',
    timeSensitive: false,
  ),
  Question(
    id: 2,
    type: QuestionType.trueFalse,
    theme: 'gouvernement',
    province: null,
    scope: Scope.national,
    questionFr: 'Le Canada est une monarchie constitutionnelle.',
    questionEn: 'Canada is a constitutional monarchy.',
    optionsFr: ['Vrai', 'Faux'],
    optionsEn: ['True', 'False'],
    correctIndex: 0,
    explanationFr: 'Le roi est le chef d\'État du Canada.',
    explanationEn: 'The King is Canada\'s Head of State.',
    timeSensitive: false,
  ),
  Question(
    id: 3,
    type: QuestionType.multipleChoice,
    theme: 'histoire',
    province: null,
    scope: Scope.national,
    questionFr: 'Qui était le premier premier ministre du Canada ?',
    questionEn: 'Who was the first Prime Minister of Canada?',
    optionsFr: [
      'Sir John A. Macdonald',
      'Sir Wilfrid Laurier',
      'George-Étienne Cartier',
      'Lester B. Pearson',
    ],
    optionsEn: [
      'Sir John A. Macdonald',
      'Sir Wilfrid Laurier',
      'George-Étienne Cartier',
      'Lester B. Pearson',
    ],
    correctIndex: 0,
    explanationFr: 'Sir John A. Macdonald est devenu premier ministre en 1867.',
    explanationEn: 'Sir John A. Macdonald became Prime Minister in 1867.',
    timeSensitive: false,
  ),
];

Future<Widget> _buildTestApp({
  required List<Question> questions,
  required GoRouter router,
  Map<String, Object> initialPrefs = const {},
}) async {
  SharedPreferences.setMockInitialValues(initialPrefs);
  final prefs = await SharedPreferences.getInstance();

  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      questionRepositoryProvider.overrideWith(
        (ref) async => QuestionRepository.fromQuestions(questions),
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

void main() {
  group('practice_models unit tests', () {
    test('PracticeConfig parses query parameters including mode=errors', () {
      final config = PracticeConfig.fromQueryParameters({
        'mode': 'errors',
        'theme': 'histoire',
        'prioritize': 'true',
      });
      expect(config.errorsOnly, isTrue);
      expect(config.theme, 'histoire');
      expect(config.questionCount, PracticeQuestionCount.all);
      expect(config.prioritizeUnseenOrWrong, isTrue);
    });

    test('buildPracticeSession prioritizes unseen and wrong before mastered', () {
      final questions = _sampleQuestions();
      const progress = ProgressState(
        stats: {
          1: QuestionStat(
            questionId: 1,
            seenCount: 1,
            correctCount: 1,
            lastCorrect: true,
          ),
          2: QuestionStat(
            questionId: 2,
            seenCount: 1,
            correctCount: 0,
            lastCorrect: false,
          ),
          // Question 3 is unseen.
        },
      );

      final session = buildPracticeSession(
        questions,
        progress,
        const PracticeConfig(
          questionCount: PracticeQuestionCount.all,
          prioritizeUnseenOrWrong: true,
        ),
        random: Random(42),
      );

      expect(session.length, 3);
      // Question 1 (mastered) must appear last after unseen (3) and wrong (2).
      expect(session.last.id, 1);
      expect({session[0].id, session[1].id}, {2, 3});
    });

    test('buildPracticeSession combines errorsOnly with theme filter', () {
      final questions = _sampleQuestions();
      const progress = ProgressState(
        stats: {
          1: QuestionStat(
            questionId: 1,
            seenCount: 1,
            correctCount: 0,
            lastCorrect: false,
          ),
          2: QuestionStat(
            questionId: 2,
            seenCount: 1,
            correctCount: 0,
            lastCorrect: false,
          ),
        },
      );

      final session = buildPracticeSession(
        questions,
        progress,
        const PracticeConfig(
          theme: 'histoire',
          errorsOnly: true,
          questionCount: PracticeQuestionCount.all,
        ),
        random: Random(1),
      );

      expect(session.length, 1);
      expect(session.first.id, 1);
    });

    test(
      'computeMasteryPercent computes percentage of lastCorrect questions',
      () {
        final questions = _sampleQuestions();
        const progress = ProgressState(
          stats: {
            1: QuestionStat(
              questionId: 1,
              seenCount: 2,
              correctCount: 1,
              lastCorrect: true,
            ),
            2: QuestionStat(
              questionId: 2,
              seenCount: 1,
              correctCount: 0,
              lastCorrect: false,
            ),
          },
        );

        expect(computeMasteryPercent(questions, progress), 33);
      },
    );
  });

  group('PracticeScreen widget tests', () {
    testWidgets(
      'shows themes, mastery, and disables errors-only when no errors',
      (tester) async {
        final router = GoRouter(
          initialLocation: '/practice',
          routes: [
            GoRoute(
              path: '/practice',
              builder: (_, _) => const PracticeScreen(),
              routes: [
                GoRoute(
                  path: 'quiz',
                  builder: (_, _) => PracticeQuizScreen(random: Random(7)),
                ),
              ],
            ),
          ],
        );

        await tester.pumpWidget(
          await _buildTestApp(questions: _sampleQuestions(), router: router),
        );
        await tester.pumpAndSettle();

        expect(find.text('Tous les thèmes'), findsOneWidget);
        expect(find.text('Histoire'), findsOneWidget);
        expect(
          find.text('Aucune erreur à réviser pour le moment.'),
          findsOneWidget,
        );

        final errorsSwitch = tester.widget<SwitchListTile>(
          find.byKey(const Key('practice_errors_only_switch')),
        );
        expect(errorsSwitch.onChanged, isNull);
      },
    );
  });

  group('PracticeQuizScreen widget tests', () {
    testWidgets(
      'full quiz flow: immediate feedback, recordAnswer, summary, and retry missed',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final questions = _sampleQuestions().take(2).toList();
        late ProviderContainer container;

        final router = GoRouter(
          initialLocation: '/practice/quiz',
          routes: [
            GoRoute(
              path: '/practice',
              builder: (_, _) => const PracticeScreen(),
            ),
            GoRoute(
              path: '/practice/quiz',
              builder: (_, _) => PracticeQuizScreen(
                initialConfig: const PracticeConfig(
                  questionCount: PracticeQuestionCount.all,
                ),
                random: Random(0),
              ),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              questionRepositoryProvider.overrideWith(
                (ref) async => QuestionRepository.fromQuestions(questions),
              ),
            ],
            child: Consumer(
              builder: (context, ref, _) {
                container = ProviderScope.containerOf(context);
                return MaterialApp.router(
                  locale: const Locale('fr'),
                  localizationsDelegates: const [
                    AppLocalizations.delegate,
                    ...GlobalMaterialLocalizations.delegates,
                  ],
                  supportedLocales: AppLocalizations.supportedLocales,
                  routerConfig: router,
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        // First question is displayed, answer banner and Continue button are
        // hidden until the user picks an answer.
        expect(find.text('Question 1 / 2'), findsOneWidget);
        expect(find.text('Score : 0 / 0'), findsOneWidget);
        expect(find.byKey(const Key('practice_feedback_banner')), findsNothing);
        expect(find.byKey(const Key('practice_next_button')), findsNothing);

        // Answer Question 1: pick the right answer depending on which question appeared first.
        final q1IsConfed = find.text('1867').evaluate().isNotEmpty;
        if (q1IsConfed) {
          await tester.tap(find.text('1867'));
        } else {
          await tester.tap(find.text('Vrai'));
        }
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('practice_feedback_banner')),
          findsOneWidget,
        );
        expect(find.text('Continuer'), findsOneWidget);
        expect(find.text('Score : 1 / 1'), findsOneWidget);

        // Proceed to Question 2.
        await tester.tap(find.byKey(const Key('practice_next_button')));
        await tester.pumpAndSettle();
        expect(find.text('Question 2 / 2'), findsOneWidget);

        // Answer Question 2 INCORRECTLY.
        if (find.text('Faux').evaluate().isNotEmpty) {
          await tester.tap(find.text('Faux'));
        } else {
          await tester.tap(find.text('1776'));
        }
        await tester.pumpAndSettle();

        expect(find.text('Mauvaise réponse'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const Key('practice_feedback_banner')),
            matching: find.textContaining('La bonne réponse :'),
          ),
          findsOneWidget,
        );
        expect(find.text('Score : 1 / 2'), findsOneWidget);

        // ProgressProvider recorded both answers: 1 correct, 1 wrong.
        final progress = container.read(progressProvider);
        expect(progress.totalAnswered, 2);
        expect(progress.totalCorrect, 1);
        expect(progress.wrongQuestionIds.length, 1);

        // Finish session -> Summary screen (50% < 75%: calm screen, no leaf rain).
        await tester.tap(find.byKey(const Key('practice_next_button')));
        await tester.pumpAndSettle();

        expect(find.text('Fin de la série'), findsOneWidget);
        expect(find.text('1 / 2 (50 %)'), findsOneWidget);
        expect(
          find.byKey(const Key('practice_summary_leaf_rain')),
          findsNothing,
        );
        expect(find.text('Questions ratées (1)'), findsOneWidget);
        expect(
          find.byKey(const Key('practice_retry_missed_button')),
          findsOneWidget,
        );

        // Tap "Refaire les ratées" -> new 1-question session.
        await tester.tap(find.byKey(const Key('practice_retry_missed_button')));
        await tester.pumpAndSettle();

        expect(find.text('Question 1 / 1'), findsOneWidget);

        // Answer the missed question CORRECTLY -> removed from wrongQuestionIds.
        if (find.text('Vrai').evaluate().isNotEmpty) {
          await tester.tap(find.text('Vrai'));
        } else {
          await tester.tap(find.text('1867'));
        }
        await tester.pumpAndSettle();

        expect(container.read(progressProvider).wrongQuestionIds, isEmpty);
      },
    );

    testWidgets(
      'navigating to /practice/quiz?mode=errors shows empty state when no errors',
      (tester) async {
        final router = GoRouter(
          initialLocation: '/practice/quiz?mode=errors',
          routes: [
            GoRoute(
              path: '/practice',
              builder: (_, _) => const PracticeScreen(),
            ),
            GoRoute(
              path: '/practice/quiz',
              builder: (_, _) => const PracticeQuizScreen(),
            ),
          ],
        );

        await tester.pumpWidget(
          await _buildTestApp(questions: _sampleQuestions(), router: router),
        );
        await tester.pumpAndSettle();

        expect(find.text('Aucune erreur à réviser !'), findsOneWidget);
      },
    );

    testWidgets(
      'navigating to /practice/quiz?mode=errors launches only wrong questions',
      (tester) async {
        final router = GoRouter(
          initialLocation: '/practice/quiz?mode=errors',
          routes: [
            GoRoute(
              path: '/practice',
              builder: (_, _) => const PracticeScreen(),
            ),
            GoRoute(
              path: '/practice/quiz',
              builder: (_, _) => PracticeQuizScreen(random: Random(3)),
            ),
          ],
        );

        await tester.pumpWidget(
          await _buildTestApp(
            questions: _sampleQuestions(),
            router: router,
            initialPrefs: {
              'progress_stats_v1': '{"2":{"questionId":2,"seenCount":1,"correctCount":0,"lastCorrect":false}}',
            },
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Révision des erreurs'), findsOneWidget);
        expect(find.text('Question 1 / 1'), findsOneWidget);
        expect(
          find.text('Le Canada est une monarchie constitutionnelle.'),
          findsOneWidget,
        );
      },
    );
  });
}
