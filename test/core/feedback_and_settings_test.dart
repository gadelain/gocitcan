import 'dart:async';
import 'dart:math';

import 'package:gocitcan/core/data/question_repository.dart';
import 'package:gocitcan/core/feedback/feedback_service.dart';
import 'package:gocitcan/core/models/question.dart';
import 'package:gocitcan/core/settings/app_settings.dart';
import 'package:gocitcan/core/settings/settings_provider.dart';
import 'package:gocitcan/core/theme/app_theme.dart';
import 'package:gocitcan/core/widgets/maple_leaf_particles.dart';
import 'package:gocitcan/core/widgets/question_card.dart';
import 'package:gocitcan/features/practice/practice_models.dart';
import 'package:gocitcan/features/practice/practice_quiz_screen.dart';
import 'package:gocitcan/features/settings/settings_screen.dart';
import 'package:gocitcan/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Bundle sans aucun asset : simule des fichiers son absents.
class _EmptyAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      throw FlutterError('Asset absent : $key');
}

class _RecordingSoundBackend implements FeedbackSoundBackend {
  final List<FeedbackCue> played = [];
  bool disposed = false;

  @override
  Future<bool> preload(FeedbackCue cue) async => true;

  @override
  Future<void> play(FeedbackCue cue) async {
    played.add(cue);
  }

  @override
  Future<void> dispose() async {
    disposed = true;
  }
}

List<Question> _fiveQuestions() => [
  for (var i = 1; i <= 5; i++)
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
      explanationFr:
          'Explication détaillée pour la question $i. '
          '${i == 1 ? List.filled(25, 'Détail historique supplémentaire sur la Confédération canadienne.').join(' ') : ''}',
      explanationEn: 'Detailed explanation for question $i.',
      timeSensitive: false,
    ),
];

Future<Widget> _wrapQuiz({
  required List<Question> questions,
  Map<String, Object> initialPrefs = const {},
  List<Override> extraOverrides = const [],
  Widget? mascot,
  PracticeMascotBuilder? mascotBuilder,
  bool disableSystemAnimations = false,
}) async {
  SharedPreferences.setMockInitialValues(initialPrefs);
  final prefs = await SharedPreferences.getInstance();

  Widget app = MaterialApp(
    theme: AppTheme.light(),
    locale: const Locale('fr'),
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
      mascot: mascot,
      mascotBuilder: mascotBuilder,
    ),
  );

  if (disableSystemAnimations) {
    app = MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: app,
    );
  }

  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      questionRepositoryProvider.overrideWith(
        (ref) async => QuestionRepository.fromQuestions(questions),
      ),
      ...extraOverrides,
    ],
    child: app,
  );
}

