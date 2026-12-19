import 'dart:async';
import 'dart:math';

import 'package:gocitcan/core/data/question_repository.dart';
import 'package:gocitcan/core/models/question.dart';
import 'package:gocitcan/core/settings/settings_provider.dart';
import 'package:gocitcan/core/theme/app_theme.dart';
import 'package:gocitcan/core/widgets/beaver_mascot.dart';
import 'package:gocitcan/core/widgets/maple_leaf_particles.dart';
import 'package:gocitcan/core/widgets/question_card.dart';
import 'package:gocitcan/features/practice/practice_beaver.dart';
import 'package:gocitcan/features/practice/practice_models.dart';
import 'package:gocitcan/features/practice/practice_quiz_screen.dart';
import 'package:gocitcan/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SpyBeaverController extends BeaverController {
  final List<BeaverAction> actions = [];
  final List<int> streaks = [];

  @override
  void jump() {
    actions.add(BeaverAction.jump);
    super.jump();
  }

  @override
  void point() {
    actions.add(BeaverAction.point);
    super.point();
  }

  @override
  void think() {
    actions.add(BeaverAction.think);
    super.think();
  }

  @override
  void wait() {
    actions.add(BeaverAction.wait);
    super.wait();
  }

  @override
  void win() {
    actions.add(BeaverAction.win);
    super.win();
  }

  @override
  void dab() {
    actions.add(BeaverAction.dab);
    super.dab();
  }

  @override
  void setStreak(int value) {
    streaks.add(value < 0 ? 0 : value);
    super.setStreak(value);
  }
}

