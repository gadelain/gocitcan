import 'dart:async';
import 'dart:math';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/question_repository.dart';
import '../../core/feedback/feedback_service.dart';
import '../../core/models/question.dart';
import '../../core/progress/progress_provider.dart';
import '../../core/reports/report_sheet.dart';
import '../../core/settings/settings_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/erable_widgets.dart';
import '../../core/widgets/maple_leaf_particles.dart';
import '../../core/widgets/question_card.dart';
import '../../core/widgets/result_beaver_mascot.dart';
import '../../l10n/app_localizations.dart';
import 'practice_beaver.dart' show isPracticeStreakActive;
import 'practice_models.dart';

/// Événements de réponse exposés par [PracticeQuizScreenState] afin de piloter
/// ultérieurement une mascotte (ex. state machine Rive) sans coupler l'écran à
/// un moteur d'animation externe.
enum PracticeAnswerEvent {
  /// Attente d'une réponse sur la question courante.
  idle,

  /// L'utilisateur vient de toucher une tuile de réponse.
  tap,

  /// Réponse validée comme exacte.
  correct,

  /// Réponse validée comme incorrecte.
  wrong,
}

/// Constructeur optionnel pour brancher une mascotte réactive au-dessus de
/// l'énoncé de la question dans [PracticeQuizScreen].
///
/// Reçoit la série courante ([streak]) et le flux broadcast d'événements de
/// réponse ([events]).
typedef PracticeMascotBuilder = Widget Function(
  BuildContext context,
  int streak,
  Stream<PracticeAnswerEvent> events,
);

/// Position de la question courante, exposée à la mascotte pour personnaliser
/// ses messages (début de série, dernière question…).
@immutable
class PracticeNarration {
  const PracticeNarration({
    required this.questionNumber,
    required this.totalQuestions,
  });

  /// Numéro de la question courante, à partir de 1.
  final int questionNumber;
  final int totalQuestions;

  bool get isFirst => questionNumber == 1;
  bool get isLast => questionNumber == totalQuestions;

  @override
  bool operator ==(Object other) =>
      other is PracticeNarration &&
      other.questionNumber == questionNumber &&
      other.totalQuestions == totalQuestions;

  @override
  int get hashCode => Object.hash(questionNumber, totalQuestions);
}

/// Fournit [PracticeNarration] à la mascotte placée au-dessus de la question.
class PracticeNarrationScope extends InheritedWidget {
  const PracticeNarrationScope({
    super.key,
    required this.narration,
    required super.child,
  });

  final PracticeNarration narration;

  static PracticeNarration? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<PracticeNarrationScope>()
      ?.narration;

  @override
  bool updateShouldNotify(PracticeNarrationScope oldWidget) =>
      narration != oldWidget.narration;
}

class PracticeQuizScreen extends ConsumerStatefulWidget {
  const PracticeQuizScreen({
    super.key,
    this.initialConfig,
    this.random,
    this.mascot,
    this.mascotBuilder,
  });

  /// Optional config override (primarily for tests). When omitted, config is
  /// read from GoRouter query parameters (e.g. `/practice/quiz?mode=errors`).
  final PracticeConfig? initialConfig;

  /// Optional RNG for deterministic shuffling in tests.
  final Random? random;

  /// Emplacement statique optionnel pour afficher une mascotte au-dessus de
  /// l'énoncé de la question. Ignoré si [mascotBuilder] est fourni.
  final Widget? mascot;

  /// Emplacement réactif optionnel pour brancher une future mascotte Rive
  /// abonnée à la série ([streak]) et au flux [PracticeAnswerEvent].
  final PracticeMascotBuilder? mascotBuilder;

  @override
  ConsumerState<PracticeQuizScreen> createState() => PracticeQuizScreenState();
}

class _MissedAttempt {
  const _MissedAttempt({required this.question, required this.selectedIndex});

  final PresentedQuestion question;
  final int selectedIndex;
}

/// État public de [PracticeQuizScreen], exposant [streak], [lastAnswerEvent] et
/// [answerEvents] pour permettre l'intégration ultérieure d'une mascotte.
class PracticeQuizScreenState extends ConsumerState<PracticeQuizScreen> {
  PracticeConfig? _config;
  List<PresentedQuestion>? _questions;
  int _sessionGeneration = 0;
  int _currentIndex = 0;
  int? _selectedIndex;
  int _score = 0;
  int _answeredCount = 0;
  int _streak = 0;
  int _bestStreak = 0;
  final List<_MissedAttempt> _missed = [];
  bool _finished = false;

