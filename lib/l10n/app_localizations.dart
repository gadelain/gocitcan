import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @commonAppTitle.
  ///
  /// In fr, this message translates to:
  /// **'GoCitCan'**
  String get commonAppTitle;

  /// No description provided for @commonCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get commonSave;

  /// No description provided for @commonContinue.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get commonContinue;

  /// No description provided for @commonReset.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser'**
  String get commonReset;

  /// No description provided for @commonBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get commonBack;

  /// No description provided for @commonLoading.
  ///
  /// In fr, this message translates to:
  /// **'Chargement...'**
  String get commonLoading;

  /// No description provided for @commonError.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue.'**
  String get commonError;

  /// No description provided for @commonTimeSensitiveBadge.
  ///
  /// In fr, this message translates to:
  /// **'Question d\'actualité'**
  String get commonTimeSensitiveBadge;

  /// No description provided for @commonExplanationTitle.
  ///
  /// In fr, this message translates to:
  /// **'Explication'**
  String get commonExplanationTitle;

  /// No description provided for @commonProvinceUnspecified.
  ///
  /// In fr, this message translates to:
  /// **'Non précisée'**
  String get commonProvinceUnspecified;

  /// No description provided for @commonComingSoon.
  ///
  /// In fr, this message translates to:
  /// **'Bientôt disponible'**
  String get commonComingSoon;

  /// No description provided for @commonQuestionsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} questions'**
  String commonQuestionsCount(int count);

  /// No description provided for @homeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Préparation à l\'examen'**
  String get homeTitle;

  /// No description provided for @homeSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Citoyenneté canadienne'**
  String get homeSubtitle;

  /// No description provided for @homeWelcomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue !'**
  String get homeWelcomeTitle;

  /// No description provided for @homeWelcomeSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez votre langue et votre province ou territoire pour commencer.'**
  String get homeWelcomeSubtitle;

  /// No description provided for @homePoolSummary.
  ///
  /// In fr, this message translates to:
  /// **'Banque active : {count} questions'**
  String homePoolSummary(int count);

  /// No description provided for @homePracticeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pratique par thème'**
  String get homePracticeTitle;

  /// No description provided for @homePracticeSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Révisez les 9 thèmes à votre rythme'**
  String get homePracticeSubtitle;

  /// No description provided for @homeExamTitle.
  ///
  /// In fr, this message translates to:
  /// **'Examen blanc'**
  String get homeExamTitle;

  /// No description provided for @homeExamSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'20 questions · 45 min · 75 % requis'**
  String get homeExamSubtitle;

  /// No description provided for @homeStatsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Statistiques'**
  String get homeStatsTitle;

  /// No description provided for @homeStatsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Suivez votre progression'**
  String get homeStatsSubtitle;

  /// No description provided for @homeReviewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Révision des erreurs'**
  String get homeReviewTitle;

  /// No description provided for @homeReviewSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'{count} question(s) à revoir'**
  String homeReviewSubtitle(int count);

  /// No description provided for @homeReviewEmptySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune erreur à revoir'**
  String get homeReviewEmptySubtitle;

  /// No description provided for @homeSettingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get homeSettingsTitle;

  /// No description provided for @homeSettingsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Langue, province et apparence'**
  String get homeSettingsSubtitle;

  /// No description provided for @settingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get settingsTitle;

  /// No description provided for @settingsLanguageLabel.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get settingsLanguageLabel;

  /// No description provided for @settingsLanguageFr.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get settingsLanguageFr;

  /// No description provided for @settingsLanguageEn.
  ///
  /// In fr, this message translates to:
  /// **'Anglais'**
  String get settingsLanguageEn;

  /// No description provided for @settingsProvinceLabel.
  ///
  /// In fr, this message translates to:
  /// **'Province ou territoire'**
  String get settingsProvinceLabel;

  /// No description provided for @settingsProvinceHelper.
  ///
  /// In fr, this message translates to:
  /// **'Inclut les questions spécifiques à votre province ou territoire.'**
  String get settingsProvinceHelper;

  /// No description provided for @settingsThemeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Apparence'**
  String get settingsThemeLabel;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In fr, this message translates to:
  /// **'Système'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get settingsThemeDark;

  /// No description provided for @settingsMunicipalLabel.
  ///
  /// In fr, this message translates to:
  /// **'Questions municipales'**
  String get settingsMunicipalLabel;

  /// No description provided for @settingsMunicipalHelper.
  ///
  /// In fr, this message translates to:
  /// **'Inclure les rares questions municipales dans les séries.'**
  String get settingsMunicipalHelper;

  /// No description provided for @settingsResetProgressTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser la progression'**
  String get settingsResetProgressTitle;

  /// No description provided for @settingsResetProgressSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Effacer toutes les statistiques et l\'historique des examens.'**
  String get settingsResetProgressSubtitle;

  /// No description provided for @settingsResetConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser la progression ?'**
  String get settingsResetConfirmTitle;

  /// No description provided for @settingsResetConfirmBody.
  ///
  /// In fr, this message translates to:
  /// **'Cette action supprimera définitivement vos statistiques et votre historique d\'examens blancs.'**
  String get settingsResetConfirmBody;

  /// No description provided for @settingsResetDone.
  ///
  /// In fr, this message translates to:
  /// **'Progression réinitialisée.'**
  String get settingsResetDone;

  /// No description provided for @practiceTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mode pratique'**
  String get practiceTitle;

  /// No description provided for @practiceOptionsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Options de la série'**
  String get practiceOptionsTitle;

  /// No description provided for @practiceQuestionCountLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nombre de questions'**
  String get practiceQuestionCountLabel;

  /// No description provided for @practiceCountAll.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get practiceCountAll;

  /// No description provided for @practiceCountAllWithTotal.
  ///
  /// In fr, this message translates to:
  /// **'Toutes ({count})'**
  String practiceCountAllWithTotal(int count);

  /// No description provided for @practicePrioritizeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Questions jamais vues ou ratées d\'abord'**
  String get practicePrioritizeLabel;

  /// No description provided for @practicePrioritizeHelper.
  ///
  /// In fr, this message translates to:
  /// **'Privilégie les questions non maîtrisées dans le tirage.'**
  String get practicePrioritizeHelper;

  /// No description provided for @practiceErrorsOnlyLabel.
  ///
  /// In fr, this message translates to:
  /// **'Uniquement mes erreurs'**
  String get practiceErrorsOnlyLabel;

  /// No description provided for @practiceErrorsOnlyHelper.
  ///
  /// In fr, this message translates to:
  /// **'{count} question(s) à corriger dans votre banque.'**
  String practiceErrorsOnlyHelper(int count);

  /// No description provided for @practiceErrorsOnlyEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune erreur à réviser pour le moment.'**
  String get practiceErrorsOnlyEmpty;

  /// No description provided for @practiceThemesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un thème'**
  String get practiceThemesTitle;

  /// No description provided for @practiceAllThemes.
  ///
  /// In fr, this message translates to:
  /// **'Tous les thèmes'**
  String get practiceAllThemes;

  /// No description provided for @practiceThemeHistoire.
  ///
  /// In fr, this message translates to:
  /// **'Histoire'**
  String get practiceThemeHistoire;

  /// No description provided for @practiceThemeGouvernement.
  ///
  /// In fr, this message translates to:
  /// **'Gouvernement'**
  String get practiceThemeGouvernement;

  /// No description provided for @practiceThemeDroits.
  ///
  /// In fr, this message translates to:
  /// **'Droits et responsabilités'**
  String get practiceThemeDroits;

  /// No description provided for @practiceThemeJustice.
  ///
  /// In fr, this message translates to:
  /// **'Système de justice'**
  String get practiceThemeJustice;

  /// No description provided for @practiceThemeGeographie.
  ///
  /// In fr, this message translates to:
  /// **'Géographie'**
  String get practiceThemeGeographie;

  /// No description provided for @practiceThemeSymboles.
  ///
  /// In fr, this message translates to:
  /// **'Symboles canadiens'**
  String get practiceThemeSymboles;

  /// No description provided for @practiceThemeEconomie.
  ///
  /// In fr, this message translates to:
  /// **'Économie'**
  String get practiceThemeEconomie;

  /// No description provided for @practiceThemeIdentite.
  ///
  /// In fr, this message translates to:
  /// **'Identité canadienne'**
  String get practiceThemeIdentite;

  /// No description provided for @practiceThemeProvince.
  ///
  /// In fr, this message translates to:
  /// **'Province / Territoire'**
  String get practiceThemeProvince;

  /// No description provided for @practiceMasteredPercent.
  ///
  /// In fr, this message translates to:
  /// **'{percent} % maîtrisé'**
  String practiceMasteredPercent(int percent);

  /// No description provided for @practiceErrorsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} erreur(s)'**
  String practiceErrorsCount(int count);

  /// No description provided for @practiceStartButton.
  ///
  /// In fr, this message translates to:
  /// **'Commencer ({count})'**
  String practiceStartButton(int count);

  /// No description provided for @practiceNoQuestionsAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Aucune question disponible avec ces critères.'**
  String get practiceNoQuestionsAvailable;

  /// No description provided for @practiceQuizTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pratique'**
  String get practiceQuizTitle;

  /// No description provided for @practiceQuizErrorsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Révision des erreurs'**
  String get practiceQuizErrorsTitle;

  /// No description provided for @practiceQuestionProgress.
  ///
  /// In fr, this message translates to:
  /// **'Question {current} / {total}'**
  String practiceQuestionProgress(int current, int total);

  /// No description provided for @practiceCurrentScore.
  ///
  /// In fr, this message translates to:
  /// **'Score : {score} / {answered}'**
  String practiceCurrentScore(int score, int answered);

  /// No description provided for @practiceFeedbackCorrect.
  ///
  /// In fr, this message translates to:
  /// **'Bonne réponse !'**
  String get practiceFeedbackCorrect;

  /// No description provided for @practiceFeedbackWrong.
  ///
  /// In fr, this message translates to:
  /// **'Mauvaise réponse'**
  String get practiceFeedbackWrong;

  /// No description provided for @practiceNextButton.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get practiceNextButton;

  /// No description provided for @practiceFinishButton.
  ///
  /// In fr, this message translates to:
  /// **'Voir le récapitulatif'**
  String get practiceFinishButton;

  /// No description provided for @practiceEmptyErrorsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune erreur à réviser !'**
  String get practiceEmptyErrorsTitle;

  /// No description provided for @practiceEmptyErrorsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez aucune question ratée dans votre banque actuelle.'**
  String get practiceEmptyErrorsSubtitle;

  /// No description provided for @practiceSummaryTitle.
  ///
  /// In fr, this message translates to:
  /// **'Fin de la série'**
  String get practiceSummaryTitle;

  /// No description provided for @practiceSummaryScore.
  ///
  /// In fr, this message translates to:
  /// **'{score} / {total} ({percent} %)'**
  String practiceSummaryScore(int score, int total, int percent);

  /// No description provided for @practiceSummaryMissedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Questions ratées ({count})'**
  String practiceSummaryMissedTitle(int count);

  /// No description provided for @practiceSummaryCorrectAnswer.
  ///
  /// In fr, this message translates to:
  /// **'Bonne réponse : {answer}'**
  String practiceSummaryCorrectAnswer(String answer);

  /// No description provided for @practiceSummaryYourAnswer.
  ///
  /// In fr, this message translates to:
  /// **'Votre réponse : {answer}'**
  String practiceSummaryYourAnswer(String answer);

  /// No description provided for @practiceRetryMissedButton.
  ///
  /// In fr, this message translates to:
  /// **'Refaire les ratées ({count})'**
  String practiceRetryMissedButton(int count);

  /// No description provided for @examTitle.
  ///
  /// In fr, this message translates to:
  /// **'Examen blanc'**
  String get examTitle;

  /// No description provided for @examIntroTitle.
  ///
  /// In fr, this message translates to:
  /// **'Examen blanc officiel'**
  String get examIntroTitle;

  /// No description provided for @examIntroSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Testez vos connaissances dans les conditions réelles de l\'examen de citoyenneté canadienne.'**
  String get examIntroSubtitle;

  /// No description provided for @examRulesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Règles de l\'examen'**
  String get examRulesTitle;

  /// No description provided for @examRuleQuestions.
  ///
  /// In fr, this message translates to:
  /// **'20 questions tirées au hasard'**
  String get examRuleQuestions;

  /// No description provided for @examRuleDuration.
  ///
  /// In fr, this message translates to:
  /// **'45 minutes chronométrées'**
  String get examRuleDuration;

  /// No description provided for @examRulePass.
  ///
  /// In fr, this message translates to:
  /// **'15 bonnes réponses requises (75 %)'**
  String get examRulePass;

  /// No description provided for @examRuleNoFeedback.
  ///
  /// In fr, this message translates to:
  /// **'Aucune correction pendant l\'examen'**
  String get examRuleNoFeedback;

  /// No description provided for @examProvinceLabel.
  ///
  /// In fr, this message translates to:
  /// **'Province / Territoire pour le tirage'**
  String get examProvinceLabel;

  /// No description provided for @examProvinceUnspecifiedHint.
  ///
  /// In fr, this message translates to:
  /// **'Aucune province sélectionnée : seules les questions nationales seront incluses.'**
  String get examProvinceUnspecifiedHint;

  /// No description provided for @examOpenSettings.
  ///
  /// In fr, this message translates to:
  /// **'Choisir dans les réglages'**
  String get examOpenSettings;

  /// No description provided for @examPoolInfo.
  ///
  /// In fr, this message translates to:
  /// **'{count} questions disponibles dans votre banque'**
  String examPoolInfo(int count);

  /// No description provided for @examStartButton.
  ///
  /// In fr, this message translates to:
  /// **'Commencer l\'examen'**
  String get examStartButton;

  /// No description provided for @examNoQuestions.
  ///
  /// In fr, this message translates to:
  /// **'Aucune question disponible pour démarrer l\'examen.'**
  String get examNoQuestions;

  /// No description provided for @examQuestionProgress.
  ///
  /// In fr, this message translates to:
  /// **'Question {current} / {total}'**
  String examQuestionProgress(int current, int total);

  /// No description provided for @examAnsweredProgress.
  ///
  /// In fr, this message translates to:
  /// **'{answered} / {total} répondues'**
  String examAnsweredProgress(int answered, int total);

  /// No description provided for @examFlagQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Marquer'**
  String get examFlagQuestion;

  /// No description provided for @examUnflagQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Marquée'**
  String get examUnflagQuestion;

  /// No description provided for @examPreviousButton.
  ///
  /// In fr, this message translates to:
  /// **'Précédent'**
  String get examPreviousButton;

  /// No description provided for @examNextButton.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get examNextButton;

  /// No description provided for @examFinishButton.
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get examFinishButton;

  /// No description provided for @examFinishConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Terminer l\'examen ?'**
  String get examFinishConfirmTitle;

  /// No description provided for @examFinishConfirmBody.
  ///
  /// In fr, this message translates to:
  /// **'Il vous reste {count} question(s) sans réponse. Les questions sans réponse compteront comme fausses.'**
  String examFinishConfirmBody(int count);

  /// No description provided for @examFinishConfirmAction.
  ///
  /// In fr, this message translates to:
  /// **'Terminer quand même'**
  String get examFinishConfirmAction;

  /// No description provided for @examExitConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quitter l\'examen ?'**
  String get examExitConfirmTitle;

  /// No description provided for @examExitConfirmBody.
  ///
  /// In fr, this message translates to:
  /// **'Votre examen en cours sera annulé et ne sera pas enregistré.'**
  String get examExitConfirmBody;

  /// No description provided for @examExitConfirmAction.
  ///
  /// In fr, this message translates to:
  /// **'Quitter'**
  String get examExitConfirmAction;

  /// No description provided for @examGridLegendAnswered.
  ///
  /// In fr, this message translates to:
  /// **'Répondue'**
  String get examGridLegendAnswered;

  /// No description provided for @examGridLegendUnanswered.
  ///
  /// In fr, this message translates to:
  /// **'Non répondue'**
  String get examGridLegendUnanswered;

  /// No description provided for @examGridLegendFlagged.
  ///
  /// In fr, this message translates to:
  /// **'Marquée'**
  String get examGridLegendFlagged;

  /// No description provided for @examResultTitle.
  ///
  /// In fr, this message translates to:
  /// **'Résultat de l\'examen'**
  String get examResultTitle;

  /// No description provided for @examResultPassed.
  ///
  /// In fr, this message translates to:
  /// **'Examen réussi !'**
  String get examResultPassed;

  /// No description provided for @examResultFailed.
  ///
  /// In fr, this message translates to:
  /// **'Examen non réussi'**
  String get examResultFailed;

  /// No description provided for @examResultTimedOut.
  ///
  /// In fr, this message translates to:
  /// **'Temps écoulé'**
  String get examResultTimedOut;

  /// No description provided for @examResultScoreLabel.
  ///
  /// In fr, this message translates to:
  /// **'Score'**
  String get examResultScoreLabel;

  /// No description provided for @examResultTimeUsedLabel.
  ///
  /// In fr, this message translates to:
  /// **'Temps utilisé'**
  String get examResultTimeUsedLabel;

  /// No description provided for @examResultPassThreshold.
  ///
  /// In fr, this message translates to:
  /// **'Seuil de réussite : 75 % (15/20)'**
  String get examResultPassThreshold;

  /// No description provided for @examResultReviewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Correction détaillée'**
  String get examResultReviewTitle;

  /// No description provided for @examResultStatusCorrect.
  ///
  /// In fr, this message translates to:
  /// **'Correct'**
  String get examResultStatusCorrect;

  /// No description provided for @examResultStatusIncorrect.
  ///
  /// In fr, this message translates to:
  /// **'Incorrect'**
  String get examResultStatusIncorrect;

  /// No description provided for @examResultStatusUnanswered.
  ///
  /// In fr, this message translates to:
  /// **'Sans réponse'**
  String get examResultStatusUnanswered;

  /// No description provided for @examResultNewExamButton.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel examen'**
  String get examResultNewExamButton;

  /// No description provided for @examResultHomeButton.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get examResultHomeButton;

  /// No description provided for @examResultEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat d\'examen disponible.'**
  String get examResultEmpty;

  /// No description provided for @statsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Statistiques'**
  String get statsTitle;

  /// No description provided for @statsEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune activité pour le moment'**
  String get statsEmptyTitle;

  /// No description provided for @statsEmptySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Répondez à des questions en mode pratique ou passez un examen blanc pour suivre votre progression ici.'**
  String get statsEmptySubtitle;

  /// No description provided for @statsOverviewSection.
  ///
  /// In fr, this message translates to:
  /// **'Vue d\'ensemble'**
  String get statsOverviewSection;

  /// No description provided for @statsQuestionsSeenLabel.
  ///
  /// In fr, this message translates to:
  /// **'Questions vues'**
  String get statsQuestionsSeenLabel;

  /// No description provided for @statsQuestionsSeenValue.
  ///
  /// In fr, this message translates to:
  /// **'{seen} / {total}'**
  String statsQuestionsSeenValue(int seen, int total);

  /// No description provided for @statsGlobalAccuracyLabel.
  ///
  /// In fr, this message translates to:
  /// **'Taux de réussite'**
  String get statsGlobalAccuracyLabel;

  /// No description provided for @statsGlobalAccuracyDetail.
  ///
  /// In fr, this message translates to:
  /// **'{correct} / {answered} réponses exactes'**
  String statsGlobalAccuracyDetail(int correct, int answered);

  /// No description provided for @statsThemeMasterySection.
  ///
  /// In fr, this message translates to:
  /// **'Maîtrise par thème'**
  String get statsThemeMasterySection;

  /// No description provided for @statsThemeSeenDetail.
  ///
  /// In fr, this message translates to:
  /// **'{seen} / {total} vues'**
  String statsThemeSeenDetail(int seen, int total);

  /// No description provided for @statsNoAnswerYet.
  ///
  /// In fr, this message translates to:
  /// **'Non commencé'**
  String get statsNoAnswerYet;

  /// No description provided for @statsExamHistorySection.
  ///
  /// In fr, this message translates to:
  /// **'Historique des examens blancs'**
  String get statsExamHistorySection;

  /// No description provided for @statsExamEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun examen blanc passé pour le moment.'**
  String get statsExamEmpty;

  /// No description provided for @statsExamChartTitle.
  ///
  /// In fr, this message translates to:
  /// **'Évolution des derniers scores'**
  String get statsExamChartTitle;

  /// No description provided for @statsExamPassThreshold.
  ///
  /// In fr, this message translates to:
  /// **'Seuil de réussite : 75 %'**
  String get statsExamPassThreshold;

  /// No description provided for @statsExamScoreValue.
  ///
  /// In fr, this message translates to:
  /// **'{score} / {total} ({percent} %)'**
  String statsExamScoreValue(int score, int total, int percent);

  /// No description provided for @statsExamDurationMinutes.
  ///
  /// In fr, this message translates to:
  /// **'{minutes} min'**
  String statsExamDurationMinutes(int minutes);

  /// No description provided for @statsExamPassed.
  ///
  /// In fr, this message translates to:
  /// **'Réussi'**
  String get statsExamPassed;

  /// No description provided for @statsExamFailed.
  ///
  /// In fr, this message translates to:
  /// **'Échoué'**
  String get statsExamFailed;

  /// No description provided for @statsThemeHistoire.
  ///
  /// In fr, this message translates to:
  /// **'Histoire'**
  String get statsThemeHistoire;

  /// No description provided for @statsThemeGouvernement.
  ///
  /// In fr, this message translates to:
  /// **'Gouvernement'**
  String get statsThemeGouvernement;

  /// No description provided for @statsThemeDroits.
  ///
  /// In fr, this message translates to:
  /// **'Droits et responsabilités'**
  String get statsThemeDroits;

  /// No description provided for @statsThemeJustice.
  ///
  /// In fr, this message translates to:
  /// **'Système de justice'**
  String get statsThemeJustice;

  /// No description provided for @statsThemeGeographie.
  ///
  /// In fr, this message translates to:
  /// **'Géographie'**
  String get statsThemeGeographie;

  /// No description provided for @statsThemeSymboles.
  ///
  /// In fr, this message translates to:
  /// **'Symboles canadiens'**
  String get statsThemeSymboles;

  /// No description provided for @statsThemeEconomie.
  ///
  /// In fr, this message translates to:
  /// **'Économie'**
  String get statsThemeEconomie;

  /// No description provided for @statsThemeIdentite.
  ///
  /// In fr, this message translates to:
  /// **'Identité canadienne'**
  String get statsThemeIdentite;

  /// No description provided for @statsThemeProvince.
  ///
  /// In fr, this message translates to:
  /// **'Province ou territoire'**
  String get statsThemeProvince;

  /// No description provided for @reviewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Révision des erreurs'**
  String get reviewTitle;

  /// No description provided for @reviewEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune erreur à réviser'**
  String get reviewEmptyTitle;

  /// No description provided for @reviewEmptySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Bravo ! Vous n\'avez aucune question en erreur en attente de révision.'**
  String get reviewEmptySubtitle;

  /// No description provided for @reviewHeaderCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} question(s) à revoir'**
  String reviewHeaderCount(int count);

  /// No description provided for @reviewFilterAll.
  ///
  /// In fr, this message translates to:
  /// **'Tous ({count})'**
  String reviewFilterAll(int count);

  /// No description provided for @reviewFilterTheme.
  ///
  /// In fr, this message translates to:
  /// **'{theme} ({count})'**
  String reviewFilterTheme(String theme, int count);

  /// No description provided for @reviewPracticeButton.
  ///
  /// In fr, this message translates to:
  /// **'S\'entraîner sur ces questions'**
  String get reviewPracticeButton;

  /// No description provided for @reviewTapToInspect.
  ///
  /// In fr, this message translates to:
  /// **'Toucher pour voir la réponse et l\'explication'**
  String get reviewTapToInspect;

  /// No description provided for @reviewDetailTitle.
  ///
  /// In fr, this message translates to:
  /// **'Correction de la question'**
  String get reviewDetailTitle;

  /// No description provided for @reviewNoExplanation.
  ///
  /// In fr, this message translates to:
  /// **'Aucune explication supplémentaire disponible pour cette question.'**
  String get reviewNoExplanation;

  /// No description provided for @reviewClose.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get reviewClose;

  /// No description provided for @reviewQuizTitle.
  ///
  /// In fr, this message translates to:
  /// **'Entraînement ciblé'**
  String get reviewQuizTitle;

  /// No description provided for @reviewQuizProgress.
  ///
  /// In fr, this message translates to:
  /// **'Question {current} / {total}'**
  String reviewQuizProgress(int current, int total);

  /// No description provided for @reviewQuizCorrectFeedback.
  ///
  /// In fr, this message translates to:
  /// **'Bonne réponse ! Cette question sort de votre liste d\'erreurs.'**
  String get reviewQuizCorrectFeedback;

  /// No description provided for @reviewQuizWrongFeedback.
  ///
  /// In fr, this message translates to:
  /// **'Réponse incorrecte. Elle reste dans votre liste à réviser.'**
  String get reviewQuizWrongFeedback;

  /// No description provided for @reviewQuizNext.
  ///
  /// In fr, this message translates to:
  /// **'Question suivante'**
  String get reviewQuizNext;

  /// No description provided for @reviewQuizFinish.
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get reviewQuizFinish;

  /// No description provided for @reviewQuizCompletedSnack.
  ///
  /// In fr, this message translates to:
  /// **'Série terminée : {correct} / {total} corrigée(s).'**
  String reviewQuizCompletedSnack(int correct, int total);

  /// No description provided for @homeStreak.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 jour de suite} other{{count} jours de suite}}'**
  String homeStreak(int count);

  /// No description provided for @homeMasteryPercent.
  ///
  /// In fr, this message translates to:
  /// **'{percent} %'**
  String homeMasteryPercent(int percent);

  /// No description provided for @homeMasteryLabel.
  ///
  /// In fr, this message translates to:
  /// **'maîtrisé'**
  String get homeMasteryLabel;

  /// No description provided for @homeMasteryDetail.
  ///
  /// In fr, this message translates to:
  /// **'{mastered} questions sur {total}.'**
  String homeMasteryDetail(int mastered, int total);

  /// No description provided for @homeStartTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get homeStartTitle;

  /// No description provided for @homeContinueTitle.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get homeContinueTitle;

  /// No description provided for @homeContinueSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'{theme}, {count} questions'**
  String homeContinueSubtitle(String theme, int count);

  /// No description provided for @homeExamPill.
  ///
  /// In fr, this message translates to:
  /// **'20 questions en 45 min'**
  String get homeExamPill;

  /// No description provided for @homeReviewPillTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes erreurs'**
  String get homeReviewPillTitle;

  /// No description provided for @homeThemesHint.
  ///
  /// In fr, this message translates to:
  /// **'Touchez un thème pour vous entraîner'**
  String get homeThemesHint;

  /// No description provided for @homeMascotSemantics.
  ///
  /// In fr, this message translates to:
  /// **'Mascotte castor'**
  String get homeMascotSemantics;

  /// No description provided for @homeMascotStreakZeroTitle.
  ///
  /// In fr, this message translates to:
  /// **'0 jour de suite'**
  String get homeMascotStreakZeroTitle;

  /// No description provided for @homeMascotStreakZeroSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Répondez à une question pour lancer votre série.'**
  String get homeMascotStreakZeroSubtitle;

  /// No description provided for @homeMascotStreakSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Belle régularité ! Continuez votre élan aujourd\'hui.'**
  String get homeMascotStreakSubtitle;

  /// No description provided for @practiceCloseTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Quitter la série'**
  String get practiceCloseTooltip;

  /// No description provided for @practiceWrongNote.
  ///
  /// In fr, this message translates to:
  /// **'Cette question est ajoutée à vos erreurs.'**
  String get practiceWrongNote;

  /// No description provided for @practiceCorrectNote.
  ///
  /// In fr, this message translates to:
  /// **'Bien joué, continuez comme ça.'**
  String get practiceCorrectNote;

  /// No description provided for @settingsFeedbackSection.
  ///
  /// In fr, this message translates to:
  /// **'Retour et animations'**
  String get settingsFeedbackSection;

  /// No description provided for @settingsAnimationsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Animations'**
  String get settingsAnimationsLabel;

  /// No description provided for @settingsAnimationsHelper.
  ///
  /// In fr, this message translates to:
  /// **'Effets visuels et transitions pendant l\'entraînement.'**
  String get settingsAnimationsHelper;

  /// No description provided for @settingsSoundsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Sons'**
  String get settingsSoundsLabel;

  /// No description provided for @settingsSoundsHelper.
  ///
  /// In fr, this message translates to:
  /// **'Effets sonores lors des réponses et réussites.'**
  String get settingsSoundsHelper;

  /// No description provided for @settingsHapticsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Vibrations'**
  String get settingsHapticsLabel;

  /// No description provided for @settingsHapticsHelper.
  ///
  /// In fr, this message translates to:
  /// **'Retour haptique léger au toucher et à la correction.'**
  String get settingsHapticsHelper;

  /// No description provided for @practiceFeedbackGreat1.
  ///
  /// In fr, this message translates to:
  /// **'Bien joué !'**
  String get practiceFeedbackGreat1;

  /// No description provided for @practiceFeedbackGreat2.
  ///
  /// In fr, this message translates to:
  /// **'Exact !'**
  String get practiceFeedbackGreat2;

  /// No description provided for @practiceFeedbackGreat3.
  ///
  /// In fr, this message translates to:
  /// **'Parfait !'**
  String get practiceFeedbackGreat3;

  /// No description provided for @practiceFeedbackGreat4.
  ///
  /// In fr, this message translates to:
  /// **'Bravo !'**
  String get practiceFeedbackGreat4;

  /// No description provided for @practiceFeedbackGreat5.
  ///
  /// In fr, this message translates to:
  /// **'Impeccable !'**
  String get practiceFeedbackGreat5;

  /// No description provided for @practiceBannerCorrectAnswer.
  ///
  /// In fr, this message translates to:
  /// **'La bonne réponse : {answer}'**
  String practiceBannerCorrectAnswer(String answer);

  /// No description provided for @practiceStreakSemantics.
  ///
  /// In fr, this message translates to:
  /// **'{count} bonnes réponses d\'affilée'**
  String practiceStreakSemantics(int count);

  /// No description provided for @examResultEncouragement.
  ///
  /// In fr, this message translates to:
  /// **'Continuez vos révisions : consultez la correction ci-dessous pour cibler vos points à travailler.'**
  String get examResultEncouragement;

  /// No description provided for @examResultThresholdGaugeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Seuil de réussite : {pass}/{total}'**
  String examResultThresholdGaugeLabel(int pass, int total);

  /// No description provided for @practiceBeaverStart.
  ///
  /// In fr, this message translates to:
  /// **'C\'est parti pour {count} questions !'**
  String practiceBeaverStart(int count);

  /// No description provided for @practiceBeaverIdle1.
  ///
  /// In fr, this message translates to:
  /// **'Question {number} sur {total}. Prenez votre temps.'**
  String practiceBeaverIdle1(int number, int total);

  /// No description provided for @practiceBeaverIdle2.
  ///
  /// In fr, this message translates to:
  /// **'Lisez bien chaque réponse avant de choisir.'**
  String get practiceBeaverIdle2;

  /// No description provided for @practiceBeaverLast.
  ///
  /// In fr, this message translates to:
  /// **'Dernière question, finissez en beauté !'**
  String get practiceBeaverLast;

  /// No description provided for @practiceBeaverMilestoneTitle.
  ///
  /// In fr, this message translates to:
  /// **'{count} d\'affilée !'**
  String practiceBeaverMilestoneTitle(int count);

  /// No description provided for @practiceBeaverMilestoneBody.
  ///
  /// In fr, this message translates to:
  /// **'Belle lancée, continuez comme ça.'**
  String get practiceBeaverMilestoneBody;

  /// No description provided for @practiceBeaverStreakBody.
  ///
  /// In fr, this message translates to:
  /// **'{count} bonnes réponses de suite.'**
  String practiceBeaverStreakBody(int count);

  /// No description provided for @practiceBeaverWrongTitle.
  ///
  /// In fr, this message translates to:
  /// **'Presque.'**
  String get practiceBeaverWrongTitle;

  /// No description provided for @practiceBeaverWrongBody.
  ///
  /// In fr, this message translates to:
  /// **'La bonne réponse est indiquée en bas.'**
  String get practiceBeaverWrongBody;

  /// No description provided for @practiceBeaverStreakLostTitle.
  ///
  /// In fr, this message translates to:
  /// **'La série de {count} s\'arrête.'**
  String practiceBeaverStreakLostTitle(int count);

  /// No description provided for @practiceBeaverStreakLostBody.
  ///
  /// In fr, this message translates to:
  /// **'Pas grave, on repart !'**
  String get practiceBeaverStreakLostBody;

  /// No description provided for @practiceBeaverWrongAgainTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pas de panique.'**
  String get practiceBeaverWrongAgainTitle;

  /// No description provided for @practiceBeaverWrongAgainBody.
  ///
  /// In fr, this message translates to:
  /// **'Prenez le temps de lire l\'explication.'**
  String get practiceBeaverWrongAgainBody;

  /// No description provided for @resultBeaverPerfectTitle.
  ///
  /// In fr, this message translates to:
  /// **'Sans faute !'**
  String get resultBeaverPerfectTitle;

  /// No description provided for @practiceResultPerfectBody.
  ///
  /// In fr, this message translates to:
  /// **'{total} bonnes réponses sur {total}, rien à revoir. Le vrai examen n\'a qu\'à bien se tenir.'**
  String practiceResultPerfectBody(int total);

  /// No description provided for @practiceResultGreatTitle.
  ///
  /// In fr, this message translates to:
  /// **'Très bien !'**
  String get practiceResultGreatTitle;

  /// No description provided for @practiceResultKeepGoingTitle.
  ///
  /// In fr, this message translates to:
  /// **'On s\'accroche !'**
  String get practiceResultKeepGoingTitle;

  /// No description provided for @practiceResultBestStreak.
  ///
  /// In fr, this message translates to:
  /// **'Meilleure série : {count} d\'affilée.'**
  String practiceResultBestStreak(int count);

  /// No description provided for @practiceResultReview.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Il reste 1 question à revoir.} other{Il reste {count} questions à revoir.}}'**
  String practiceResultReview(int count);

  /// No description provided for @practiceResultRetryHint.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 question à retravailler : réessayez-la tout de suite avec le bouton en bas.} other{{count} questions à retravailler : réessayez-les tout de suite avec le bouton en bas.}}'**
  String practiceResultRetryHint(int count);

  /// No description provided for @examResultBeaverPerfectBody.
  ///
  /// In fr, this message translates to:
  /// **'{total} sur {total}. Le vrai examen n\'a qu\'à bien se tenir.'**
  String examResultBeaverPerfectBody(int total);

  /// No description provided for @examResultBeaverPassedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réussi !'**
  String get examResultBeaverPassedTitle;

  /// No description provided for @examResultBeaverPassedBody.
  ///
  /// In fr, this message translates to:
  /// **'{score} sur {total}, il en fallait {pass}. Continuez comme ça jusqu\'au jour J.'**
  String examResultBeaverPassedBody(int score, int total, int pass);

  /// No description provided for @examResultBeaverJustTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réussi, de justesse !'**
  String get examResultBeaverJustTitle;

  /// No description provided for @examResultBeaverJustBody.
  ///
  /// In fr, this message translates to:
  /// **'Pile le minimum requis. Un autre examen blanc pour prendre de la marge ?'**
  String get examResultBeaverJustBody;

  /// No description provided for @examResultBeaverCloseTitle.
  ///
  /// In fr, this message translates to:
  /// **'Si près du but !'**
  String get examResultBeaverCloseTitle;

  /// No description provided for @examResultBeaverCloseBody.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Il manquait une seule bonne réponse. La correction ci-dessous montre laquelle revoir.} other{Il manquait {count} bonnes réponses. La correction ci-dessous montre lesquelles revoir.}}'**
  String examResultBeaverCloseBody(int count);

  /// No description provided for @examResultBeaverFailedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore.'**
  String get examResultBeaverFailedTitle;

  /// No description provided for @reportButtonTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Signaler un problème avec cette question'**
  String get reportButtonTooltip;

  /// No description provided for @reportButtonTooltipDone.
  ///
  /// In fr, this message translates to:
  /// **'Question déjà signalée'**
  String get reportButtonTooltipDone;

  /// No description provided for @reportSheetTitle.
  ///
  /// In fr, this message translates to:
  /// **'Signaler un problème'**
  String get reportSheetTitle;

  /// No description provided for @reportSheetQuestionId.
  ///
  /// In fr, this message translates to:
  /// **'Question n° {id}'**
  String reportSheetQuestionId(int id);

  /// No description provided for @reportSheetAlreadyReported.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez déjà signalé cette question. Vous pouvez ajouter un autre signalement.'**
  String get reportSheetAlreadyReported;

  /// No description provided for @reportSheetCategoryLabel.
  ///
  /// In fr, this message translates to:
  /// **'Quel est le problème ?'**
  String get reportSheetCategoryLabel;

  /// No description provided for @reportCategoryWrongAnswer.
  ///
  /// In fr, this message translates to:
  /// **'Réponse incorrecte'**
  String get reportCategoryWrongAnswer;

  /// No description provided for @reportCategoryWrongExplanation.
  ///
  /// In fr, this message translates to:
  /// **'Explication erronée'**
  String get reportCategoryWrongExplanation;

  /// No description provided for @reportCategoryTypoTranslation.
  ///
  /// In fr, this message translates to:
  /// **'Faute ou traduction'**
  String get reportCategoryTypoTranslation;

  /// No description provided for @reportCategoryOutdated.
  ///
  /// In fr, this message translates to:
  /// **'Information périmée'**
  String get reportCategoryOutdated;

  /// No description provided for @reportCategoryOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get reportCategoryOther;

  /// No description provided for @reportSheetCommentLabel.
  ///
  /// In fr, this message translates to:
  /// **'Précisions (facultatif)'**
  String get reportSheetCommentLabel;

  /// No description provided for @reportSheetCommentHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : la bonne réponse est…, source…'**
  String get reportSheetCommentHint;

  /// No description provided for @reportSheetPrivacy.
  ///
  /// In fr, this message translates to:
  /// **'Seuls la question, votre réponse, votre commentaire, la langue, la province et la version de l\'app sont envoyés.'**
  String get reportSheetPrivacy;

  /// No description provided for @reportSheetSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get reportSheetSend;

  /// No description provided for @reportThanksSent.
  ///
  /// In fr, this message translates to:
  /// **'Merci ! Votre signalement a été envoyé.'**
  String get reportThanksSent;

  /// No description provided for @reportThanksQueued.
  ///
  /// In fr, this message translates to:
  /// **'Merci ! Votre signalement sera envoyé dès que vous serez connecté.'**
  String get reportThanksQueued;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