List<Question> _sampleQuestions(int count) => [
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

Future<Widget> _wrapPracticeBeaver({
  required Stream<PracticeAnswerEvent> events,
  required BeaverController controller,
  int streak = 0,
  Map<String, Object> initialPrefs = const {},
  bool disableSystemAnimations = false,
}) async {
  SharedPreferences.setMockInitialValues(initialPrefs);
  final prefs = await SharedPreferences.getInstance();

  Widget home = Scaffold(
    body: Center(
      child: PracticeBeaver(
        streak: streak,
        events: events,
        controller: controller,
      ),
    ),
  );

  if (disableSystemAnimations) {
    home = MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: home,
    );
  }

  return ProviderScope(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('fr'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
}

void main() {
  group('PracticeBeaver reactions and idle timers', () {
    testWidgets(
      'triggers jump on correct, dab on 3/5/10 streak milestones, and point + streak 0 on wrong',
      (tester) async {
        final events = StreamController<PracticeAnswerEvent>.broadcast();
        addTearDown(events.close);
        final spy = _SpyBeaverController();
        addTearDown(spy.dispose);

        await tester.pumpWidget(
          await _wrapPracticeBeaver(events: events.stream, controller: spy),
        );
        await tester.pump();
        spy.streaks.clear();

        final mascot = tester.widget<BeaverMascot>(find.byType(BeaverMascot));
        expect(mascot.interactive, isFalse);

        // 10 consecutive correct answers: dab at 3, 5, 10; jump otherwise.
        for (var s = 1; s <= 10; s++) {
          events.add(PracticeAnswerEvent.correct);
          await tester.pump();
        }

        expect(spy.streaks, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
        expect(spy.actions, const [
          BeaverAction.jump, // 1
          BeaverAction.jump, // 2
          BeaverAction.dab, // 3
          BeaverAction.jump, // 4
          BeaverAction.dab, // 5
          BeaverAction.jump, // 6
          BeaverAction.jump, // 7
          BeaverAction.jump, // 8
          BeaverAction.jump, // 9
          BeaverAction.dab, // 10
        ]);

        // Wrong answer resets streak to 0 and points to the right answer.
        events.add(PracticeAnswerEvent.wrong);
        await tester.pump();

        expect(spy.streak, 0);
        expect(spy.streaks.last, 0);
        expect(spy.actions.last, BeaverAction.point);
      },
    );

    testWidgets(
      'bubble follows the streak: milestone, lost streak, repeated errors',
      (tester) async {
        final events = StreamController<PracticeAnswerEvent>.broadcast();
        addTearDown(events.close);
        final spy = _SpyBeaverController();
        addTearDown(spy.dispose);

        await tester.pumpWidget(
          await _wrapPracticeBeaver(events: events.stream, controller: spy),
        );
        await tester.pump();

        Finder bubble(String text) =>
            find.textContaining(text, findRichText: true);

        expect(bubble('Lisez bien chaque réponse'), findsOneWidget);

        for (var i = 0; i < 3; i++) {
          events.add(PracticeAnswerEvent.correct);
          await tester.pumpAndSettle();
        }
        expect(bubble("3 d'affilée !"), findsOneWidget);

        events.add(PracticeAnswerEvent.wrong);
        await tester.pumpAndSettle();
        expect(bubble("La série de 3 s'arrête."), findsOneWidget);

        events.add(PracticeAnswerEvent.wrong);
        await tester.pumpAndSettle();
        expect(bubble('Pas de panique.'), findsOneWidget);

        events.add(PracticeAnswerEvent.correct);
        await tester.pumpAndSettle();
        events.add(PracticeAnswerEvent.wrong);
        await tester.pumpAndSettle();
        expect(bubble('Presque.'), findsOneWidget);
      },
    );

    testWidgets(
      'triggers think after 10s idle, wait after another 10s, and cancels timers on events or dispose',
      (tester) async {
        final events = StreamController<PracticeAnswerEvent>.broadcast();
        addTearDown(events.close);
        final spy = _SpyBeaverController();
        addTearDown(spy.dispose);

        await tester.pumpWidget(
          await _wrapPracticeBeaver(events: events.stream, controller: spy),
        );
        await tester.pump();

        // After 9s of inactivity: nothing yet.
        await tester.pump(const Duration(seconds: 9));
        expect(spy.actions, isEmpty);

        // At 10s: think().
        await tester.pump(const Duration(seconds: 1));
        expect(spy.actions, const [BeaverAction.think]);

        // At 19s: wait() not yet triggered.
        await tester.pump(const Duration(seconds: 9));
        expect(spy.actions, const [BeaverAction.think]);

        // At 20s: wait().
        await tester.pump(const Duration(seconds: 1));
        expect(spy.actions, const [BeaverAction.think, BeaverAction.wait]);

        // Emit idle, wait 6s, then tap -> timers cancelled, no new think/wait.
        spy.actions.clear();
        events.add(PracticeAnswerEvent.idle);
        await tester.pump();
        await tester.pump(const Duration(seconds: 6));
        events.add(PracticeAnswerEvent.tap);
        await tester.pump();
        await tester.pump(const Duration(seconds: 25));
        expect(spy.actions, isEmpty);

        // Emit idle, reach think() at 10s, then unmount before wait() at 20s.
        events.add(PracticeAnswerEvent.idle);
        await tester.pump();
        await tester.pump(const Duration(seconds: 10));
        expect(spy.actions, const [BeaverAction.think]);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 20));
        expect(spy.actions, const [BeaverAction.think]);
      },
    );

    testWidgets(
      'stays static without timers when Animations setting is off or system disables animations',
      (tester) async {
        final events = StreamController<PracticeAnswerEvent>.broadcast();
        addTearDown(events.close);
        final spy = _SpyBeaverController();
        addTearDown(spy.dispose);

        await tester.pumpWidget(
          await _wrapPracticeBeaver(
            events: events.stream,
            controller: spy,
            initialPrefs: const {'settings_animations_enabled': false},
          ),
        );
        await tester.pump();

        // MediaQuery wrapping BeaverMascot disables animations.
        final mascotContext = tester.element(find.byType(BeaverMascot));
        expect(MediaQuery.disableAnimationsOf(mascotContext), isTrue);

        await tester.pump(const Duration(seconds: 25));
        events.add(PracticeAnswerEvent.correct);
        await tester.pump();
        events.add(PracticeAnswerEvent.wrong);
        await tester.pump();

        expect(spy.actions, isEmpty);

        // Also check system reduce-motion preference when setting is enabled.
        final spySystem = _SpyBeaverController();
        addTearDown(spySystem.dispose);
        await tester.pumpWidget(
          await _wrapPracticeBeaver(
            events: events.stream,
            controller: spySystem,
            disableSystemAnimations: true,
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 25));
        events.add(PracticeAnswerEvent.correct);
        await tester.pump();
        expect(spySystem.actions, isEmpty);
      },
    );
  });

  group('PracticeQuizScreen mascot integration and summary beaver', () {
    Future<Widget> buildQuizApp({
      required List<Question> questions,
      Locale locale = const Locale('fr'),
      BeaverController? spyController,
    }) async {
      SharedPreferences.setMockInitialValues({
        'settings_language': locale.languageCode,
      });
      final prefs = await SharedPreferences.getInstance();

      return ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          questionRepositoryProvider.overrideWith(
            (ref) async => QuestionRepository.fromQuestions(questions),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: PracticeQuizScreen(
            initialConfig: const PracticeConfig(
              questionCount: PracticeQuestionCount.all,
              prioritizeUnseenOrWrong: false,
            ),
            random: Random(1),
            mascotBuilder: (context, streak, events) => PracticeBeaver(
              streak: streak,
              events: events,
              controller: spyController,
            ),
          ),
        ),
      );
    }

    testWidgets(
      'summary >= 75% shows the 84px porthole with win(), best streak bubble and leaf rain',
      (tester) async {
        final spy = _SpyBeaverController();
        addTearDown(spy.dispose);

        await tester.pumpWidget(
          await buildQuizApp(
            questions: _sampleQuestions(4),
            spyController: spy,
          ),
        );
        await tester.pumpAndSettle();

        // Answer 3 correct and 1 wrong -> 75% (celebration).
        for (var i = 0; i < 4; i++) {
          final card = tester.widget<QuestionCard>(find.byType(QuestionCard));
          final options = card.question.options('fr');
          final targetIdx = i < 3
              ? card.question.correctIndex
              : (card.question.correctIndex + 1) % options.length;
          await tester.tap(find.text(options[targetIdx]));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('practice_next_button')));
          if (i < 3) {
            await tester.pumpAndSettle();
          } else {
            await tester.pump();
          }
        }

        expect(spy.actions, const [
          BeaverAction.jump,
          BeaverAction.jump,
          BeaverAction.dab,
          BeaverAction.point,
        ]);
        expect(find.byType(MapleLeafRain), findsOneWidget);

        await tester.pumpAndSettle();
        final summaryMascot = tester.widget<BeaverMascot>(
          find.byType(BeaverMascot),
        );
        expect(summaryMascot.size, 84);
        expect(summaryMascot.controller?.lastAction, BeaverAction.win);
        expect(
          find.byKey(const Key('practice_summary_bubble')),
          findsOneWidget,
        );
        expect(find.text('Très bien !'), findsOneWidget);
        expect(
          find.text(
            "Meilleure série : 3 d'affilée. Il reste 1 question à revoir.",
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'summary < 75% shows the porthole with think() and a localized retry bubble',
      (tester) async {
        await tester.pumpWidget(
          await buildQuizApp(
            questions: _sampleQuestions(2),
            locale: const Locale('en'),
          ),
        );
        await tester.pumpAndSettle();

        // Answer 1 correct and 1 wrong -> 50% (< 75%).
        for (var i = 0; i < 2; i++) {
          final card = tester.widget<QuestionCard>(find.byType(QuestionCard));
          final options = card.question.options('en');
          final targetIdx = i == 0
              ? card.question.correctIndex
              : (card.question.correctIndex + 1) % options.length;
          await tester.tap(find.text(options[targetIdx]));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('practice_next_button')));
          await tester.pumpAndSettle();
        }

        final summaryMascot = tester.widget<BeaverMascot>(
          find.byType(BeaverMascot),
        );
        expect(summaryMascot.size, 84);
        expect(summaryMascot.controller?.lastAction, BeaverAction.think);
        expect(
          find.byKey(const Key('practice_summary_bubble')),
          findsOneWidget,
        );
        expect(find.text('Hang in there!'), findsOneWidget);
        expect(
          find.text(
            '1 question to work on: retry it right away with the button below.',
          ),
          findsOneWidget,
        );
        expect(find.byType(MapleLeafRain), findsNothing);
      },
    );

    testWidgets(
      'compact 44px porthole and bubble fit above a long question on a 320px screen without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        const longQuestion = Question(
          id: 99,
          type: QuestionType.multipleChoice,
          theme: 'droits',
          province: null,
          scope: Scope.national,
          questionFr: 'Question très longue sur les droits et responsabilités des citoyens canadiens selon la Charte canadienne des droits et libertés adoptée en 1982 ?',
          questionEn: 'Very long question about Canadian rights?',
          optionsFr: [
            'Tout citoyen canadien a le droit d\'entrer au Canada, d\'y demeurer et d\'en sortir.',
            'Option deux très longue également pour tester le retour à la ligne.',
            'Option trois',
            'Option quatre',
          ],
          optionsEn: ['Opt 1', 'Opt 2', 'Opt 3', 'Opt 4'],
          correctIndex: 0,
          explanationFr: 'Explication.',
          explanationEn: 'Explanation.',
          timeSensitive: true,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              questionRepositoryProvider.overrideWith(
                (ref) async =>
                    QuestionRepository.fromQuestions(const [longQuestion]),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.dark(),
              locale: const Locale('fr'),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: PracticeQuizScreen(
                initialConfig: const PracticeConfig(
                  questionCount: PracticeQuestionCount.all,
                ),
                mascotBuilder: (context, streak, events) =>
                    PracticeBeaver(streak: streak, events: events),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.byType(BeaverMascot)), const Size(44, 44));
        expect(
          find.textContaining('1 questions', findRichText: true),
          findsOneWidget,
        );
      },
    );
  });
}