  final StreamController<PracticeAnswerEvent> _answerEventController =
      StreamController<PracticeAnswerEvent>.broadcast();
  PracticeAnswerEvent _lastAnswerEvent = PracticeAnswerEvent.idle;

  /// Nombre de bonnes réponses consécutives dans la session courante.
  int get streak => _streak;

  /// Dernier événement de réponse émis.
  PracticeAnswerEvent get lastAnswerEvent => _lastAnswerEvent;

  /// Flux broadcast d'événements ([PracticeAnswerEvent]) destiné à une future
  /// mascotte (ex. Rive).
  Stream<PracticeAnswerEvent> get answerEvents => _answerEventController.stream;

  void _emitEvent(PracticeAnswerEvent event) {
    _lastAnswerEvent = event;
    if (!_answerEventController.isClosed) {
      _answerEventController.add(event);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _config ??= _resolveConfig();
  }

  @override
  void dispose() {
    _answerEventController.close();
    super.dispose();
  }

  PracticeConfig _resolveConfig() {
    if (widget.initialConfig != null) {
      return widget.initialConfig!;
    }
    try {
      final state = GoRouterState.of(context);
      return PracticeConfig.fromQueryParameters(state.uri.queryParameters);
    } catch (_) {
      return const PracticeConfig();
    }
  }

  void _initSessionIfNeeded(List<Question> pool) {
    if (_questions != null) return;
    final config = _config ?? const PracticeConfig();
    final progress = ref.read(progressProvider);
    _questions = buildPracticeSession(
      pool,
      progress,
      config,
      random: widget.random,
    );
  }

  void _onOptionTapFeedback() {
    if (_selectedIndex != null) return;
    _emitEvent(PracticeAnswerEvent.tap);
    unawaited(ref.read(feedbackServiceProvider).tap());
  }

  void _onSelectOption(int optionIndex) {
    if (_selectedIndex != null) return;
    final current = _questions![_currentIndex];
    final isCorrect = optionIndex == current.correctIndex;
    final feedback = ref.read(feedbackServiceProvider);

    setState(() {
      _selectedIndex = optionIndex;
      _answeredCount++;
      if (isCorrect) {
        _score++;
        _streak++;
        if (_streak > _bestStreak) _bestStreak = _streak;
      } else {
        _streak = 0;
        _missed.add(
          _MissedAttempt(question: current, selectedIndex: optionIndex),
        );
      }
    });

    if (isCorrect) {
      _emitEvent(PracticeAnswerEvent.correct);
      unawaited(feedback.correct());
    } else {
      _emitEvent(PracticeAnswerEvent.wrong);
      unawaited(feedback.wrong());
    }

    ref.read(progressProvider.notifier).recordAnswer(current.id, isCorrect);
  }

  void _onNext() {
    final questions = _questions!;
    final feedback = ref.read(feedbackServiceProvider);
    unawaited(feedback.tap());

    if (_currentIndex + 1 < questions.length) {
      setState(() {
        _currentIndex++;
        _selectedIndex = null;
      });
      _emitEvent(PracticeAnswerEvent.idle);
    } else {
      final isSuccess =
          questions.isNotEmpty && (_score / questions.length) >= 0.75;
      setState(() {
        _finished = true;
      });
      _emitEvent(PracticeAnswerEvent.idle);
      if (isSuccess) {
        unawaited(feedback.success());
      }
    }
  }

  void _onRetryMissed() {
    if (_missed.isEmpty) return;
    final rng = widget.random ?? Random();
    final retryQuestions = List<PresentedQuestion>.unmodifiable([
      for (final attempt in _missed)
        PresentedQuestion.shuffled(attempt.question.question, rng),
    ]);
    setState(() {
      _sessionGeneration++;
      _questions = retryQuestions;
      _currentIndex = 0;
      _selectedIndex = null;
      _score = 0;
      _answeredCount = 0;
      _streak = 0;
      _bestStreak = 0;
      _missed.clear();
      _finished = false;
    });
    _emitEvent(PracticeAnswerEvent.idle);
  }

  void _onExit(BuildContext context) {
    try {
      if (context.canPop()) {
        context.pop();
        return;
      }
      context.go('/practice');
    } catch (_) {
      Navigator.of(context).maybePop();
    }
  }

  String _positiveTitle(AppLocalizations l10n, int seed) {
    final titles = [
      l10n.practiceFeedbackGreat1,
      l10n.practiceFeedbackGreat2,
      l10n.practiceFeedbackGreat3,
      l10n.practiceFeedbackGreat4,
      l10n.practiceFeedbackGreat5,
    ];
    return titles[seed.abs() % titles.length];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final poolAsync = ref.watch(questionPoolProvider);
    final languageCode = ref.watch(
      settingsProvider.select((s) => s.languageCode),
    );
    final animationsSetting = ref.watch(
      settingsProvider.select((s) => s.animationsEnabled),
    );
    final effectiveAnimate = animationsActive(
      context,
      settingEnabled: animationsSetting,
    );
    final config = _config ?? const PracticeConfig();
    final appBarTitle = config.errorsOnly
        ? l10n.practiceQuizErrorsTitle
        : config.theme != null
        ? practiceThemeLabel(l10n, config.theme)
        : l10n.practiceQuizTitle;

    return poolAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(appBarTitle)),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Scaffold(
        appBar: AppBar(title: Text(appBarTitle)),
        body: Center(
          child: Text(
            l10n.commonError,
            style: TextStyle(color: colorScheme.error),
          ),
        ),
      ),
      data: (pool) {
        _initSessionIfNeeded(pool);
        final questions = _questions!;
        if (questions.isEmpty) {
          return _buildEmptyState(context, appBarTitle, config.errorsOnly);
        }
        if (_finished) {
          return _buildSummary(
            context,
            appBarTitle,
            languageCode,
            questions.length,
            effectiveAnimate,
          );
        }
        return _buildQuiz(
          context,
          appBarTitle,
          languageCode,
          questions,
          effectiveAnimate,
          animationsSetting,
        );
      },
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    String appBarTitle,
    bool errorsOnly,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);

