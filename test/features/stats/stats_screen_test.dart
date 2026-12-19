import 'dart:convert';

import 'package:gocitcan/core/data/question_repository.dart';
import 'package:gocitcan/core/models/question.dart';
import 'package:gocitcan/core/progress/progress_models.dart';
import 'package:gocitcan/core/settings/settings_provider.dart';
import 'package:gocitcan/core/theme/app_theme.dart';
import 'package:gocitcan/features/stats/stats_screen.dart';
import 'package:gocitcan/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const List<Question> _sampleQuestions = [
  Question(
    id: 1,
    type: QuestionType.multipleChoice,
    theme: 'histoire',
    province: null,
    scope: Scope.national,
    questionFr: 'En quelle année a eu lieu la Confédération ?',
    questionEn: 'In what year did Confederation take place?',
    optionsFr: ['1867', '1763', '1812', '1982'],
    optionsEn: ['1867', '1763', '1812', '1982'],
    correctIndex: 0,
    explanationFr: 'L\'Acte de l\'Amérique du Nord britannique date de 1867.',
    explanationEn: 'The British North America Act was passed in 1867.',
    timeSensitive: false,
  ),
  Question(
    id: 2,
    type: QuestionType.multipleChoice,
    theme: 'gouvernement',
    province: null,
    scope: Scope.national,
    questionFr: 'Quelle est la capitale du Canada ?',
    questionEn: 'What is the capital of Canada?',
    optionsFr: ['Ottawa', 'Toronto', 'Montréal', 'Vancouver'],
    optionsEn: ['Ottawa', 'Toronto', 'Montreal', 'Vancouver'],
    correctIndex: 0,
    explanationFr: 'Ottawa a été choisie par la reine Victoria en 1857.',
    explanationEn: 'Ottawa was chosen by Queen Victoria in 1857.',
    timeSensitive: false,
  ),
  Question(
    id: 3,
    type: QuestionType.trueFalse,
    theme: 'geographie',
    province: null,
    scope: Scope.national,
    questionFr: 'Le Canada compte dix provinces et trois territoires.',
    questionEn: 'Canada has ten provinces and three territories.',
    optionsFr: ['Vrai', 'Faux'],
    optionsEn: ['True', 'False'],
    correctIndex: 0,
    explanationFr: null,
    explanationEn: null,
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
      home: const StatsScreen(),
    ),
  );
}

void main() {
  group('StatsScreen', () {
    testWidgets('renders empty state when no progress exists', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(_buildTestApp(prefs: prefs));
      await tester.pumpAndSettle();

      expect(find.text('Statistiques'), findsOneWidget);
      expect(find.text('Aucune activité pour le moment'), findsOneWidget);
      expect(find.text('Réinitialiser la progression'), findsNothing);
    });

    testWidgets(
      'renders populated stats, theme bars, and exam history without a reset action',
      (tester) async {
        final statsJson = jsonEncode({
          '1': const QuestionStat(
            questionId: 1,
            seenCount: 2,
            correctCount: 2,
            lastCorrect: true,
          ).toJson(),
          '2': const QuestionStat(
            questionId: 2,
            seenCount: 1,
            correctCount: 0,
            lastCorrect: false,
          ).toJson(),
        });

        final examsJson = jsonEncode([
          ExamResult(
            date: DateTime.utc(2026, 12, 16, 15, 30),
            score: 17,
            total: 20,
            duration: const Duration(minutes: 14),
            wrongQuestionIds: const [2, 5, 8],
          ).toJson(),
          ExamResult(
            date: DateTime.utc(2026, 12, 10, 10, 0),
            score: 12,
            total: 20,
            duration: const Duration(minutes: 18),
            wrongQuestionIds: const [1, 2, 3, 4, 5, 6, 7, 8],
          ).toJson(),
        ]);

        SharedPreferences.setMockInitialValues({
          'progress_stats_v1': statsJson,
          'progress_exams_v1': examsJson,
        });
        final prefs = await SharedPreferences.getInstance();

        await tester.pumpWidget(_buildTestApp(prefs: prefs));
        await tester.pumpAndSettle();

        // Seen questions / total pool (2 out of 3) & global accuracy (2/3 = 67%).
        expect(find.text('2 / 3'), findsOneWidget);
        expect(find.text('2 / 3 réponses exactes'), findsOneWidget);

        // Theme mastery labels.
        expect(find.text('Histoire'), findsOneWidget);
        expect(find.text('Gouvernement'), findsOneWidget);
        expect(find.text('Géographie'), findsOneWidget);
        expect(find.text('Non commencé'), findsOneWidget);

        // Exam history & trend chart.
        expect(find.text('Évolution des derniers scores'), findsOneWidget);
        expect(find.text('17 / 20 (85 %)'), findsOneWidget);
        expect(find.text('Réussi'), findsOneWidget);
        expect(find.text('12 / 20 (60 %)'), findsOneWidget);
        expect(find.text('Échoué'), findsOneWidget);

        // The stats screen no longer offers a reset action (kept in Settings).
        expect(find.text('Réinitialiser la progression'), findsNothing);
        expect(find.byIcon(Icons.delete_outline), findsNothing);
      },
    );

    testWidgets('supports English localization', (tester) async {
      final statsJson = jsonEncode({
        '1': const QuestionStat(
          questionId: 1,
          seenCount: 1,
          correctCount: 1,
          lastCorrect: true,
        ).toJson(),
      });

      SharedPreferences.setMockInitialValues({
        'settings_language': 'en',
        'progress_stats_v1': statsJson,
      });
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        _buildTestApp(prefs: prefs, locale: const Locale('en')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Statistics'), findsOneWidget);
      expect(find.text('Overview'), findsOneWidget);
      expect(find.text('History'), findsOneWidget);
      expect(find.text('No mock exams taken yet.'), findsOneWidget);
    });
  });
}
