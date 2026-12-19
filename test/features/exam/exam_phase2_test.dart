import 'dart:math';

import 'package:gocitcan/app.dart';
import 'package:gocitcan/core/data/question_repository.dart';
import 'package:gocitcan/core/feedback/feedback_service.dart';
import 'package:gocitcan/core/models/question.dart';
import 'package:gocitcan/core/settings/settings_provider.dart';
import 'package:gocitcan/core/theme/app_theme.dart';
import 'package:gocitcan/core/widgets/beaver_mascot.dart';
import 'package:gocitcan/core/widgets/erable_widgets.dart';
import 'package:gocitcan/core/widgets/maple_leaf_particles.dart';
import 'package:gocitcan/core/widgets/question_card.dart';
import 'package:gocitcan/features/exam/exam_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingSoundBackend implements FeedbackSoundBackend {
  final List<FeedbackCue> played = [];

  @override
  Future<bool> preload(FeedbackCue cue) async => true;

  @override
  Future<void> play(FeedbackCue cue) async {
    played.add(cue);
  }

  @override
  Future<void> dispose() async {}
}

List<Question> _examQuestions(int count) => [
  for (var i = 1; i <= count; i++)
    Question(
      id: i,
      type: QuestionType.multipleChoice,
      theme: 'gouvernement',
      province: null,
      scope: Scope.national,
      questionFr: 'Question examen $i ?',
      questionEn: 'Exam question $i?',
      optionsFr: [
        'Bonne réponse $i',
        'Mauvaise B $i',
        'Mauvaise C $i',
        'Mauvaise D $i',
      ],
      optionsEn: [
        'Correct answer $i',
        'Wrong B $i',
        'Wrong C $i',
        'Wrong D $i',
      ],
      correctIndex: 0,
      explanationFr: 'Explication détaillée $i',
      explanationEn: 'Detailed explanation $i',
      timeSensitive: false,
    ),
];