    return Scaffold(
      appBar: erableRedAppBar(context, rounded: true, title: Text(appBarTitle)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: errorsOnly ? palette.successSoft : palette.blush,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      errorsOnly
                          ? Icons.check_circle_outline_rounded
                          : Icons.quiz_outlined,
                      size: 44,
                      color: errorsOnly ? palette.success : palette.red,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  errorsOnly
                      ? l10n.practiceEmptyErrorsTitle
                      : l10n.practiceNoQuestionsAvailable,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                if (errorsOnly) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.practiceEmptyErrorsSubtitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: palette.ink.withValues(alpha: 0.7),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                ChunkyEdge(
                  enabled: true,
                  child: FilledButton(
                    onPressed: () => _onExit(context),
                    child: Text(l10n.commonBack),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuiz(
    BuildContext context,
    String appBarTitle,
    String languageCode,
    List<PresentedQuestion> questions,
    bool effectiveAnimate,
    bool animationsSetting,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);

    final current = questions[_currentIndex];
    final hasAnswered = _selectedIndex != null;
    final isCorrect = hasAnswered && _selectedIndex == current.correctIndex;
    final progressValue =
        (_currentIndex + (hasAnswered ? 1 : 0)) / questions.length;
    final questionKey = ValueKey<String>(
      'practice_q_${_sessionGeneration}_${_currentIndex}_${current.id}',
    );
    final mascotWidget =
        widget.mascotBuilder?.call(context, _streak, answerEvents) ??
        widget.mascot;

    final continueEdgeColor = isCorrect
        ? Color.lerp(palette.success, palette.ink, 0.35)!
        : palette.deepRed;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        leading: IconButton(
          tooltip: l10n.practiceCloseTooltip,
          icon: const Icon(Icons.close_rounded),
          onPressed: () => _onExit(context),
        ),
        title: Row(
          children: [
            Expanded(
              child: TweenAnimationBuilder<Color?>(
                tween: ColorTween(
                  end: isPracticeStreakActive(_streak)
                      ? kStreakGold
                      : palette.red,
                ),
                duration: effectiveAnimate
                    ? const Duration(milliseconds: 260)
                    : Duration.zero,
                builder: (context, fillColor, _) => SpringChunkyProgressBar(
                  key: const Key('practice_progress_bar'),
                  value: progressValue,
                  height: 14,
                  color: fillColor ?? palette.red,
                  trackColor: palette.track,
                  animate: effectiveAnimate,
                ),
              ),
            ),
            if (isPracticeStreakActive(_streak)) ...[
              const SizedBox(width: 8),
              _StreakBadge(streak: _streak, animate: effectiveAnimate),
            ],
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 10, end: 16),
            child: Center(
              child: Text(
                l10n.practiceQuestionProgress(
                  _currentIndex + 1,
                  questions.length,
                ),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: palette.red,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  16,
                  20,
                  hasAnswered ? 240 : 24,
                ),
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: palette.blush,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            appBarTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.brightness == Brightness.dark
                                  ? palette.ink
                                  : palette.deepRed,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        l10n.practiceCurrentScore(_score, _answeredCount),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: palette.ink.withValues(alpha: 0.6),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (mascotWidget != null) ...[
                    PracticeNarrationScope(
                      narration: PracticeNarration(
                        questionNumber: _currentIndex + 1,
                        totalQuestions: questions.length,
                      ),
                      child: mascotWidget,
                    ),
                    const SizedBox(height: 14),
                  ],
                  ClipRect(
                    child: AnimatedSwitcher(
                      duration: effectiveAnimate
                          ? const Duration(milliseconds: 280)
                          : Duration.zero,
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      layoutBuilder: (currentChild, previousChildren) => Stack(
                        alignment: Alignment.topCenter,
                        children: [...previousChildren, ?currentChild],
                      ),
                      transitionBuilder: (child, animation) {
                        if (!effectiveAnimate) return child;
                        final isIncoming = child.key == questionKey;
                        final offsetTween = isIncoming
                            ? Tween<Offset>(
                                begin: const Offset(1.0, 0.0),
                                end: Offset.zero,
                              )
                            : Tween<Offset>(
                                begin: const Offset(-1.0, 0.0),
                                end: Offset.zero,
                              );
                        return SlideTransition(
                          position: offsetTween.animate(animation),
                          child: FadeTransition(
                            opacity: animation,
                            child: child,
                          ),
                        );
                      },
                      child: KeyedSubtree(
                        key: questionKey,
                        child: QuestionCard(
                          question: current,
                          languageCode: languageCode,
                          selectedIndex: _selectedIndex,
                          showResult: hasAnswered,
                          showExplanation: false,
                          animateFeedback: true,
                          animationsEnabled: animationsSetting,
                          onOptionTapFeedback: hasAnswered
                              ? null
                              : _onOptionTapFeedback,
                          onSelectOption: hasAnswered ? null : _onSelectOption,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (hasAnswered)
            Positioned(
              left: 0,
              right: 0,
              bottom: -24,
              child: _AnswerBanner(
                key: ValueKey<String>(
                  'banner_${_sessionGeneration}_${_currentIndex}_$isCorrect',
                ),
                isCorrect: isCorrect,
                title: isCorrect
                    ? _positiveTitle(l10n, _currentIndex + current.id)
                    : l10n.practiceFeedbackWrong,
                correctAnswer: current.options(
                  languageCode,
                )[current.correctIndex],
                explanation: current.explanation(languageCode),
                trailingBuilder: (accent) => QuestionReportButton(
                  question: current,
                  languageCode: languageCode,
                  selectedIndex: _selectedIndex,
                  color: accent,
                ),
                animate: effectiveAnimate,
                overskirt: 24,
                continueButton: ChunkyEdge(
                  enabled: true,
                  edgeColor: continueEdgeColor,
                  child: FilledButton(
                    key: const Key('practice_next_button'),
                    style: isCorrect
                        ? FilledButton.styleFrom(
                            backgroundColor: palette.success,
                            foregroundColor: Colors.white,
                          )
                        : null,
                    onPressed: _onNext,
                    child: Text(
                      l10n.commonContinue,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Texte de la grande bulle du castor en fin de série : sans faute,
  /// meilleure série et questions restantes, ou invitation à réessayer.
  (String, String) _summaryBubble(
    AppLocalizations l10n, {
    required int total,
    required bool isCelebration,
  }) {
    final missed = _missed.length;
    if (total > 0 && missed == 0) {
      return (
        l10n.resultBeaverPerfectTitle,
        l10n.practiceResultPerfectBody(total),
      );
    }
    if (isCelebration) {
      final parts = [
        if (_bestStreak >= 3) l10n.practiceResultBestStreak(_bestStreak),
        l10n.practiceResultReview(missed),
      ];
      return (l10n.practiceResultGreatTitle, parts.join(' '));
    }
    return (
      l10n.practiceResultKeepGoingTitle,
      l10n.practiceResultRetryHint(missed),
    );
  }

  Widget _buildSummary(
    BuildContext context,
    String appBarTitle,
    String languageCode,
    int total,
    bool effectiveAnimate,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final ratio = total == 0 ? 0.0 : _score / total;
    final percent = total == 0 ? 0 : (ratio * 100).round();
    final isCelebration = total > 0 && ratio >= 0.75;
    const onRed = Colors.white;
    final (bubbleTitle, bubbleMessage) = _summaryBubble(
      l10n,
      total: total,
      isCelebration: isCelebration,
    );

    return Scaffold(
      appBar: erableRedAppBar(context, title: Text(l10n.practiceSummaryTitle)),
      body: Stack(
        fit: StackFit.expand,
        children: [
          ListView(
            padding: EdgeInsets.zero,
            children: [
              ErableHeroPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ResultBeaverMascot(
                      key: const Key('practice_summary_beaver'),
                      bubbleKey: const Key('practice_summary_bubble'),
                      isVictory: isCelebration,
                      animate: effectiveAnimate,
                      title: bubbleTitle,
                      message: bubbleMessage,
                      semanticLabel: l10n.homeMascotSemantics,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        MapleLeafGauge(
                          value: ratio,
                          size: 104,
                          animate: effectiveAnimate,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                appBarTitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: onRed.withValues(alpha: 0.85),
                                ),
                              ),
                              const SizedBox(height: 2),
                              TweenAnimationBuilder<double>(
                                tween: Tween<double>(
                                  begin: effectiveAnimate ? 0 : 1,
                                  end: 1,
                                ),
                                duration: effectiveAnimate
                                    ? const Duration(milliseconds: 850)
                                    : Duration.zero,
                                curve: Curves.easeOutCubic,
                                builder: (context, t, _) {
                                  final shownScore = (_score * t).round();
                                  final shownPercent = (percent * t).round();
                                  return FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: AlignmentDirectional.centerStart,
                                    child: Text(
                                      l10n.practiceSummaryScore(
                                        shownScore,
                                        total,
                                        shownPercent,
                                      ),
                                      style: theme.textTheme.headlineMedium
                                          ?.copyWith(
                                            color: onRed,
                                            height: 1.1,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (_missed.isNotEmpty)
                ErableConstrained(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ErableSectionTitle(
                          l10n.practiceSummaryMissedTitle(_missed.length),
                        ),
                        const SizedBox(height: 10),
                        for (final attempt in _missed)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _MissedTile(
                              question: attempt.question.text(languageCode),
                              yourAnswer: attempt.question.options(
                                languageCode,
                              )[attempt.selectedIndex],
                              correctAnswer: attempt.question.options(
                                languageCode,
                              )[attempt.question.correctIndex],
                              explanation: attempt.question.explanation(
                                languageCode,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          if (isCelebration && effectiveAnimate)
            const Positioned.fill(
              child: MapleLeafRain(
                key: Key('practice_summary_leaf_rain'),
                animate: true,
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: ErableConstrained(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_missed.isNotEmpty) ...[
                  ChunkyEdge(
                    enabled: true,
                    child: FilledButton.icon(
                      key: const Key('practice_retry_missed_button'),
                      onPressed: _onRetryMissed,
                      icon: const Icon(Icons.replay_rounded),
                      label: Text(
                        l10n.practiceRetryMissedButton(_missed.length),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    key: const Key('practice_back_button'),
                    onPressed: () => _onExit(context),
                    child: Text(l10n.commonBack),
                  ),
                ] else
                  ChunkyEdge(
                    enabled: true,
                    child: FilledButton(
                      key: const Key('practice_back_button'),
                      onPressed: () => _onExit(context),
                      child: Text(l10n.commonBack),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pastille de série (« ×3 », « ×4 »…) affichée à côté de la barre de
/// progression à partir de 3 bonnes réponses d'affilée.
class _StreakBadge extends StatelessWidget {
  const _StreakBadge({required this.streak, required this.animate});

  final int streak;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final palette = ErablePalette.of(context);
    final l10n = AppLocalizations.of(context)!;

    Widget pill = Semantics(
      label: l10n.practiceStreakSemantics(streak),
      child: Container(
        key: const Key('practice_streak_badge'),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: palette.red,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.local_fire_department_rounded,
              size: 14,
              color: Colors.white,
            ),
            const SizedBox(width: 2),
            Text(
              '×$streak',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );

    if (!animate) return pill;

    return pill
        .animate(key: ValueKey('streak_pop_$streak'))
        .scale(
          begin: const Offset(0.55, 0.55),
          end: const Offset(1.0, 1.0),
          duration: 260.ms,
          curve: Curves.easeOutBack,
        )
        .fadeIn(duration: 160.ms);
  }
}

/// A missed question in the end-of-series summary.
class _MissedTile extends StatelessWidget {
  const _MissedTile({
    required this.question,
    required this.yourAnswer,
    required this.correctAnswer,
    required this.explanation,
  });

  final String question;
  final String yourAnswer;
  final String correctAnswer;
  final String? explanation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);

    Widget answerLine(IconData icon, Color color, String text) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );

    return ErableTile(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            question,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 10),
          answerLine(
            Icons.close_rounded,
            palette.red,
            l10n.practiceSummaryYourAnswer(yourAnswer),
          ),
          const SizedBox(height: 6),
          answerLine(
            Icons.check_rounded,
            palette.success,
            l10n.practiceSummaryCorrectAnswer(correctAnswer),
          ),
          if (explanation != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: palette.blush,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                explanation!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: palette.ink.withValues(alpha: 0.85),
                  height: 1.4,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Bandeau de réponse façon Duolingo qui monte du bas après sélection.
///
/// Hauteur plafonnée à ~55 % de l'écran avec zone défilante pour les longues
/// explications, tout en gardant le titre et le bouton Continuer visibles.
class _AnswerBanner extends StatelessWidget {
  const _AnswerBanner({
    super.key,
    required this.isCorrect,
    required this.title,
    required this.correctAnswer,
    required this.explanation,
    required this.animate,
    required this.overskirt,
    required this.continueButton,
    this.trailingBuilder,
  });

  final bool isCorrect;
  final String title;
  final String correctAnswer;
  final String? explanation;

  /// Widget placed at the right of the title (the report flag), built with
  /// the banner accent color.
  final Widget Function(Color accent)? trailingBuilder;
  final bool animate;
  final double overskirt;
  final Widget continueButton;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final screenHeight = MediaQuery.sizeOf(context).height;

    final accent = isCorrect
        ? palette.success
        : (isDark ? palette.ink : palette.deepRed);
    final background = isCorrect ? palette.successSoft : palette.blush;

    final bodyText = isCorrect
        ? explanation
        : (explanation ?? l10n.practiceWrongNote);

    Widget panel = Container(
      key: const Key('practice_feedback_banner'),
      decoration: BoxDecoration(
        color: background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: palette.ink.withValues(alpha: 0.10),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 640,
              maxHeight: screenHeight * 0.55 + overskirt,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 18, 20, 16 + overskirt),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        isCorrect
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        color: accent,
                        size: 26,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: accent,
                          ),
                        ),
                      ),
                      if (trailingBuilder != null) ...[
                        const SizedBox(width: 8),
                        trailingBuilder!(accent),
                      ],
                    ],
                  ),
                  if (!isCorrect || bodyText != null) ...[
                    const SizedBox(height: 8),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!isCorrect) ...[
                              Text(
                                l10n.practiceBannerCorrectAnswer(correctAnswer),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: palette.ink,
                                ),
                              ),
                              if (bodyText != null) const SizedBox(height: 6),
                            ],
                            if (bodyText != null)
                              Text(
                                bodyText,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  height: 1.4,
                                  color: palette.ink.withValues(alpha: 0.9),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  continueButton,
                  const SizedBox(height: 4),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (!animate) return panel;

    return panel.animate().slideY(
      begin: 1.0,
      end: 0.0,
      duration: 300.ms,
      curve: Curves.easeOutBack,
    );
  }
}