void main() {
  group('FeedbackService', () {
    test('ignores missing sound assets without throwing', () async {
      final service = FeedbackService(
        readSettings: () => const AppSettings(),
        hapticRunner: (_) async {},
        assetBundle: _EmptyAssetBundle(),
      );

      await expectLater(service.preload(), completes);
      await expectLater(service.tap(), completes);
      await expectLater(service.correct(), completes);
      await expectLater(service.wrong(), completes);
      await expectLater(service.success(), completes);
      await expectLater(service.dispose(), completes);
    });

    test('respects soundsEnabled and hapticsEnabled settings', () async {
      var settings = const AppSettings(
        soundsEnabled: true,
        hapticsEnabled: true,
      );
      final backend = _RecordingSoundBackend();
      final haptics = <FeedbackCue>[];

      final service = FeedbackService(
        readSettings: () => settings,
        soundBackend: backend,
        hapticRunner: (cue) async => haptics.add(cue),
      );

      await service.tap();
      await service.correct();
      expect(backend.played, [FeedbackCue.tap, FeedbackCue.correct]);
      expect(haptics, [FeedbackCue.tap, FeedbackCue.correct]);

      settings = settings.copyWith(soundsEnabled: false);
      await service.wrong();
      expect(backend.played, [FeedbackCue.tap, FeedbackCue.correct]);
      expect(haptics, [
        FeedbackCue.tap,
        FeedbackCue.correct,
        FeedbackCue.wrong,
      ]);

      settings = settings.copyWith(hapticsEnabled: false);
      await service.success();
      expect(backend.played, [FeedbackCue.tap, FeedbackCue.correct]);
      expect(haptics, [
        FeedbackCue.tap,
        FeedbackCue.correct,
        FeedbackCue.wrong,
      ]);

      await service.dispose();
      expect(backend.disposed, isTrue);
    });
  });

  group('SettingsScreen feedback switches', () {
    testWidgets('persists Animations, Sons and Vibrations toggles', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            theme: AppTheme.light(),
            locale: const Locale('fr'),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const Key('settings_haptics_switch')),
        200,
      );
      await tester.pumpAndSettle();

      expect(find.text('Animations'), findsOneWidget);
      expect(find.text('Sons'), findsOneWidget);
      expect(find.text('Vibrations'), findsOneWidget);

      expect(
        tester
            .widget<SwitchListTile>(
              find.byKey(const Key('settings_animations_switch')),
            )
            .value,
        isTrue,
      );

      await tester.tap(find.byKey(const Key('settings_animations_switch')));
      await tester.tap(find.byKey(const Key('settings_sounds_switch')));
      await tester.tap(find.byKey(const Key('settings_haptics_switch')));
      await tester.pumpAndSettle();

      expect(prefs.getBool('settings_animations_enabled'), isFalse);
      expect(prefs.getBool('settings_sounds_enabled'), isFalse);
      expect(prefs.getBool('settings_haptics_enabled'), isFalse);
    });
  });

  group('PracticeQuizScreen Duolingo-style feedback', () {
    testWidgets(
      'bonne réponse affiche le bandeau succès avec bouton Continuer',
      (tester) async {
        await tester.pumpWidget(await _wrapQuiz(questions: _fiveQuestions()));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('practice_feedback_banner')), findsNothing);

        final card = tester.widget<QuestionCard>(find.byType(QuestionCard));
        final rightLabel = card.question.options(
          'fr',
        )[card.question.correctIndex];
        await tester.tap(find.text(rightLabel));
        await tester.pumpAndSettle();

        final bannerFinder = find.byKey(const Key('practice_feedback_banner'));
        expect(bannerFinder, findsOneWidget);
        expect(
          find.descendant(of: bannerFinder, matching: find.text('Continuer')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: bannerFinder,
            matching: find.byIcon(Icons.check_circle_rounded),
          ),
          findsOneWidget,
        );
        // Drapeau de signalement collé à droite du titre du bandeau.
        expect(
          find.descendant(
            of: bannerFinder,
            matching: find.byKey(Key('report_button_${card.question.id}')),
          ),
          findsOneWidget,
        );
        // L'explication ne s'affiche pas dans la carte.
        expect(
          find.descendant(
            of: find.byType(QuestionCard),
            matching: find.text('Explication'),
          ),
          findsNothing,
        );
      },
    );

    testWidgets(
      'mauvaise réponse affiche la bonne réponse et une longue explication dans le bandeau sans overflow',
      (tester) async {
        await tester.pumpWidget(await _wrapQuiz(questions: _fiveQuestions()));
        await tester.pumpAndSettle();

        final card = tester.widget<QuestionCard>(find.byType(QuestionCard));
        final options = card.question.options('fr');
        final wrongIndex = (card.question.correctIndex + 1) % options.length;
        final correctText = options[card.question.correctIndex];
        final explanationText = card.question.explanation('fr')!;

        await tester.tap(find.text(options[wrongIndex]));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final bannerFinder = find.byKey(const Key('practice_feedback_banner'));
        expect(bannerFinder, findsOneWidget);
        expect(
          find.descendant(
            of: bannerFinder,
            matching: find.text('Mauvaise réponse'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: bannerFinder,
            matching: find.text('La bonne réponse : $correctText'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: bannerFinder,
            matching: find.text(explanationText),
          ),
          findsOneWidget,
        );
        // L'explication n'est plus affichée dans QuestionCard.
        expect(
          find.descendant(
            of: find.byType(QuestionCard),
            matching: find.text(explanationText),
          ),
          findsNothing,
        );
      },
    );

    testWidgets(
      'série ×3 apparaît après 3 bonnes réponses, disparaît sur erreur, et expose flux + mascotte',
      (tester) async {
        final recordedEvents = <PracticeAnswerEvent>[];
        StreamSubscription<PracticeAnswerEvent>? sub;
        var lastMascotStreak = -1;

        await tester.pumpWidget(
          await _wrapQuiz(
            questions: _fiveQuestions(),
            mascotBuilder: (context, streak, events) {
              lastMascotStreak = streak;
              sub ??= events.listen(recordedEvents.add);
              return Container(
                key: const Key('test_mascot_slot'),
                width: 40,
                height: 40,
                alignment: Alignment.center,
                child: Text('M$streak'),
              );
            },
          ),
        );
        addTearDown(() async => sub?.cancel());
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('test_mascot_slot')), findsOneWidget);
        expect(find.byKey(const Key('practice_streak_badge')), findsNothing);

        Future<void> answerCurrent({required bool correct}) async {
          final card = tester.widget<QuestionCard>(find.byType(QuestionCard));
          final options = card.question.options('fr');
          final idx = correct
              ? card.question.correctIndex
              : (card.question.correctIndex + 1) % options.length;
          await tester.tap(find.text(options[idx]));
          await tester.pumpAndSettle();
        }

        // Question 1 : bonne (série = 1 -> pas encore de pastille).
        await answerCurrent(correct: true);
        expect(find.byKey(const Key('practice_streak_badge')), findsNothing);
        expect(lastMascotStreak, 1);
        await tester.tap(find.byKey(const Key('practice_next_button')));
        await tester.pumpAndSettle();

        // Question 2 : bonne (série = 2 -> pas encore de pastille).
        await answerCurrent(correct: true);
        expect(find.byKey(const Key('practice_streak_badge')), findsNothing);
        expect(lastMascotStreak, 2);
        await tester.tap(find.byKey(const Key('practice_next_button')));
        await tester.pumpAndSettle();

        // Question 3 : bonne (série = 3 -> pastille ×3 visible !).
        await answerCurrent(correct: true);
        expect(find.byKey(const Key('practice_streak_badge')), findsOneWidget);
        expect(find.text('×3'), findsOneWidget);
        expect(lastMascotStreak, 3);
        await tester.tap(find.byKey(const Key('practice_next_button')));
        await tester.pumpAndSettle();

        // Question 4 : mauvaise (série = 0 -> pastille disparaît).
        await answerCurrent(correct: false);
        expect(find.byKey(const Key('practice_streak_badge')), findsNothing);
        expect(lastMascotStreak, 0);

        // Vérifie aussi l'API exposée par PracticeQuizScreenState.
        final state = tester.state<PracticeQuizScreenState>(
          find.byType(PracticeQuizScreen),
        );
        expect(state.streak, 0);
        expect(state.lastAnswerEvent, PracticeAnswerEvent.wrong);
        expect(
          recordedEvents,
          containsAllInOrder([
            PracticeAnswerEvent.tap,
            PracticeAnswerEvent.correct,
            PracticeAnswerEvent.idle,
            PracticeAnswerEvent.tap,
            PracticeAnswerEvent.correct,
            PracticeAnswerEvent.idle,
            PracticeAnswerEvent.tap,
            PracticeAnswerEvent.correct,
            PracticeAnswerEvent.idle,
            PracticeAnswerEvent.tap,
            PracticeAnswerEvent.wrong,
          ]),
        );
      },
    );

    testWidgets(
      'animations coupées quand le réglage Animations est désactivé (aucune particule ni délai)',
      (tester) async {
        final backend = _RecordingSoundBackend();
        await tester.pumpWidget(
          await _wrapQuiz(
            questions: _fiveQuestions().take(2).toList(),
            initialPrefs: const {'settings_animations_enabled': false},
            extraOverrides: [
              feedbackServiceProvider.overrideWith((ref) {
                final service = FeedbackService(
                  readSettings: () => ref.read(settingsProvider),
                  soundBackend: backend,
                  hapticRunner: (_) async {},
                );
                ref.onDispose(service.dispose);
                return service;
              }),
            ],
          ),
        );
        await tester.pumpAndSettle();

        // Q1 : bonne réponse -> aucune particule MapleLeafBurst, bandeau
        // visible immédiatement en un seul pump().
        final card1 = tester.widget<QuestionCard>(find.byType(QuestionCard));
        final right1 = card1.question.options(
          'fr',
        )[card1.question.correctIndex];
        await tester.tap(find.text(right1));
        await tester.pump();

        expect(find.byType(MapleLeafBurst), findsNothing);
        expect(
          find.byKey(const Key('practice_feedback_banner')),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('practice_next_button')));
        await tester.pump();

        // Q2 : bonne réponse (score 2/2 = 100 % >= 75 %) -> résumé sans pluie
        // de feuilles car animations désactivées, mais success() joué.
        final card2 = tester.widget<QuestionCard>(find.byType(QuestionCard));
        final right2 = card2.question.options(
          'fr',
        )[card2.question.correctIndex];
        await tester.tap(find.text(right2));
        await tester.pump();
        await tester.tap(find.byKey(const Key('practice_next_button')));
        await tester.pumpAndSettle();

        expect(find.text('2 / 2 (100 %)'), findsOneWidget);
        expect(find.byType(MapleLeafRain), findsNothing);
        expect(backend.played, contains(FeedbackCue.success));
      },
    );

    testWidgets(
      'résumé >= 75 % avec animations actives joue success() et affiche la pluie de feuilles',
      (tester) async {
        final backend = _RecordingSoundBackend();
        await tester.pumpWidget(
          await _wrapQuiz(
            questions: _fiveQuestions().take(1).toList(),
            extraOverrides: [
              feedbackServiceProvider.overrideWith((ref) {
                final service = FeedbackService(
                  readSettings: () => ref.read(settingsProvider),
                  soundBackend: backend,
                  hapticRunner: (_) async {},
                );
                ref.onDispose(service.dispose);
                return service;
              }),
            ],
          ),
        );
        await tester.pumpAndSettle();

        final card = tester.widget<QuestionCard>(find.byType(QuestionCard));
        final right = card.question.options('fr')[card.question.correctIndex];
        await tester.tap(find.text(right));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('practice_next_button')));
        await tester.pump();

        expect(
          find.byKey(const Key('practice_summary_leaf_rain')),
          findsOneWidget,
        );
        expect(backend.played, contains(FeedbackCue.success));

        await tester.pumpAndSettle();
        expect(find.text('1 / 1 (100 %)'), findsOneWidget);
      },
    );
  });

  group('QuestionCard compatibilité mode examen', () {
    testWidgets(
      'sans animateFeedback, conserve le comportement statique (explication, icônes, aucune particule)',
      (tester) async {
        final question = _fiveQuestions().first;
        final presented = PresentedQuestion.shuffled(question, Random(0));
        final wrongIndex = (presented.correctIndex + 1) % 4;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            locale: const Locale('fr'),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: QuestionCard(
                  question: presented,
                  languageCode: 'fr',
                  selectedIndex: wrongIndex,
                  showResult: true,
                  showExplanation: true,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.byIcon(Icons.check_rounded), findsOneWidget);
        expect(find.byIcon(Icons.close_rounded), findsOneWidget);
        expect(find.text('Explication'), findsOneWidget);
        expect(find.byType(MapleLeafBurst), findsNothing);
      },
    );
  });
}
