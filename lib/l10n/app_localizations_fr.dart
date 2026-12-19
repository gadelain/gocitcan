// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get commonAppTitle => 'GoCitCan';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonContinue => 'Continuer';

  @override
  String get commonReset => 'Réinitialiser';

  @override
  String get commonBack => 'Retour';

  @override
  String get commonLoading => 'Chargement...';

  @override
  String get commonError => 'Une erreur est survenue.';

  @override
  String get commonTimeSensitiveBadge => 'Question d\'actualité';

  @override
  String get commonExplanationTitle => 'Explication';

  @override
  String get commonProvinceUnspecified => 'Non précisée';

  @override
  String get commonComingSoon => 'Bientôt disponible';

  @override
  String commonQuestionsCount(int count) {
    return '$count questions';
  }

  @override
  String get homeTitle => 'Préparation à l\'examen';

  @override
  String get homeSubtitle => 'Citoyenneté canadienne';

  @override
  String get homeWelcomeTitle => 'Bienvenue !';

  @override
  String get homeWelcomeSubtitle =>
      'Choisissez votre langue et votre province ou territoire pour commencer.';

  @override
  String homePoolSummary(int count) {
    return 'Banque active : $count questions';
  }

  @override
  String get homePracticeTitle => 'Pratique par thème';

  @override
  String get homePracticeSubtitle => 'Révisez les 9 thèmes à votre rythme';

  @override
  String get homeExamTitle => 'Examen blanc';

  @override
  String get homeExamSubtitle => '20 questions · 45 min · 75 % requis';

  @override
  String get homeStatsTitle => 'Statistiques';

  @override
  String get homeStatsSubtitle => 'Suivez votre progression';

  @override
  String get homeReviewTitle => 'Révision des erreurs';

  @override
  String homeReviewSubtitle(int count) {
    return '$count question(s) à revoir';
  }

  @override
  String get homeReviewEmptySubtitle => 'Aucune erreur à revoir';

  @override
  String get homeSettingsTitle => 'Réglages';

  @override
  String get homeSettingsSubtitle => 'Langue, province et apparence';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsLanguageLabel => 'Langue';

  @override
  String get settingsLanguageFr => 'Français';

  @override
  String get settingsLanguageEn => 'Anglais';

  @override
  String get settingsProvinceLabel => 'Province ou territoire';

  @override
  String get settingsProvinceHelper =>
      'Inclut les questions spécifiques à votre province ou territoire.';

  @override
  String get settingsThemeLabel => 'Apparence';

  @override
  String get settingsThemeSystem => 'Système';

  @override
  String get settingsThemeLight => 'Clair';

  @override
  String get settingsThemeDark => 'Sombre';

  @override
  String get settingsMunicipalLabel => 'Questions municipales';

  @override
  String get settingsMunicipalHelper =>
      'Inclure les rares questions municipales dans les séries.';

  @override
  String get settingsResetProgressTitle => 'Réinitialiser la progression';

  @override
  String get settingsResetProgressSubtitle =>
      'Effacer toutes les statistiques et l\'historique des examens.';

  @override
  String get settingsResetConfirmTitle => 'Réinitialiser la progression ?';

  @override
  String get settingsResetConfirmBody =>
      'Cette action supprimera définitivement vos statistiques et votre historique d\'examens blancs.';

  @override
  String get settingsResetDone => 'Progression réinitialisée.';

  @override
  String get practiceTitle => 'Mode pratique';

  @override
  String get practiceOptionsTitle => 'Options de la série';

  @override
  String get practiceQuestionCountLabel => 'Nombre de questions';

  @override
  String get practiceCountAll => 'Toutes';

  @override
  String practiceCountAllWithTotal(int count) {
    return 'Toutes ($count)';
  }

  @override
  String get practicePrioritizeLabel =>
      'Questions jamais vues ou ratées d\'abord';

  @override
  String get practicePrioritizeHelper =>
      'Privilégie les questions non maîtrisées dans le tirage.';

  @override
  String get practiceErrorsOnlyLabel => 'Uniquement mes erreurs';

  @override
  String practiceErrorsOnlyHelper(int count) {
    return '$count question(s) à corriger dans votre banque.';
  }

  @override
  String get practiceErrorsOnlyEmpty =>
      'Aucune erreur à réviser pour le moment.';

  @override
  String get practiceThemesTitle => 'Choisir un thème';

  @override
  String get practiceAllThemes => 'Tous les thèmes';

  @override
  String get practiceThemeHistoire => 'Histoire';

  @override
  String get practiceThemeGouvernement => 'Gouvernement';

  @override
  String get practiceThemeDroits => 'Droits et responsabilités';

  @override
  String get practiceThemeJustice => 'Système de justice';

  @override
  String get practiceThemeGeographie => 'Géographie';

  @override
  String get practiceThemeSymboles => 'Symboles canadiens';

  @override
  String get practiceThemeEconomie => 'Économie';

  @override
  String get practiceThemeIdentite => 'Identité canadienne';

  @override
  String get practiceThemeProvince => 'Province / Territoire';

  @override
  String practiceMasteredPercent(int percent) {
    return '$percent % maîtrisé';
  }

  @override
  String practiceErrorsCount(int count) {
    return '$count erreur(s)';
  }

  @override
  String practiceStartButton(int count) {
    return 'Commencer ($count)';
  }

  @override
  String get practiceNoQuestionsAvailable =>
      'Aucune question disponible avec ces critères.';

  @override
  String get practiceQuizTitle => 'Pratique';

  @override
  String get practiceQuizErrorsTitle => 'Révision des erreurs';

  @override
  String practiceQuestionProgress(int current, int total) {
    return 'Question $current / $total';
  }

  @override
  String practiceCurrentScore(int score, int answered) {
    return 'Score : $score / $answered';
  }

  @override
  String get practiceFeedbackCorrect => 'Bonne réponse !';

  @override
  String get practiceFeedbackWrong => 'Mauvaise réponse';

  @override
  String get practiceNextButton => 'Suivant';

  @override
  String get practiceFinishButton => 'Voir le récapitulatif';

  @override
  String get practiceEmptyErrorsTitle => 'Aucune erreur à réviser !';

  @override
  String get practiceEmptyErrorsSubtitle =>
      'Vous n\'avez aucune question ratée dans votre banque actuelle.';

  @override
  String get practiceSummaryTitle => 'Fin de la série';

  @override
  String practiceSummaryScore(int score, int total, int percent) {
    return '$score / $total ($percent %)';
  }

  @override
  String practiceSummaryMissedTitle(int count) {
    return 'Questions ratées ($count)';
  }

  @override
  String practiceSummaryCorrectAnswer(String answer) {
    return 'Bonne réponse : $answer';
  }

  @override
  String practiceSummaryYourAnswer(String answer) {
    return 'Votre réponse : $answer';
  }

  @override
  String practiceRetryMissedButton(int count) {
    return 'Refaire les ratées ($count)';
  }

  @override
  String get examTitle => 'Examen blanc';

  @override
  String get examIntroTitle => 'Examen blanc officiel';

  @override
  String get examIntroSubtitle =>
      'Testez vos connaissances dans les conditions réelles de l\'examen de citoyenneté canadienne.';

  @override
  String get examRulesTitle => 'Règles de l\'examen';

  @override
  String get examRuleQuestions => '20 questions tirées au hasard';

  @override
  String get examRuleDuration => '45 minutes chronométrées';

  @override
  String get examRulePass => '15 bonnes réponses requises (75 %)';

  @override
  String get examRuleNoFeedback => 'Aucune correction pendant l\'examen';

  @override
  String get examProvinceLabel => 'Province / Territoire pour le tirage';

  @override
  String get examProvinceUnspecifiedHint =>
      'Aucune province sélectionnée : seules les questions nationales seront incluses.';

  @override
  String get examOpenSettings => 'Choisir dans les réglages';

  @override
  String examPoolInfo(int count) {
    return '$count questions disponibles dans votre banque';
  }

  @override
  String get examStartButton => 'Commencer l\'examen';

  @override
  String get examNoQuestions =>
      'Aucune question disponible pour démarrer l\'examen.';

  @override
  String examQuestionProgress(int current, int total) {
    return 'Question $current / $total';
  }

  @override
  String examAnsweredProgress(int answered, int total) {
    return '$answered / $total répondues';
  }

  @override
  String get examFlagQuestion => 'Marquer';

  @override
  String get examUnflagQuestion => 'Marquée';

  @override
  String get examPreviousButton => 'Précédent';

  @override
  String get examNextButton => 'Suivant';

  @override
  String get examFinishButton => 'Terminer';

  @override
  String get examFinishConfirmTitle => 'Terminer l\'examen ?';

  @override
  String examFinishConfirmBody(int count) {
    return 'Il vous reste $count question(s) sans réponse. Les questions sans réponse compteront comme fausses.';
  }

  @override
  String get examFinishConfirmAction => 'Terminer quand même';

  @override
  String get examExitConfirmTitle => 'Quitter l\'examen ?';

  @override
  String get examExitConfirmBody =>
      'Votre examen en cours sera annulé et ne sera pas enregistré.';

  @override
  String get examExitConfirmAction => 'Quitter';

  @override
  String get examGridLegendAnswered => 'Répondue';

  @override
  String get examGridLegendUnanswered => 'Non répondue';

  @override
  String get examGridLegendFlagged => 'Marquée';

  @override
  String get examResultTitle => 'Résultat de l\'examen';

  @override
  String get examResultPassed => 'Examen réussi !';

  @override
  String get examResultFailed => 'Examen non réussi';

  @override
  String get examResultTimedOut => 'Temps écoulé';

  @override
  String get examResultScoreLabel => 'Score';

  @override
  String get examResultTimeUsedLabel => 'Temps utilisé';

  @override
  String get examResultPassThreshold => 'Seuil de réussite : 75 % (15/20)';

  @override
  String get examResultReviewTitle => 'Correction détaillée';

  @override
  String get examResultStatusCorrect => 'Correct';

  @override
  String get examResultStatusIncorrect => 'Incorrect';

  @override
  String get examResultStatusUnanswered => 'Sans réponse';

  @override
  String get examResultNewExamButton => 'Nouvel examen';

  @override
  String get examResultHomeButton => 'Accueil';

  @override
  String get examResultEmpty => 'Aucun résultat d\'examen disponible.';

  @override
  String get statsTitle => 'Statistiques';

  @override
  String get statsEmptyTitle => 'Aucune activité pour le moment';

  @override
  String get statsEmptySubtitle =>
      'Répondez à des questions en mode pratique ou passez un examen blanc pour suivre votre progression ici.';

  @override
  String get statsOverviewSection => 'Vue d\'ensemble';

  @override
  String get statsQuestionsSeenLabel => 'Questions vues';

  @override
  String statsQuestionsSeenValue(int seen, int total) {
    return '$seen / $total';
  }

  @override
  String get statsGlobalAccuracyLabel => 'Taux de réussite';

  @override
  String statsGlobalAccuracyDetail(int correct, int answered) {
    return '$correct / $answered réponses exactes';
  }

  @override
  String get statsThemeMasterySection => 'Maîtrise par thème';

  @override
  String statsThemeSeenDetail(int seen, int total) {
    return '$seen / $total vues';
  }

  @override
  String get statsNoAnswerYet => 'Non commencé';

  @override
  String get statsExamHistorySection => 'Historique des examens blancs';

  @override
  String get statsExamEmpty => 'Aucun examen blanc passé pour le moment.';

  @override
  String get statsExamChartTitle => 'Évolution des derniers scores';

  @override
  String get statsExamPassThreshold => 'Seuil de réussite : 75 %';

  @override
  String statsExamScoreValue(int score, int total, int percent) {
    return '$score / $total ($percent %)';
  }

  @override
  String statsExamDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get statsExamPassed => 'Réussi';

  @override
  String get statsExamFailed => 'Échoué';

  @override
  String get statsThemeHistoire => 'Histoire';

  @override
  String get statsThemeGouvernement => 'Gouvernement';

  @override
  String get statsThemeDroits => 'Droits et responsabilités';

  @override
  String get statsThemeJustice => 'Système de justice';

  @override
  String get statsThemeGeographie => 'Géographie';

  @override
  String get statsThemeSymboles => 'Symboles canadiens';

  @override
  String get statsThemeEconomie => 'Économie';

  @override
  String get statsThemeIdentite => 'Identité canadienne';

  @override
  String get statsThemeProvince => 'Province ou territoire';

  @override
  String get reviewTitle => 'Révision des erreurs';

  @override
  String get reviewEmptyTitle => 'Aucune erreur à réviser';

  @override
  String get reviewEmptySubtitle =>
      'Bravo ! Vous n\'avez aucune question en erreur en attente de révision.';

  @override
  String reviewHeaderCount(int count) {
    return '$count question(s) à revoir';
  }

  @override
  String reviewFilterAll(int count) {
    return 'Tous ($count)';
  }

  @override
  String reviewFilterTheme(String theme, int count) {
    return '$theme ($count)';
  }

  @override
  String get reviewPracticeButton => 'S\'entraîner sur ces questions';

  @override
  String get reviewTapToInspect =>
      'Toucher pour voir la réponse et l\'explication';

  @override
  String get reviewDetailTitle => 'Correction de la question';

  @override
  String get reviewNoExplanation =>
      'Aucune explication supplémentaire disponible pour cette question.';

  @override
  String get reviewClose => 'Fermer';

  @override
  String get reviewQuizTitle => 'Entraînement ciblé';

  @override
  String reviewQuizProgress(int current, int total) {
    return 'Question $current / $total';
  }

  @override
  String get reviewQuizCorrectFeedback =>
      'Bonne réponse ! Cette question sort de votre liste d\'erreurs.';

  @override
  String get reviewQuizWrongFeedback =>
      'Réponse incorrecte. Elle reste dans votre liste à réviser.';

  @override
  String get reviewQuizNext => 'Question suivante';

  @override
  String get reviewQuizFinish => 'Terminer';

  @override
  String reviewQuizCompletedSnack(int correct, int total) {
    return 'Série terminée : $correct / $total corrigée(s).';
  }

  @override
  String homeStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours de suite',
      one: '1 jour de suite',
    );
    return '$_temp0';
  }

  @override
  String homeMasteryPercent(int percent) {
    return '$percent %';
  }

  @override
  String get homeMasteryLabel => 'maîtrisé';

  @override
  String homeMasteryDetail(int mastered, int total) {
    return '$mastered questions sur $total.';
  }

  @override
  String get homeStartTitle => 'Commencer';

  @override
  String get homeContinueTitle => 'Continuer';

  @override
  String homeContinueSubtitle(String theme, int count) {
    return '$theme, $count questions';
  }

  @override
  String get homeExamPill => '20 questions en 45 min';

  @override
  String get homeReviewPillTitle => 'Mes erreurs';

  @override
  String get homeThemesHint => 'Touchez un thème pour vous entraîner';

  @override
  String get homeMascotSemantics => 'Mascotte castor';

  @override
  String get homeMascotStreakZeroTitle => '0 jour de suite';

  @override
  String get homeMascotStreakZeroSubtitle =>
      'Répondez à une question pour lancer votre série.';

  @override
  String get homeMascotStreakSubtitle =>
      'Belle régularité ! Continuez votre élan aujourd\'hui.';

  @override
  String get practiceCloseTooltip => 'Quitter la série';

  @override
  String get practiceWrongNote => 'Cette question est ajoutée à vos erreurs.';

  @override
  String get practiceCorrectNote => 'Bien joué, continuez comme ça.';

  @override
  String get settingsFeedbackSection => 'Retour et animations';

  @override
  String get settingsAnimationsLabel => 'Animations';

  @override
  String get settingsAnimationsHelper =>
      'Effets visuels et transitions pendant l\'entraînement.';

  @override
  String get settingsSoundsLabel => 'Sons';

  @override
  String get settingsSoundsHelper =>
      'Effets sonores lors des réponses et réussites.';

  @override
  String get settingsHapticsLabel => 'Vibrations';

  @override
  String get settingsHapticsHelper =>
      'Retour haptique léger au toucher et à la correction.';

  @override
  String get practiceFeedbackGreat1 => 'Bien joué !';

  @override
  String get practiceFeedbackGreat2 => 'Exact !';

  @override
  String get practiceFeedbackGreat3 => 'Parfait !';

  @override
  String get practiceFeedbackGreat4 => 'Bravo !';

  @override
  String get practiceFeedbackGreat5 => 'Impeccable !';

  @override
  String practiceBannerCorrectAnswer(String answer) {
    return 'La bonne réponse : $answer';
  }

  @override
  String practiceStreakSemantics(int count) {
    return '$count bonnes réponses d\'affilée';
  }

  @override
  String get examResultEncouragement =>
      'Continuez vos révisions : consultez la correction ci-dessous pour cibler vos points à travailler.';

  @override
  String examResultThresholdGaugeLabel(int pass, int total) {
    return 'Seuil de réussite : $pass/$total';
  }

  @override
  String practiceBeaverStart(int count) {
    return 'C\'est parti pour $count questions !';
  }

  @override
  String practiceBeaverIdle1(int number, int total) {
    return 'Question $number sur $total. Prenez votre temps.';
  }

  @override
  String get practiceBeaverIdle2 =>
      'Lisez bien chaque réponse avant de choisir.';

  @override
  String get practiceBeaverLast => 'Dernière question, finissez en beauté !';

  @override
  String practiceBeaverMilestoneTitle(int count) {
    return '$count d\'affilée !';
  }

  @override
  String get practiceBeaverMilestoneBody => 'Belle lancée, continuez comme ça.';

  @override
  String practiceBeaverStreakBody(int count) {
    return '$count bonnes réponses de suite.';
  }

  @override
  String get practiceBeaverWrongTitle => 'Presque.';

  @override
  String get practiceBeaverWrongBody => 'La bonne réponse est indiquée en bas.';

  @override
  String practiceBeaverStreakLostTitle(int count) {
    return 'La série de $count s\'arrête.';
  }

  @override
  String get practiceBeaverStreakLostBody => 'Pas grave, on repart !';

  @override
  String get practiceBeaverWrongAgainTitle => 'Pas de panique.';

  @override
  String get practiceBeaverWrongAgainBody =>
      'Prenez le temps de lire l\'explication.';

  @override
  String get resultBeaverPerfectTitle => 'Sans faute !';

  @override
  String practiceResultPerfectBody(int total) {
    return '$total bonnes réponses sur $total, rien à revoir. Le vrai examen n\'a qu\'à bien se tenir.';
  }

  @override
  String get practiceResultGreatTitle => 'Très bien !';

  @override
  String get practiceResultKeepGoingTitle => 'On s\'accroche !';

  @override
  String practiceResultBestStreak(int count) {
    return 'Meilleure série : $count d\'affilée.';
  }

  @override
  String practiceResultReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il reste $count questions à revoir.',
      one: 'Il reste 1 question à revoir.',
    );
    return '$_temp0';
  }

  @override
  String practiceResultRetryHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count questions à retravailler : réessayez-les tout de suite avec le bouton en bas.',
      one: '1 question à retravailler : réessayez-la tout de suite avec le bouton en bas.',
    );
    return '$_temp0';
  }

  @override
  String examResultBeaverPerfectBody(int total) {
    return '$total sur $total. Le vrai examen n\'a qu\'à bien se tenir.';
  }

  @override
  String get examResultBeaverPassedTitle => 'Réussi !';

  @override
  String examResultBeaverPassedBody(int score, int total, int pass) {
    return '$score sur $total, il en fallait $pass. Continuez comme ça jusqu\'au jour J.';
  }

  @override
  String get examResultBeaverJustTitle => 'Réussi, de justesse !';

  @override
  String get examResultBeaverJustBody =>
      'Pile le minimum requis. Un autre examen blanc pour prendre de la marge ?';

  @override
  String get examResultBeaverCloseTitle => 'Si près du but !';

  @override
  String examResultBeaverCloseBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Il manquait $count bonnes réponses. La correction ci-dessous montre lesquelles revoir.',
      one: 'Il manquait une seule bonne réponse. La correction ci-dessous montre laquelle revoir.',
    );
    return '$_temp0';
  }

  @override
  String get examResultBeaverFailedTitle => 'Pas encore.';

  @override
  String get reportButtonTooltip => 'Signaler un problème avec cette question';

  @override
  String get reportButtonTooltipDone => 'Question déjà signalée';

  @override
  String get reportSheetTitle => 'Signaler un problème';

  @override
  String reportSheetQuestionId(int id) {
    return 'Question n° $id';
  }

  @override
  String get reportSheetAlreadyReported =>
      'Vous avez déjà signalé cette question. Vous pouvez ajouter un autre signalement.';

  @override
  String get reportSheetCategoryLabel => 'Quel est le problème ?';

  @override
  String get reportCategoryWrongAnswer => 'Réponse incorrecte';

  @override
  String get reportCategoryWrongExplanation => 'Explication erronée';

  @override
  String get reportCategoryTypoTranslation => 'Faute ou traduction';

  @override
  String get reportCategoryOutdated => 'Information périmée';

  @override
  String get reportCategoryOther => 'Autre';

  @override
  String get reportSheetCommentLabel => 'Précisions (facultatif)';

  @override
  String get reportSheetCommentHint => 'Ex. : la bonne réponse est…, source…';

  @override
  String get reportSheetPrivacy =>
      'Seuls la question, votre réponse, votre commentaire, la langue, la province et la version de l\'app sont envoyés.';

  @override
  String get reportSheetSend => 'Envoyer';

  @override
  String get reportThanksSent => 'Merci ! Votre signalement a été envoyé.';

  @override
  String get reportThanksQueued =>
      'Merci ! Votre signalement sera envoyé dès que vous serez connecté.';
}
