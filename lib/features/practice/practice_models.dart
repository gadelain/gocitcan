import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/models/question.dart';
import '../../core/progress/progress_models.dart';
import '../../l10n/app_localizations.dart';

/// Number of questions to draw for a practice session.
enum PracticeQuestionCount {
  ten(10, '10'),
  twenty(20, '20'),
  thirty(30, '30'),
  forty(40, '40'),

  /// Whole pool. Not offered in the selector; used by the errors-only mode.
  all(null, 'all');

  const PracticeQuestionCount(this.limit, this.queryValue);

  final int? limit;
  final String queryValue;

  /// Steps shown in the question-count selector (10 / 20 / 30 / 40).
  static const List<PracticeQuestionCount> selectable = [
    ten,
    twenty,
    thirty,
    forty,
  ];

  /// Whether this step can be offered when [available] questions match.
  ///
  /// Numeric steps larger than [available] are not offered, except [ten],
  /// which stays available (and draws every question) for small pools.
  /// [all] always is.
  bool isAvailableFor(int available) =>
      limit == null || limit! <= available || this == ten;

  /// This step, or the largest selectable step that fits [available].
  PracticeQuestionCount effectiveFor(int available) {
    if (isAvailableFor(available)) return this;
    return selectable.lastWhere((step) => step.isAvailableFor(available));
  }

  /// Number of questions a session drawn from [available] questions contains.
  int drawCountFor(int available) =>
      limit == null ? available : (limit! < available ? limit! : available);

  static PracticeQuestionCount fromQuery(
    String? value, {
    PracticeQuestionCount fallback = PracticeQuestionCount.ten,
  }) {
    switch (value) {
      case '10':
        return PracticeQuestionCount.ten;
      case '20':
        return PracticeQuestionCount.twenty;
      case '30':
        return PracticeQuestionCount.thirty;
      case '40':
        return PracticeQuestionCount.forty;
      case 'all':
        return PracticeQuestionCount.all;
      default:
        return fallback;
    }
  }
}

/// Configuration for launching a practice quiz session.
@immutable
class PracticeConfig {
  const PracticeConfig({
    this.theme,
    this.questionCount = PracticeQuestionCount.ten,
    this.prioritizeUnseenOrWrong = false,
    this.errorsOnly = false,
  });

  /// Parses configuration from `/practice/quiz` route query parameters.
  ///
  /// Supports e.g. `/practice/quiz?mode=errors`,
  /// `/practice/quiz?theme=histoire&count=20&prioritize=true`.
  factory PracticeConfig.fromQueryParameters(Map<String, String> params) {
    final errorsOnly = params['mode'] == 'errors';
    final rawTheme = params['theme'];
    final theme = (rawTheme != null && kQuestionThemes.contains(rawTheme))
        ? rawTheme
        : null;
    final defaultCount = errorsOnly
        ? PracticeQuestionCount.all
        : PracticeQuestionCount.ten;
    final questionCount = PracticeQuestionCount.fromQuery(
      params['count'],
      fallback: defaultCount,
    );
    final prioritize = params['prioritize'] == 'true';

    return PracticeConfig(
      theme: theme,
      questionCount: questionCount,
      prioritizeUnseenOrWrong: prioritize,
      errorsOnly: errorsOnly,
    );
  }

  /// Selected theme key (from [kQuestionThemes]), or `null` for all themes.
  final String? theme;
  final PracticeQuestionCount questionCount;
  final bool prioritizeUnseenOrWrong;
  final bool errorsOnly;

  /// Converts this configuration into route query parameters for `/practice/quiz`.
  Map<String, String> toQueryParameters() {
    return {
      'theme': ?theme,
      'count': questionCount.queryValue,
      if (prioritizeUnseenOrWrong) 'prioritize': 'true',
      if (errorsOnly) 'mode': 'errors',
    };
  }

  /// Builds the `/practice/quiz` URI string for GoRouter navigation.
  String toQuizRoute() {
    return Uri(
      path: '/practice/quiz',
      queryParameters: toQueryParameters(),
    ).toString();
  }

