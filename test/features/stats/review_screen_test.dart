import 'dart:convert';

import 'package:gocitcan/core/data/question_repository.dart';
import 'package:gocitcan/core/models/question.dart';
import 'package:gocitcan/core/progress/progress_models.dart';
import 'package:gocitcan/core/settings/settings_provider.dart';
import 'package:gocitcan/core/theme/app_theme.dart';
import 'package:gocitcan/features/stats/review_screen.dart';
import 'package:gocitcan/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const List<Question> _sampleQuestions = [
  Question(
    id: 101,
    type: QuestionType.multipleChoice,
    theme: 'histoire',
    province: null,
    scope: Scope.national,
    questionFr: 'En quelle année a eu lieu la Confédération ?',
    questionEn: 'In what year did Confederation take place?',
    optionsFr: ['1867', '1763', '1812', '1982'],
    optionsEn: ['1867', '1763', '1812', '1982'],
    correctIndex: 0,
    explanationFr:
        'La Confédération canadienne a vu le jour le 1er juillet 1867.',
    explanationEn: 'Canadian Confederation was born on July 1, 1867.',
    timeSensitive: false,
  ),
  Question(
    id: 102,
    type: QuestionType.multipleChoice,
    theme: 'gouvernement',
    province: null,
    scope: Scope.national,
    questionFr: 'Quelle est la capitale du Canada ?',
    questionEn: 'What is the capital of Canada?',
    optionsFr: ['Ottawa', 'Toronto', 'Montréal', 'Vancouver'],
    optionsEn: ['Ottawa', 'Toronto', 'Montreal', 'Vancouver'],
    correctIndex: 0,
    explanationFr: 'Ottawa est la capitale nationale du Canada.',
    explanationEn: 'Ottawa is the national capital of Canada.',
    timeSensitive: false,
  ),
  Question(
    id: 103,
    type: QuestionType.trueFalse,
    theme: 'symboles',
    province: null,
    scope: Scope.national,
    questionFr: 'Le castor est un symbole officiel du Canada.',
    questionEn: 'The beaver is an official symbol of Canada.',
    optionsFr: ['Vrai', 'Faux'],
    optionsEn: ['True', 'False'],
    correctIndex: 0,
    explanationFr: 'Le castor est un emblème officiel depuis 1975.',
    explanationEn: 'The beaver has been an official emblem since 1975.',
    timeSensitive: false,
  ),
];

Widget _buildTestApp({
  required SharedPreferences prefs,
  Locale locale = const Locale('fr'),
}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      questionRepositoryProvider.overrideWith(
        (ref) async => QuestionRepository.fromQuestions(_sampleQuestions),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: const ReviewScreen(),
    ),
  );
}

