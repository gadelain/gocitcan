// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonAppTitle => 'GoCitCan';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonReset => 'Reset';

  @override
  String get commonBack => 'Back';

  @override
  String get commonLoading => 'Loading...';

  @override
  String get commonError => 'An error occurred.';

  @override
  String get commonTimeSensitiveBadge => 'Time-sensitive';

  @override
  String get commonExplanationTitle => 'Explanation';

  @override
  String get commonProvinceUnspecified => 'Unspecified';

  @override
  String get commonComingSoon => 'Coming soon';

  @override
  String commonQuestionsCount(int count) {
    return '$count questions';
  }

  @override
  String get homeTitle => 'Exam Preparation';

  @override
  String get homeSubtitle => 'Canadian Citizenship';

  @override
  String get homeWelcomeTitle => 'Welcome!';

  @override
  String get homeWelcomeSubtitle =>
      'Choose your language and province or territory to get started.';

  @override
  String homePoolSummary(int count) {
    return 'Active bank: $count questions';
  }

  @override
  String get homePracticeTitle => 'Practice by Topic';

  @override
  String get homePracticeSubtitle => 'Study all 9 topics at your own pace';

  @override
  String get homeExamTitle => 'Mock Exam';

  @override
  String get homeExamSubtitle => '20 questions · 45 min · 75% to pass';

  @override
  String get homeStatsTitle => 'Statistics';

  @override
  String get homeStatsSubtitle => 'Track your progress';

  @override
  String get homeReviewTitle => 'Review Mistakes';

  @override
  String homeReviewSubtitle(int count) {
    return '$count question(s) to review';
  }

  @override
  String get homeReviewEmptySubtitle => 'No mistakes to review';

  @override
  String get homeSettingsTitle => 'Settings';

  @override
  String get homeSettingsSubtitle => 'Language, province and appearance';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguageLabel => 'Language';

  @override
  String get settingsLanguageFr => 'French';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsProvinceLabel => 'Province or Territory';

  @override
  String get settingsProvinceHelper =>
      'Includes questions specific to your province or territory.';

  @override
  String get settingsThemeLabel => 'Appearance';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsMunicipalLabel => 'Municipal questions';

  @override
  String get settingsMunicipalHelper =>
      'Include occasional municipal questions in question sets.';

  @override
  String get settingsResetProgressTitle => 'Reset progress';

  @override
  String get settingsResetProgressSubtitle =>
      'Clear all statistics and exam history.';

  @override
  String get settingsResetConfirmTitle => 'Reset progress?';

  @override
  String get settingsResetConfirmBody =>
      'This will permanently delete your statistics and mock exam history.';

  @override
  String get settingsResetDone => 'Progress reset.';

  @override
  String get practiceTitle => 'Practice Mode';

  @override
  String get practiceOptionsTitle => 'Session Options';

  @override
  String get practiceQuestionCountLabel => 'Number of questions';

  @override
  String get practiceCountAll => 'All';

  @override
  String practiceCountAllWithTotal(int count) {
    return 'All ($count)';
  }

  @override
  String get practicePrioritizeLabel => 'Unseen or missed questions first';

  @override
  String get practicePrioritizeHelper =>
      'Prioritizes unmastered questions when drawing.';

  @override
  String get practiceErrorsOnlyLabel => 'My mistakes only';

  @override
  String practiceErrorsOnlyHelper(int count) {
    return '$count question(s) to fix in your bank.';
  }

  @override
  String get practiceErrorsOnlyEmpty => 'No mistakes to review yet.';

  @override
  String get practiceThemesTitle => 'Choose a topic';

  @override
  String get practiceAllThemes => 'All topics';

  @override
  String get practiceThemeHistoire => 'History';

  @override
  String get practiceThemeGouvernement => 'Government';

  @override
  String get practiceThemeDroits => 'Rights & Responsibilities';

  @override
  String get practiceThemeJustice => 'Justice System';

  @override
  String get practiceThemeGeographie => 'Geography';

  @override
  String get practiceThemeSymboles => 'Canadian Symbols';

  @override
  String get practiceThemeEconomie => 'Economy';

  @override
  String get practiceThemeIdentite => 'Canadian Identity';

  @override
  String get practiceThemeProvince => 'Province / Territory';

  @override
  String practiceMasteredPercent(int percent) {
    return '$percent% mastered';
  }

  @override
  String practiceErrorsCount(int count) {
    return '$count mistake(s)';
  }

  @override
  String practiceStartButton(int count) {
    return 'Start ($count)';
  }

  @override
  String get practiceNoQuestionsAvailable =>
      'No questions available matching these filters.';

  @override
  String get practiceQuizTitle => 'Practice';

  @override
  String get practiceQuizErrorsTitle => 'Mistakes Review';

  @override
  String practiceQuestionProgress(int current, int total) {
    return 'Question $current / $total';
  }

  @override
  String practiceCurrentScore(int score, int answered) {
    return 'Score: $score / $answered';
  }

  @override
  String get practiceFeedbackCorrect => 'Correct!';

  @override
  String get practiceFeedbackWrong => 'Incorrect';

  @override
  String get practiceNextButton => 'Next';

  @override
  String get practiceFinishButton => 'View summary';

  @override
  String get practiceEmptyErrorsTitle => 'No mistakes to review!';

  @override
  String get practiceEmptyErrorsSubtitle =>
      'You have no missed questions in your current question bank.';

  @override
  String get practiceSummaryTitle => 'Session Complete';

  @override
  String practiceSummaryScore(int score, int total, int percent) {
    return '$score / $total ($percent%)';
  }

  @override
  String practiceSummaryMissedTitle(int count) {
    return 'Missed questions ($count)';
  }

  @override
  String practiceSummaryCorrectAnswer(String answer) {
    return 'Correct answer: $answer';
  }

  @override
  String practiceSummaryYourAnswer(String answer) {
    return 'Your answer: $answer';
  }

  @override
  String practiceRetryMissedButton(int count) {
    return 'Retry missed ($count)';
  }

  @override
  String get examTitle => 'Mock Exam';

  @override
  String get examIntroTitle => 'Official Mock Exam';

  @override
  String get examIntroSubtitle =>
      'Test your knowledge under real Canadian citizenship exam conditions.';

  @override
  String get examRulesTitle => 'Exam rules';

  @override
  String get examRuleQuestions => '20 randomly drawn questions';

  @override
  String get examRuleDuration => '45-minute countdown';

  @override
  String get examRulePass => '15 correct answers required (75%)';

  @override
  String get examRuleNoFeedback => 'No feedback during the exam';

  @override
  String get examProvinceLabel => 'Province / Territory for drawing';

  @override
  String get examProvinceUnspecifiedHint =>
      'No province selected: only national questions will be included.';

  @override
  String get examOpenSettings => 'Choose in settings';

  @override
  String examPoolInfo(int count) {
    return '$count questions available in your bank';
  }

  @override
  String get examStartButton => 'Start exam';

  @override
  String get examNoQuestions => 'No questions available to start the exam.';

  @override
  String examQuestionProgress(int current, int total) {
    return 'Question $current / $total';
  }

  @override
  String examAnsweredProgress(int answered, int total) {
    return '$answered / $total answered';
  }

  @override
  String get examFlagQuestion => 'Flag';

  @override
  String get examUnflagQuestion => 'Flagged';

  @override
  String get examPreviousButton => 'Previous';

  @override
  String get examNextButton => 'Next';

  @override
  String get examFinishButton => 'Finish';

  @override
  String get examFinishConfirmTitle => 'Finish exam?';

  @override
  String examFinishConfirmBody(int count) {
    return 'You still have $count unanswered question(s). Unanswered questions will be marked incorrect.';
  }

  @override
  String get examFinishConfirmAction => 'Finish anyway';

  @override
  String get examExitConfirmTitle => 'Leave exam?';

  @override
  String get examExitConfirmBody =>
      'Your current exam will be cancelled and will not be saved.';

  @override
  String get examExitConfirmAction => 'Leave';

  @override
  String get examGridLegendAnswered => 'Answered';

  @override
  String get examGridLegendUnanswered => 'Unanswered';

  @override
  String get examGridLegendFlagged => 'Flagged';

  @override
  String get examResultTitle => 'Exam Result';

  @override
  String get examResultPassed => 'Exam passed!';

  @override
  String get examResultFailed => 'Exam not passed';

  @override
  String get examResultTimedOut => 'Time expired';

  @override
  String get examResultScoreLabel => 'Score';

  @override
  String get examResultTimeUsedLabel => 'Time used';

  @override
  String get examResultPassThreshold => 'Pass threshold: 75% (15/20)';

  @override
  String get examResultReviewTitle => 'Detailed review';

  @override
  String get examResultStatusCorrect => 'Correct';

  @override
  String get examResultStatusIncorrect => 'Incorrect';

  @override
  String get examResultStatusUnanswered => 'Unanswered';

  @override
  String get examResultNewExamButton => 'New exam';

  @override
  String get examResultHomeButton => 'Home';

  @override
  String get examResultEmpty => 'No exam result available.';

  @override
  String get statsTitle => 'Statistics';

  @override
  String get statsEmptyTitle => 'No activity yet';

  @override
  String get statsEmptySubtitle =>
      'Answer practice questions or take a mock exam to track your progress here.';

  @override
  String get statsOverviewSection => 'Overview';

  @override
  String get statsQuestionsSeenLabel => 'Questions seen';

  @override
  String statsQuestionsSeenValue(int seen, int total) {
    return '$seen / $total';
  }

  @override
  String get statsGlobalAccuracyLabel => 'Overall accuracy';

  @override
  String statsGlobalAccuracyDetail(int correct, int answered) {
    return '$correct / $answered correct answers';
  }

  @override
  String get statsThemeMasterySection => 'Mastery by topic';

  @override
  String statsThemeSeenDetail(int seen, int total) {
    return '$seen / $total seen';
  }

  @override
  String get statsNoAnswerYet => 'Not started';

  @override
  String get statsExamHistorySection => 'Mock exam history';

  @override
  String get statsExamEmpty => 'No mock exams taken yet.';

  @override
  String get statsExamChartTitle => 'Recent scores trend';

  @override
  String get statsExamPassThreshold => 'Pass threshold: 75%';

  @override
  String statsExamScoreValue(int score, int total, int percent) {
    return '$score / $total ($percent%)';
  }

  @override
  String statsExamDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get statsExamPassed => 'Passed';

  @override
  String get statsExamFailed => 'Failed';

  @override
  String get statsThemeHistoire => 'History';

  @override
  String get statsThemeGouvernement => 'Government';

  @override
  String get statsThemeDroits => 'Rights & Responsibilities';

  @override
  String get statsThemeJustice => 'Justice System';

  @override
  String get statsThemeGeographie => 'Geography';

  @override
  String get statsThemeSymboles => 'Canadian Symbols';

  @override
  String get statsThemeEconomie => 'Economy';

  @override
  String get statsThemeIdentite => 'Canadian Identity';

  @override
  String get statsThemeProvince => 'Province or Territory';

  @override
  String get reviewTitle => 'Review Mistakes';

  @override
  String get reviewEmptyTitle => 'No mistakes to review';

  @override
  String get reviewEmptySubtitle =>
      'Great job! You have no incorrect questions waiting for review.';

  @override
  String reviewHeaderCount(int count) {
    return '$count question(s) to review';
  }

  @override
  String reviewFilterAll(int count) {
    return 'All ($count)';
  }

  @override
  String reviewFilterTheme(String theme, int count) {
    return '$theme ($count)';
  }

  @override
  String get reviewPracticeButton => 'Practice these questions';

  @override
  String get reviewTapToInspect => 'Tap to view answer and explanation';

  @override
  String get reviewDetailTitle => 'Question answer';

  @override
  String get reviewNoExplanation =>
      'No additional explanation available for this question.';

  @override
  String get reviewClose => 'Close';

  @override
  String get reviewQuizTitle => 'Targeted practice';

  @override
  String reviewQuizProgress(int current, int total) {
    return 'Question $current / $total';
  }

  @override
  String get reviewQuizCorrectFeedback =>
      'Correct! This question has been removed from your mistakes list.';

  @override
  String get reviewQuizWrongFeedback =>
      'Incorrect answer. It remains in your review list.';

  @override
  String get reviewQuizNext => 'Next question';

  @override
  String get reviewQuizFinish => 'Finish';

  @override
  String reviewQuizCompletedSnack(int correct, int total) {
    return 'Session complete: $correct / $total resolved.';
  }

  @override
  String homeStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day streak',
      one: '1-day streak',
    );
    return '$_temp0';
  }

  @override
  String homeMasteryPercent(int percent) {
    return '$percent%';
  }

  @override
  String get homeMasteryLabel => 'mastered';

  @override
  String homeMasteryDetail(int mastered, int total) {
    return '$mastered of $total questions.';
  }

  @override
  String get homeStartTitle => 'Start';

  @override
  String get homeContinueTitle => 'Continue';

  @override
  String homeContinueSubtitle(String theme, int count) {
    return '$theme, $count questions';
  }

  @override
  String get homeExamPill => '20 questions in 45 min';

  @override
  String get homeReviewPillTitle => 'My mistakes';

  @override
  String get homeThemesHint => 'Tap a topic to practise it';

  @override
  String get homeMascotSemantics => 'Beaver mascot';

  @override
  String get homeMascotStreakZeroTitle => '0-day streak';

  @override
  String get homeMascotStreakZeroSubtitle =>
      'Answer a question to start your streak.';

  @override
  String get homeMascotStreakSubtitle =>
      'Great consistency! Keep your momentum going today.';

  @override
  String get practiceCloseTooltip => 'Leave practice';

  @override
  String get practiceWrongNote => 'This question is added to your mistakes.';

  @override
  String get practiceCorrectNote => 'Well done, keep it up.';

  @override
  String get settingsFeedbackSection => 'Feedback & animations';

  @override
  String get settingsAnimationsLabel => 'Animations';

  @override
  String get settingsAnimationsHelper =>
      'Visual effects and transitions during practice.';

  @override
  String get settingsSoundsLabel => 'Sounds';

  @override
  String get settingsSoundsHelper =>
      'Sound effects for answers and milestones.';

  @override
  String get settingsHapticsLabel => 'Vibrations';

  @override
  String get settingsHapticsHelper =>
      'Subtle haptic feedback on tap and correction.';

  @override
  String get practiceFeedbackGreat1 => 'Well done!';

  @override
  String get practiceFeedbackGreat2 => 'Spot on!';

  @override
  String get practiceFeedbackGreat3 => 'Perfect!';

  @override
  String get practiceFeedbackGreat4 => 'Great job!';

  @override
  String get practiceFeedbackGreat5 => 'Nailed it!';

  @override
  String practiceBannerCorrectAnswer(String answer) {
    return 'The right answer: $answer';
  }

  @override
  String practiceStreakSemantics(int count) {
    return '$count correct answers in a row';
  }

  @override
  String get examResultEncouragement =>
      'Keep studying: review your answers below to focus on the topics you missed.';

  @override
  String examResultThresholdGaugeLabel(int pass, int total) {
    return 'Pass mark: $pass/$total';
  }

  @override
  String practiceBeaverStart(int count) {
    return 'Here we go: $count questions!';
  }

  @override
  String practiceBeaverIdle1(int number, int total) {
    return 'Question $number of $total. Take your time.';
  }

  @override
  String get practiceBeaverIdle2 => 'Read every answer before you choose.';

  @override
  String get practiceBeaverLast => 'Last question, finish strong!';

  @override
  String practiceBeaverMilestoneTitle(int count) {
    return '$count in a row!';
  }

  @override
  String get practiceBeaverMilestoneBody => 'You\'re on a roll, keep going.';

  @override
  String practiceBeaverStreakBody(int count) {
    return '$count right answers in a row.';
  }

  @override
  String get practiceBeaverWrongTitle => 'Almost.';

  @override
  String get practiceBeaverWrongBody => 'The right answer is shown below.';

  @override
  String practiceBeaverStreakLostTitle(int count) {
    return 'Your streak of $count ends here.';
  }

  @override
  String get practiceBeaverStreakLostBody => 'No worries, let\'s start again!';

  @override
  String get practiceBeaverWrongAgainTitle => 'Don\'t worry.';

  @override
  String get practiceBeaverWrongAgainBody =>
      'Take a moment to read the explanation.';

  @override
  String get resultBeaverPerfectTitle => 'Perfect score!';

  @override
  String practiceResultPerfectBody(int total) {
    return '$total out of $total, nothing to review. The real exam had better watch out.';
  }

  @override
  String get practiceResultGreatTitle => 'Well done!';

  @override
  String get practiceResultKeepGoingTitle => 'Hang in there!';

  @override
  String practiceResultBestStreak(int count) {
    return 'Best streak: $count in a row.';
  }

  @override
  String practiceResultReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions left to review.',
      one: '1 question left to review.',
    );
    return '$_temp0';
  }

  @override
  String practiceResultRetryHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count questions to work on: retry them right away with the button below.',
      one: '1 question to work on: retry it right away with the button below.',
    );
    return '$_temp0';
  }

  @override
  String examResultBeaverPerfectBody(int total) {
    return '$total out of $total. The real exam had better watch out.';
  }

  @override
  String get examResultBeaverPassedTitle => 'Passed!';

  @override
  String examResultBeaverPassedBody(int score, int total, int pass) {
    return '$score out of $total, you needed $pass. Keep it up until exam day.';
  }

  @override
  String get examResultBeaverJustTitle => 'Passed, just!';

  @override
  String get examResultBeaverJustBody =>
      'Exactly the minimum. One more practice exam to build a margin?';

  @override
  String get examResultBeaverCloseTitle => 'So close!';

  @override
  String examResultBeaverCloseBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'You were $count right answers short. The answers below show which ones to review.',
      one: 'You were one right answer short. The answers below show which one to review.',
    );
    return '$_temp0';
  }

  @override
  String get examResultBeaverFailedTitle => 'Not yet.';

  @override
  String get reportButtonTooltip => 'Report a problem with this question';

  @override
  String get reportButtonTooltipDone => 'Question already reported';

  @override
  String get reportSheetTitle => 'Report a problem';

  @override
  String reportSheetQuestionId(int id) {
    return 'Question #$id';
  }

  @override
  String get reportSheetAlreadyReported =>
      'You already reported this question. You can send another report.';

  @override
  String get reportSheetCategoryLabel => 'What is wrong?';

  @override
  String get reportCategoryWrongAnswer => 'Wrong answer';

  @override
  String get reportCategoryWrongExplanation => 'Wrong explanation';

  @override
  String get reportCategoryTypoTranslation => 'Typo or translation';

  @override
  String get reportCategoryOutdated => 'Outdated information';

  @override
  String get reportCategoryOther => 'Other';

  @override
  String get reportSheetCommentLabel => 'Details (optional)';

  @override
  String get reportSheetCommentHint => 'E.g. the right answer is…, source…';

  @override
  String get reportSheetPrivacy =>
      'Only the question, your answer, your comment, the language, the province and the app version are sent.';

  @override
  String get reportSheetSend => 'Send';

  @override
  String get reportThanksSent => 'Thank you! Your report was sent.';

  @override
  String get reportThanksQueued =>
      'Thank you! Your report will be sent once you are online.';
}