  PracticeConfig copyWith({
    String? Function()? theme,
    PracticeQuestionCount? questionCount,
    bool? prioritizeUnseenOrWrong,
    bool? errorsOnly,
  }) {
    return PracticeConfig(
      theme: theme != null ? theme() : this.theme,
      questionCount: questionCount ?? this.questionCount,
      prioritizeUnseenOrWrong:
          prioritizeUnseenOrWrong ?? this.prioritizeUnseenOrWrong,
      errorsOnly: errorsOnly ?? this.errorsOnly,
    );
  }
}

/// Filters [pool] according to [config] and [progress].
List<Question> filterPracticeQuestions(
  List<Question> pool,
  ProgressState progress,
  PracticeConfig config,
) {
  final wrongIds = config.errorsOnly
      ? progress.wrongQuestionIds.toSet()
      : const <int>{};
  return [
    for (final q in pool)
      if ((config.theme == null || q.theme == config.theme) &&
          (!config.errorsOnly || wrongIds.contains(q.id)))
        q,
  ];
}

/// Builds an ordered list of [PresentedQuestion]s for a practice session.
List<PresentedQuestion> buildPracticeSession(
  List<Question> pool,
  ProgressState progress,
  PracticeConfig config, {
  Random? random,
}) {
  final candidates = filterPracticeQuestions(pool, progress, config);
  if (candidates.isEmpty) return const [];

  final rng = random ?? Random();
  final List<Question> ordered;

  if (config.prioritizeUnseenOrWrong && !config.errorsOnly) {
    final priority = <Question>[];
    final mastered = <Question>[];
    for (final q in candidates) {
      final stat = progress.stats[q.id];
      if (stat == null || !stat.lastCorrect) {
        priority.add(q);
      } else {
        mastered.add(q);
      }
    }
    priority.shuffle(rng);
    mastered.shuffle(rng);
    ordered = [...priority, ...mastered];
  } else {
    ordered = List<Question>.of(candidates)..shuffle(rng);
  }

  final limit = config.questionCount.limit;
  final takeCount = limit == null ? ordered.length : min(limit, ordered.length);

  return List<PresentedQuestion>.unmodifiable([
    for (var i = 0; i < takeCount; i++)
      PresentedQuestion.shuffled(ordered[i], rng),
  ]);
}

/// Computes the mastery percentage (0..100) for [questions] given [progress].
///
/// A question is considered mastered when its latest answer was correct.
int computeMasteryPercent(List<Question> questions, ProgressState progress) {
  if (questions.isEmpty) return 0;
  var mastered = 0;
  for (final q in questions) {
    if (progress.stats[q.id]?.lastCorrect == true) {
      mastered++;
    }
  }
  return ((mastered / questions.length) * 100).round();
}

/// Returns the localized display label for a theme key from [kQuestionThemes].
String practiceThemeLabel(AppLocalizations l10n, String? theme) {
  switch (theme) {
    case null:
      return l10n.practiceAllThemes;
    case 'histoire':
      return l10n.practiceThemeHistoire;
    case 'gouvernement':
      return l10n.practiceThemeGouvernement;
    case 'droits':
      return l10n.practiceThemeDroits;
    case 'justice':
      return l10n.practiceThemeJustice;
    case 'geographie':
      return l10n.practiceThemeGeographie;
    case 'symboles':
      return l10n.practiceThemeSymboles;
    case 'economie':
      return l10n.practiceThemeEconomie;
    case 'identite':
      return l10n.practiceThemeIdentite;
    case 'province':
      return l10n.practiceThemeProvince;
    default:
      return theme;
  }
}

/// Returns an icon representing a theme key from [kQuestionThemes].
IconData practiceThemeIcon(String? theme) {
  switch (theme) {
    case null:
      return Icons.apps_outlined;
    case 'histoire':
      return Icons.history_edu_outlined;
    case 'gouvernement':
      return Icons.account_balance_outlined;
    case 'droits':
      return Icons.gavel_outlined;
    case 'justice':
      return Icons.balance_outlined;
    case 'geographie':
      return Icons.public_outlined;
    case 'symboles':
      return Icons.flag_outlined;
    case 'economie':
      return Icons.trending_up_outlined;
    case 'identite':
      return Icons.groups_outlined;
    case 'province':
      return Icons.location_city_outlined;
    default:
      return Icons.quiz_outlined;
  }
}