void main() {
  group('ReviewScreen', () {
    testWidgets('renders empty state when there are no wrong questions', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(_buildTestApp(prefs: prefs));
      await tester.pumpAndSettle();

      expect(find.text('Révision des erreurs'), findsOneWidget);
      expect(find.text('Aucune erreur à réviser'), findsOneWidget);
      expect(find.text('S\'entraîner sur ces questions'), findsNothing);
    });

    testWidgets(
      'lists wrong questions, filters by theme, and opens answer/explanation modal on tap',
      (tester) async {
        final statsJson = jsonEncode({
          '101': const QuestionStat(
            questionId: 101,
            seenCount: 1,
            correctCount: 0,
            lastCorrect: false,
          ).toJson(),
          '102': const QuestionStat(
            questionId: 102,
            seenCount: 2,
            correctCount: 1,
            lastCorrect: false,
          ).toJson(),
          '103': const QuestionStat(
            questionId: 103,
            seenCount: 1,
            correctCount: 1,
            lastCorrect: true,
          ).toJson(),
        });

        SharedPreferences.setMockInitialValues({
          'progress_stats_v1': statsJson,
        });
        final prefs = await SharedPreferences.getInstance();

        await tester.pumpWidget(_buildTestApp(prefs: prefs));
        await tester.pumpAndSettle();

        // Only questions 101 and 102 have lastCorrect == false.
        expect(
          find.text('En quelle année a eu lieu la Confédération ?'),
          findsOneWidget,
        );
        expect(find.text('Quelle est la capitale du Canada ?'), findsOneWidget);
        expect(
          find.text('Le castor est un symbole officiel du Canada.'),
          findsNothing,
        );

        // Filter by 'Histoire (1)'.
        await tester.tap(find.text('Histoire (1)'));
        await tester.pumpAndSettle();

        expect(
          find.text('En quelle année a eu lieu la Confédération ?'),
          findsOneWidget,
        );
        expect(find.text('Quelle est la capitale du Canada ?'), findsNothing);

        // Reset filter to 'Tous (2)'.
        await tester.tap(find.text('Tous (2)'));
        await tester.pumpAndSettle();
        expect(find.text('Quelle est la capitale du Canada ?'), findsOneWidget);

        // Tap question 101 to inspect answer and explanation.
        await tester.tap(
          find.text('En quelle année a eu lieu la Confédération ?'),
        );
        await tester.pumpAndSettle();

        expect(find.text('Correction de la question'), findsOneWidget);
        expect(find.text('1867'), findsOneWidget);
        expect(
          find.text(
            'La Confédération canadienne a vu le jour le 1er juillet 1867.',
          ),
          findsOneWidget,
        );

        // Close modal.
        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();
        expect(find.text('Correction de la question'), findsNothing);
      },
    );

    testWidgets(
      'mini-quiz replays wrong questions and removes correctly answered questions from the list',
      (tester) async {
        final statsJson = jsonEncode({
          '101': const QuestionStat(
            questionId: 101,
            seenCount: 1,
            correctCount: 0,
            lastCorrect: false,
          ).toJson(),
          '102': const QuestionStat(
            questionId: 102,
            seenCount: 1,
            correctCount: 0,
            lastCorrect: false,
          ).toJson(),
        });

        SharedPreferences.setMockInitialValues({
          'progress_stats_v1': statsJson,
        });
        final prefs = await SharedPreferences.getInstance();

        await tester.pumpWidget(_buildTestApp(prefs: prefs));
        await tester.pumpAndSettle();

        // Start targeted mini-quiz on both wrong questions.
        await tester.tap(find.text('S\'entraîner sur ces questions'));
        await tester.pumpAndSettle();

        expect(find.text('Entraînement ciblé'), findsOneWidget);
        expect(find.text('Question 1 / 2'), findsOneWidget);
        expect(
          find.text('En quelle année a eu lieu la Confédération ?'),
          findsOneWidget,
        );

        // Answer Question 1 (101) correctly ('1867').
        await tester.tap(find.text('1867'));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Bonne réponse ! Cette question sort de votre liste d\'erreurs.',
          ),
          findsOneWidget,
        );

        final nextBtn = find.text('Question suivante');
        await tester.ensureVisible(nextBtn);
        await tester.tap(nextBtn);
        await tester.pumpAndSettle();

        // Question 2 (102): answer wrongly ('Toronto').
        expect(find.text('Question 2 / 2'), findsOneWidget);
        await tester.tap(find.text('Toronto'));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Réponse incorrecte. Elle reste dans votre liste à réviser.',
          ),
          findsOneWidget,
        );

        final finishBtn = find.text('Terminer');
        await tester.ensureVisible(finishBtn);
        await tester.tap(finishBtn);
        await tester.pumpAndSettle();

        // Back on review list: 101 was answered correctly and exited; 102 remains.
        expect(
          find.text('En quelle année a eu lieu la Confédération ?'),
          findsNothing,
        );
        expect(find.text('Quelle est la capitale du Canada ?'), findsOneWidget);

        // Practice remaining question 102 and answer correctly ('Ottawa').
        await tester.tap(find.text('S\'entraîner sur ces questions'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Ottawa'));
        await tester.pumpAndSettle();

        final finishBtn2 = find.text('Terminer');
        await tester.ensureVisible(finishBtn2);
        await tester.pumpAndSettle();
        await tester.tap(finishBtn2);
        await tester.pumpAndSettle();

        // All mistakes resolved -> empty state shown.
        expect(find.text('Aucune erreur à réviser'), findsOneWidget);
      },
    );
  });
}
