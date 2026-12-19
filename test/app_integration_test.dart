import 'package:gocitcan/app.dart';
import 'package:gocitcan/core/data/question_repository.dart';
import 'package:gocitcan/core/models/question.dart';
import 'package:gocitcan/core/settings/settings_provider.dart';
import 'package:gocitcan/core/widgets/question_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<Question> _buildFixtureQuestions() {
  return [
    // 8 national multiple-choice questions across several themes.
    for (var i = 1; i <= 8; i++)
      Question(
        id: i,
        type: QuestionType.multipleChoice,
        theme: kQuestionThemes[(i - 1) % 8],
        province: null,
        scope: Scope.national,
        questionFr: 'Question nationale $i : Quelle est la bonne réponse ?',
        questionEn: 'National question $i: What is the right answer?',
        optionsFr: [
          'Bonne réponse $i',
          'Mauvaise A $i',
          'Mauvaise B $i',
          'Mauvaise C $i',
        ],
        optionsEn: [
          'Right answer $i',
          'Wrong A $i',
          'Wrong B $i',
          'Wrong C $i',
        ],
        correctIndex: 0,
        explanationFr: i.isEven ? 'Explication pour la question $i.' : null,
        explanationEn: i.isEven ? 'Explanation for question $i.' : null,
        timeSensitive: i == 1,
      ),
    // 2 Quebec provincial questions (including 1 true_false with empty explanation).
    const Question(
      id: 9,
      type: QuestionType.trueFalse,
      theme: 'province',
      province: 'Quebec',
      scope: Scope.provincial,
      questionFr: 'La capitale du Québec est Québec.',
      questionEn: 'The capital of Quebec is Quebec City.',
      optionsFr: ['Vrai', 'Faux'],
      optionsEn: ['True', 'False'],
      correctIndex: 0,
      explanationFr: null,
      explanationEn: null,
      timeSensitive: false,
    ),
    const Question(
      id: 10,
      type: QuestionType.multipleChoice,
      theme: 'province',
      province: 'Quebec',
      scope: Scope.provincial,
      questionFr: 'Quel fleuve traverse le Québec ?',
      questionEn: 'Which river flows through Quebec?',
      optionsFr: ['Saint-Laurent', 'Fraser', 'Mackenzie', 'Yukon'],
      optionsEn: ['St. Lawrence', 'Fraser', 'Mackenzie', 'Yukon'],
      correctIndex: 0,
      explanationFr: 'Le fleuve Saint-Laurent traverse le Québec.',
      explanationEn: 'The St. Lawrence River flows through Quebec.',
      timeSensitive: false,
    ),
    // 1 Ontario provincial question (must be excluded when Quebec is selected).
    const Question(
      id: 11,
      type: QuestionType.multipleChoice,
      theme: 'province',
      province: 'Ontario',
      scope: Scope.provincial,
      questionFr: 'Question Ontario uniquement',
      questionEn: 'Ontario only question',
      optionsFr: ['Toronto', 'Ottawa', 'London', 'Hamilton'],
      optionsEn: ['Toronto', 'Ottawa', 'London', 'Hamilton'],
      correctIndex: 0,
      explanationFr: null,
      explanationEn: null,
      timeSensitive: false,
    ),
    // 1 municipal question (must be excluded by default).
    const Question(
      id: 12,
      type: QuestionType.multipleChoice,
      theme: 'gouvernement',
      province: 'Quebec',
      scope: Scope.municipal,
      questionFr: 'Question municipale exclue par défaut',
      questionEn: 'Municipal question excluded by default',
      optionsFr: ['Maire', 'Député', 'Sénateur', 'Gouverneur'],
      optionsEn: ['Mayor', 'MP', 'Senator', 'Governor'],
      correctIndex: 0,
      explanationFr: null,
      explanationEn: null,
      timeSensitive: false,
    ),
  ];
}

