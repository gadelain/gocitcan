import 'dart:math';

import 'package:gocitcan/app.dart';
import 'package:gocitcan/core/data/question_repository.dart';
import 'package:gocitcan/core/models/question.dart';
import 'package:gocitcan/core/progress/progress_provider.dart';
import 'package:gocitcan/core/settings/settings_provider.dart';
import 'package:gocitcan/features/exam/exam_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<Question> _buildExamQuestions(int count) {
  return [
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
}

void main() {
  testWidgets(
    'Full mock exam flow: intro -> active exam -> confirm finish -> result',
    (tester) async {
      SharedPreferences.setMockInitialValues({'onboarding_completed': true});
      final prefs = await SharedPreferences.getInstance();
      final repo = QuestionRepository.fromQuestions(_buildExamQuestions(25));
      var now = DateTime(2026, 2, 1, 9, 0, 0);

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          questionRepositoryProvider.overrideWith((ref) async => repo),
          examClockProvider.overrideWithValue(() => now),
          examRandomProvider.overrideWithValue(Random(7)),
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

      // Open Mock Exam from Home
      await tester.ensureVisible(find.text('Examen blanc'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Examen blanc'));
      await tester.pumpAndSettle();

      // Verify intro screen: rules, unspecified province, link to settings
      expect(find.text('Examen blanc officiel'), findsOneWidget);
      expect(find.text('20 questions tirées au hasard'), findsOneWidget);
      expect(find.text('45 minutes chronométrées'), findsOneWidget);
      expect(find.text('Non précisée'), findsOneWidget);
      expect(find.text('Choisir dans les réglages'), findsOneWidget);

      // Start exam
      await tester.scrollUntilVisible(
        find.text("Commencer l'examen"),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text("Commencer l'examen"));
      await tester.pumpAndSettle();

      // Verify active exam UI: progress, timer, 20 pills, no explanation shown
      expect(find.text('Question 1 / 20'), findsOneWidget);
      expect(find.text('45:00'), findsOneWidget);

      // Answer Q1 and verify no immediate feedback/explanation is shown
      final firstQuestion = container
          .read(examControllerProvider)
          .questions
          .first;
      final firstOptionText = firstQuestion.options('fr').first;
      await tester.tap(find.text(firstOptionText));
      await tester.pumpAndSettle();
      expect(find.text('Explication'), findsNothing);
      expect(find.text('1 / 20 répondues'), findsOneWidget);

      // Flag Q1
      await tester.tap(find.text('Marquer'));
      await tester.pumpAndSettle();
      expect(container.read(examControllerProvider).isCurrentFlagged, isTrue);
      expect(find.text('Marquée'), findsAtLeastNWidgets(1));

      // Navigate with Next, Previous, and Pill 5 (index 4)
      await tester.tap(find.text('Suivant'));
      await tester.pumpAndSettle();
      expect(find.text('Question 2 / 20'), findsOneWidget);

      await tester.tap(find.text('Précédent'));
      await tester.pumpAndSettle();
      expect(find.text('Question 1 / 20'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const Key('exam_pill_19')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const Key('exam_pill_0')), findsOneWidget);
      expect(find.byKey(const Key('exam_pill_19')), findsOneWidget);
      await tester.tap(find.byKey(const Key('exam_pill_4')));
      await tester.pumpAndSettle();
      expect(find.text('Question 5 / 20'), findsOneWidget);

      // Advance clock by 2 minutes and finish exam -> confirmation dialog for unanswered
      now = now.add(const Duration(minutes: 2));
      await tester.tap(find.text('Terminer'));
      await tester.pumpAndSettle();

      expect(find.text("Terminer l'examen ?"), findsOneWidget);
      expect(
        find.textContaining('19 question(s) sans réponse'),
        findsOneWidget,
      );

      // Confirm finish -> navigates to /exam/result
      await tester.tap(find.text('Terminer quand même'));
      await tester.pumpAndSettle();

      // Verify result screen
      expect(find.text("Résultat de l'examen"), findsOneWidget);
      expect(find.text('Examen non réussi'), findsOneWidget);
      expect(find.text('02:00'), findsOneWidget);
      expect(find.text('Correction détaillée'), findsOneWidget);
      expect(find.text('Nouvel examen'), findsOneWidget);
      expect(find.text('Accueil'), findsOneWidget);

      // Verify progress persistence
      final progress = container.read(progressProvider);
      expect(progress.examHistory.length, 1);
      expect(progress.stats.length, 20);
    },
  );
}