void main() {
  group('ExamScreen neutral feedback and low-time timer pulse', () {
    testWidgets(
      'selecting right or wrong answers plays only neutral pop and tap() without green/red feedback',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'settings_onboarding_completed': true,
        });
        final prefs = await SharedPreferences.getInstance();
        final repo = QuestionRepository.fromQuestions(_examQuestions(25));
        final soundBackend = _RecordingSoundBackend();
        final now = DateTime(2026, 5, 1, 10, 0);

        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            questionRepositoryProvider.overrideWith((ref) async => repo),
            examClockProvider.overrideWithValue(() => now),
            examRandomProvider.overrideWithValue(Random(4)),
            feedbackServiceProvider.overrideWith((ref) {
              final service = FeedbackService(
                readSettings: () => ref.read(settingsProvider),
                soundBackend: soundBackend,
                hapticRunner: (_) async {},
              );
              ref.onDispose(service.dispose);
              return service;
            }),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const CitizenshipApp(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Examen blanc'));
        await tester.tap(find.text('Examen blanc'));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('exam_start_button')));
        await tester.pumpAndSettle();

        final card = tester.widget<QuestionCard>(find.byType(QuestionCard));
        expect(card.animateFeedback, isFalse);
        expect(card.animateSelection, isTrue);
        expect(card.showResult, isFalse);

        final options = card.question.options('fr');
        final wrongIdx = (card.question.correctIndex + 1) % options.length;
        final correctIdx = card.question.correctIndex;

        // 1. Select a WRONG answer: neutral scale pop during animation, no red/green colors or wrong() sound.
        await tester.tap(find.text(options[wrongIdx]));
        await tester.pump(const Duration(milliseconds: 35));

        final wrongOptionFinder = find.byKey(
          ValueKey('option_${card.question.id}_$wrongIdx'),
        );
        expect(
          find.descendant(
            of: wrongOptionFinder,
            matching: find.byType(Transform),
          ),
          findsWidgets,
        );

        await tester.pumpAndSettle();

        final palette = ErablePalette.light;
        final wrongPressable = tester.widget<ChunkyPressable>(
          find.descendant(
            of: wrongOptionFinder,
            matching: find.byType(ChunkyPressable),
          ),
        );
        expect(wrongPressable.borderColor, palette.ink);
        expect(wrongPressable.color, isNot(palette.blush));
        expect(wrongPressable.color, isNot(palette.successSoft));
        expect(
          find.descendant(
            of: find.byType(QuestionCard),
            matching: find.byIcon(Icons.check_rounded),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: find.byType(QuestionCard),
            matching: find.byIcon(Icons.close_rounded),
          ),
          findsNothing,
        );
        expect(find.byType(MapleLeafBurst), findsNothing);
        expect(soundBackend.played, [FeedbackCue.tap]);

        // 2. Switch to the CORRECT answer: still purely neutral, no green or correct() sound.
        await tester.tap(find.text(options[correctIdx]));
        await tester.pumpAndSettle();

        final correctOptionFinder = find.byKey(
          ValueKey('option_${card.question.id}_$correctIdx'),
        );
        final correctPressable = tester.widget<ChunkyPressable>(
          find.descendant(
            of: correctOptionFinder,
            matching: find.byType(ChunkyPressable),
          ),
        );
        expect(correctPressable.borderColor, palette.ink);
        expect(correctPressable.color, isNot(palette.successSoft));
        expect(
          find.descendant(
            of: find.byType(QuestionCard),
            matching: find.byIcon(Icons.check_rounded),
          ),
          findsNothing,
        );
        expect(soundBackend.played, [FeedbackCue.tap, FeedbackCue.tap]);
        expect(soundBackend.played, isNot(contains(FeedbackCue.correct)));
        expect(soundBackend.played, isNot(contains(FeedbackCue.wrong)));
      },
    );

    testWidgets(
      'timer badge pulses gently in red during the last 5 minutes and stops when animations are disabled',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'settings_onboarding_completed': true,
        });
        final prefs = await SharedPreferences.getInstance();
        final repo = QuestionRepository.fromQuestions(_examQuestions(25));
        var now = DateTime(2026, 5, 1, 10, 0);

        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            questionRepositoryProvider.overrideWith((ref) async => repo),
            examClockProvider.overrideWithValue(() => now),
            examRandomProvider.overrideWithValue(Random(2)),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const CitizenshipApp(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Examen blanc'));
        await tester.tap(find.text('Examen blanc'));
        await tester.pumpAndSettle();

        // Start exam without periodic timer so we control clock manually.
        container
            .read(examControllerProvider.notifier)
            .startExam(startTimer: false);
        await tester.pumpAndSettle();

        // At 45:00 remaining: not low time -> no scale transform wrapping badge.
        expect(find.text('45:00'), findsOneWidget);
        expect(
          find.ancestor(
            of: find.byKey(const Key('exam_timer_badge')),
            matching: find.byType(Transform),
          ),
          findsNothing,
        );

        // Advance to 04:00 remaining (last 5 minutes) -> pulsing red badge.
        now = now.add(const Duration(minutes: 41));
        container.read(examControllerProvider.notifier).syncClock();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 475));

        expect(find.text('04:00'), findsOneWidget);
        final pulseTransforms = tester.widgetList<Transform>(
          find.ancestor(
            of: find.byKey(const Key('exam_timer_badge')),
            matching: find.byType(Transform),
          ),
        );
        expect(pulseTransforms, isNotEmpty);
        expect(
          pulseTransforms.first.transform.getMaxScaleOnAxis(),
          greaterThan(1.005),
        );

        // Disable animations -> pulse stops immediately.
        await container
            .read(settingsProvider.notifier)
            .setAnimationsEnabled(false);
        await tester.pump();

        expect(
          find.ancestor(
            of: find.byKey(const Key('exam_timer_badge')),
            matching: find.byType(Transform),
          ),
          findsNothing,
        );
      },
    );
  });

  group('ExamResultScreen passed and failed outcomes', () {
    Future<({ProviderContainer container, _RecordingSoundBackend soundBackend})>
    pumpExamResult(
      WidgetTester tester, {
      required int correctCount,
      String languageCode = 'fr',
    }) async {
      SharedPreferences.setMockInitialValues({
        'settings_onboarding_completed': true,
        'settings_language': languageCode,
      });
      final prefs = await SharedPreferences.getInstance();
      final pool = _examQuestions(25);
      final repo = QuestionRepository.fromQuestions(pool);
      final soundBackend = _RecordingSoundBackend();
      final now = DateTime(2026, 5, 1, 10, 0);

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          questionRepositoryProvider.overrideWith((ref) async => repo),
          examClockProvider.overrideWithValue(() => now),
          examRandomProvider.overrideWithValue(Random(9)),
          feedbackServiceProvider.overrideWith((ref) {
            final service = FeedbackService(
              readSettings: () => ref.read(settingsProvider),
              soundBackend: soundBackend,
              hapticRunner: (_) async {},
            );
            ref.onDispose(service.dispose);
            return service;
          }),
        ],
      );
      addTearDown(container.dispose);

      await container.read(questionRepositoryProvider.future);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const CitizenshipApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.text(languageCode == 'en' ? 'Mock Exam' : 'Examen blanc'),
      );
      await tester.tap(
        find.text(languageCode == 'en' ? 'Mock Exam' : 'Examen blanc'),
      );
      await tester.pumpAndSettle();

      final controller = container.read(examControllerProvider.notifier);
      controller.startExam(startTimer: false);
      final questions = container.read(examControllerProvider).questions;
      for (var i = 0; i < questions.length; i++) {
        controller.goToQuestion(i);
        final correctIdx = questions[i].correctIndex;
        controller.selectAnswer(
          i < correctCount ? correctIdx : (correctIdx + 1) % 4,
        );
      }

      await controller.finishExam();
      await tester.pump();

      return (container: container, soundBackend: soundBackend);
    }

    testWidgets(
      'passed exam (>= 15/20) animates score from 0, shows 15/20 threshold gauge, beaver win(), success() sound and leaf rain',
      (tester) async {
        final (:soundBackend, container: _) = await pumpExamResult(
          tester,
          correctCount: 16,
        );

        // Immediately after navigation, score counter starts at 0 / 20 and leaf rain is active.
        expect(find.text('0 / 20'), findsOneWidget);
        expect(find.byKey(const Key('exam_result_leaf_rain')), findsOneWidget);
        expect(
          find.byKey(const Key('exam_result_threshold_gauge')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('exam_result_threshold_marker')),
          findsOneWidget,
        );
        expect(find.text('Seuil de réussite : 15/20'), findsOneWidget);
        expect(find.text('15/20'), findsOneWidget);
        expect(soundBackend.played, [FeedbackCue.success]);

        await tester.pumpAndSettle();

        expect(find.text('16 / 20'), findsOneWidget);
        expect(find.text('Examen réussi !'), findsOneWidget);
        expect(find.byKey(const Key('exam_result_bubble')), findsOneWidget);
        expect(find.text('Réussi !'), findsOneWidget);
        expect(
          find.text(
            "16 sur 20, il en fallait 15. Continuez comme ça jusqu'au jour J.",
          ),
          findsOneWidget,
        );

        final beaver = tester.widget<BeaverMascot>(find.byType(BeaverMascot));
        expect(beaver.size, 84);
        expect(beaver.controller?.lastAction, BeaverAction.win);
      },
    );

    testWidgets(
      'failed exam (< 15/20) triggers beaver think(), shows localized encouragement, and plays no victory sound or leaf rain',
      (tester) async {
        final (:soundBackend, container: _) = await pumpExamResult(
          tester,
          correctCount: 12,
          languageCode: 'fr',
        );

        expect(find.text('0 / 20'), findsOneWidget);
        expect(find.byKey(const Key('exam_result_leaf_rain')), findsNothing);
        expect(soundBackend.played, isNot(contains(FeedbackCue.success)));

        await tester.pumpAndSettle();

        expect(find.text('12 / 20'), findsOneWidget);
        expect(find.text('Examen non réussi'), findsOneWidget);
        expect(find.text('Seuil de réussite : 15/20'), findsOneWidget);
        expect(find.byKey(const Key('exam_result_bubble')), findsOneWidget);
        expect(find.text('Pas encore.'), findsOneWidget);
        expect(
          find.text(
            'Continuez vos révisions : consultez la correction ci-dessous pour cibler vos points à travailler.',
          ),
          findsOneWidget,
        );

        final beaver = tester.widget<BeaverMascot>(find.byType(BeaverMascot));
        expect(beaver.size, 84);
        expect(beaver.controller?.lastAction, BeaverAction.think);
      },
    );

    testWidgets('bubble adapts to the gap to the pass mark', (tester) async {
      await pumpExamResult(tester, correctCount: 14, languageCode: 'fr');
      await tester.pumpAndSettle();
      expect(find.text('Si près du but !'), findsOneWidget);
      expect(
        find.text(
          'Il manquait une seule bonne réponse. La correction ci-dessous montre laquelle revoir.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('bubble flags a pass with no margin', (tester) async {
      await pumpExamResult(tester, correctCount: 15, languageCode: 'en');
      await tester.pumpAndSettle();
      expect(find.text('Passed, just!'), findsOneWidget);
    });

    testWidgets(
      'failed exam in English displays localized English encouragement and threshold mark',
      (tester) async {
        await pumpExamResult(tester, correctCount: 10, languageCode: 'en');
        await tester.pumpAndSettle();

        expect(find.text('10 / 20'), findsOneWidget);
        expect(find.text('Pass mark: 15/20'), findsOneWidget);
        expect(
          find.text(
            'Keep studying: review your answers below to focus on the topics you missed.',
          ),
          findsOneWidget,
        );
      },
    );
  });
}