void main() {
  testWidgets(
    'Full app flow: home -> settings (Quebec) -> practice 10 questions -> stats shows progress -> review clears mistakes',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'settings_onboarding_completed': true,
      });
      final prefs = await SharedPreferences.getInstance();
      final repo = QuestionRepository.fromQuestions(_buildFixtureQuestions());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            questionRepositoryProvider.overrideWith((ref) async => repo),
          ],
          child: const CitizenshipApp(),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Home screen: initially no province -> 8 national questions only.
      expect(find.text('Banque active : 8 questions'), findsOneWidget);
      expect(find.text('Aucune erreur à revoir'), findsOneWidget);

      // Tapping disabled review card keeps us on Home.
      await tester.tap(find.byKey(const Key('home_review_card')));
      await tester.pumpAndSettle();
      expect(find.text('Pratique par thème'), findsOneWidget);

      // 2. Navigate to Settings and select province Quebec.
      await tester.tap(find.byIcon(Icons.settings_outlined).first);
      await tester.pumpAndSettle();
      expect(find.text('Réglages'), findsOneWidget);

      await tester.tap(find.byType(DropdownButtonFormField<String?>));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Quebec'),
        150,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Quebec').last);
      await tester.pumpAndSettle();

      // Back to Home: pool should now be 10 (8 national + 2 Quebec; Ontario & municipal excluded).
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Banque active : 10 questions'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('home_province_chip')),
          matching: find.text('Quebec'),
        ),
        findsOneWidget,
      );

      // 3. Navigate to Practice and start a 10-question session.
      await tester.tap(find.text('Pratique par thème'));
      await tester.pumpAndSettle();
      expect(find.text('Commencer (10)'), findsOneWidget);

      await tester.tap(find.byKey(const Key('practice_start_button')));
      await tester.pumpAndSettle();

      // Answer all 10 questions: first 9 correct, last 1 wrong.
      for (var i = 0; i < 10; i++) {
        expect(find.text('Question ${i + 1} / 10'), findsOneWidget);
        final card = tester.widget<QuestionCard>(find.byType(QuestionCard));
        final options = card.question.options('fr');
        final targetIndex = i < 9
            ? card.question.correctIndex
            : (card.question.correctIndex + 1) % options.length;

        final optionFinder = find.text(options[targetIndex]);
        await tester.ensureVisible(optionFinder);
        await tester.tap(optionFinder);
        await tester.pumpAndSettle();

        final nextBtn = find.byKey(const Key('practice_next_button'));
        await tester.ensureVisible(nextBtn);
        await tester.tap(nextBtn);
        await tester.pumpAndSettle();
      }

      // Summary screen shows 9 / 10 (90 %).
      expect(find.text('Fin de la série'), findsOneWidget);
      expect(find.text('9 / 10 (90 %)'), findsOneWidget);

      // Return to Practice, then back to Home.
      await tester.tap(find.byKey(const Key('practice_back_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Home now shows 1 mistake to review.
      expect(find.text('1 question(s) à revoir'), findsOneWidget);

      // 4. Open Stats and verify progress is recorded.
      await tester.scrollUntilVisible(
        find.text('Statistiques'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Statistiques'));
      await tester.pumpAndSettle();

      expect(find.text('10 / 10'), findsOneWidget);
      expect(find.text('90 %'), findsOneWidget);
      expect(find.text('9 / 10 réponses exactes'), findsOneWidget);

      // Back to Home -> open Review directly from Home and fix the 1 mistake.
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('home_review_card')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('home_review_card')));
      await tester.pumpAndSettle();

      expect(find.text("S'entraîner sur ces questions"), findsOneWidget);
      await tester.tap(find.text("S'entraîner sur ces questions"));
      await tester.pumpAndSettle();

      final reviewCard = tester.widget<QuestionCard>(find.byType(QuestionCard));
      final correctLabel = reviewCard.question.options(
        'fr',
      )[reviewCard.question.correctIndex];
      await tester.tap(find.text(correctLabel));
      await tester.pumpAndSettle();

      final finishBtn = find.text('Terminer');
      await tester.ensureVisible(finishBtn);
      await tester.tap(finishBtn);
      await tester.pumpAndSettle();

      // Mistake is gone from Review screen AND from Home.
      expect(find.text('Aucune erreur à réviser'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Aucune erreur à revoir'), findsOneWidget);
    },
  );

  testWidgets(
    'Small screen (320px) dark mode renders long question and true_false without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({
        'settings_onboarding_completed': true,
        'settings_theme_mode': 'dark',
      });
      final prefs = await SharedPreferences.getInstance();

      const longQuestion = Question(
        id: 100,
        type: QuestionType.multipleChoice,
        theme: 'droits',
        province: null,
        scope: Scope.national,
        questionFr: 'Question très longue sur les droits et responsabilités des citoyens canadiens selon la Charte canadienne des droits et libertés adoptée en 1982 : quelle affirmation décrit le mieux la liberté de circulation et d\'établissement ?',
        questionEn: 'Very long question about Canadian rights.',
        optionsFr: [
          'Tout citoyen canadien a le droit d\'entrer au Canada, d\'y demeurer et d\'en sortir, ainsi que de s\'établir dans toute province.',
          'Option deux très longue également pour tester le retour à la ligne sur un petit écran de 320 pixels.',
          'Option trois',
          'Option quatre',
        ],
        optionsEn: ['Opt 1', 'Opt 2', 'Opt 3', 'Opt 4'],
        correctIndex: 0,
        explanationFr: null,
        explanationEn: null,
        timeSensitive: true,
      );

      final repo = QuestionRepository.fromQuestions(const [longQuestion]);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            questionRepositoryProvider.overrideWith((ref) async => repo),
          ],
          child: const CitizenshipApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'HomeScreen overflow');

      await tester.ensureVisible(find.text('Pratique par thème'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pratique par thème'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'PracticeScreen overflow');

      await tester.tap(find.byKey(const Key('practice_start_button')));
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason: 'PracticeQuizScreen overflow',
      );
    },
  );
}
