import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/question_repository.dart';
import '../../core/models/question.dart';
import '../../core/progress/progress_provider.dart';
import '../../core/settings/settings_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/erable_widgets.dart';
import '../../core/widgets/question_card.dart';
import '../../l10n/app_localizations.dart';
import 'stats_theme_helper.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  String? _selectedTheme;

  // Mini-quiz session state (non-null while practicing mistakes).
  List<PresentedQuestion>? _quizQuestions;
  int _quizIndex = 0;
  int? _selectedOption;
  int _quizCorrectCount = 0;

  void _startQuiz(List<Question> questions) {
    if (questions.isEmpty) return;
    ScaffoldMessenger.maybeOf(context)?.clearSnackBars();
    setState(() {
      _quizQuestions = [
        for (final q in questions) PresentedQuestion.shuffled(q),
      ];
      _quizIndex = 0;
      _selectedOption = null;
      _quizCorrectCount = 0;
    });
  }

  void _exitQuiz({bool showSummarySnack = false}) {
    final total = _quizQuestions?.length ?? 0;
    final correct = _quizCorrectCount;
    setState(() {
      _quizQuestions = null;
      _quizIndex = 0;
      _selectedOption = null;
      _quizCorrectCount = 0;
    });

    if (showSummarySnack && total > 0 && mounted) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.reviewQuizCompletedSnack(correct, total)),
          ),
        );
    }
  }

  Future<void> _handleSelectOption(int optionIndex) async {
    final quiz = _quizQuestions;
    if (quiz == null || _selectedOption != null) return;

    final current = quiz[_quizIndex];
    final isCorrect = optionIndex == current.correctIndex;

    setState(() {
      _selectedOption = optionIndex;
      if (isCorrect) {
        _quizCorrectCount++;
      }
    });

    await ref
        .read(progressProvider.notifier)
        .recordAnswer(current.id, isCorrect);
  }

  void _advanceQuiz() {
    final quiz = _quizQuestions;
    if (quiz == null) return;

    if (_quizIndex + 1 < quiz.length) {
      setState(() {
        _quizIndex++;
        _selectedOption = null;
      });
    } else {
      _exitQuiz(showSummarySnack: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final languageCode = settings.languageCode;

    final activeQuiz = _quizQuestions;
    if (activeQuiz != null && activeQuiz.isNotEmpty) {
      return _ReviewQuizScaffold(
        questions: activeQuiz,
        currentIndex: _quizIndex,
        selectedOption: _selectedOption,
        languageCode: languageCode,
        onSelectOption: _handleSelectOption,
        onAdvance: _advanceQuiz,
        onClose: () => _exitQuiz(),
      );
    }

    final repoAsync = ref.watch(questionRepositoryProvider);
    final wrongIds = ref.watch(
      progressProvider.select((p) => p.wrongQuestionIds),
    );

    return Scaffold(
      appBar: erableRedAppBar(context, title: Text(l10n.reviewTitle)),
      body: repoAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              l10n.commonError,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ),
        data: (repo) {
          final wrongQuestions = repo.byIds(wrongIds);
          if (wrongQuestions.isEmpty) {
            return _EmptyReviewView(
              title: l10n.reviewEmptyTitle,
              subtitle: l10n.reviewEmptySubtitle,
            );
          }

          final themeCounts = <String, int>{};
          for (final q in wrongQuestions) {
            themeCounts[q.theme] = (themeCounts[q.theme] ?? 0) + 1;
          }

          final availableThemes = <String>[
            for (final t in kQuestionThemes)
              if (themeCounts.containsKey(t)) t,
            for (final t in themeCounts.keys)
              if (!kQuestionThemes.contains(t)) t,
          ];

          final effectiveTheme =
              (_selectedTheme != null &&
                  themeCounts.containsKey(_selectedTheme))
              ? _selectedTheme
              : null;

          final filteredQuestions = effectiveTheme == null
              ? wrongQuestions
              : [
                  for (final q in wrongQuestions)
                    if (q.theme == effectiveTheme) q,
                ];

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              ErableHeroPanel(
                padding: const EdgeInsets.fromLTRB(0, 4, 0, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        l10n.reviewHeaderCount(wrongQuestions.length),
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          _FilterPill(
                            label: l10n.reviewFilterAll(wrongQuestions.length),
                            selected: effectiveTheme == null,
                            onTap: () {
                              setState(() => _selectedTheme = null);
                            },
                          ),
                          for (final theme in availableThemes) ...[
                            const SizedBox(width: 8),
                            _FilterPill(
                              label: l10n.reviewFilterTheme(
                                localizedThemeLabel(l10n, theme),
                                themeCounts[theme]!,
                              ),
                              selected: effectiveTheme == theme,
                              onTap: () {
                                setState(() {
                                  _selectedTheme = effectiveTheme == theme
                                      ? null
                                      : theme;
                                });
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: ChunkyPressable(
                        color: Colors.white,
                        edgeColor: ErablePalette.of(context).deepRed,
                        depth: 5,
                        borderRadius: 18,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 15,
                        ),
                        onTap: filteredQuestions.isEmpty
                            ? null
                            : () => _startQuiz(filteredQuestions),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.play_arrow_rounded,
                              color: ErablePalette.light.red,
                              size: 26,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                l10n.reviewPracticeButton,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      color: ErablePalette.light.red,
                                      fontSize: 18,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ErableConstrained(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final question in filteredQuestions)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _WrongQuestionTile(
                            question: question,
                            languageCode: languageCode,
                            onTap: () => _showQuestionDetailModal(
                              context,
                              question: question,
                              languageCode: languageCode,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showQuestionDetailModal(
    BuildContext context, {
    required Question question,
    required String languageCode,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final presented = PresentedQuestion.unshuffled(question);
    final hasExplanation = question.explanation(languageCode) != null;

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final palette = ErablePalette.of(sheetContext);
        final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.85;

        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: palette.blush,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        themeIcon(question.theme),
                        size: 20,
                        color: palette.red,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.reviewDetailTitle,
                            style: theme.textTheme.titleLarge,
                          ),
                          Text(
                            localizedThemeLabel(l10n, question.theme),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: palette.ink.withValues(alpha: 0.65),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.reviewClose,
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(sheetContext).pop(),
                    ),
                  ],
                ),
              ),
              Divider(height: 2, thickness: 2, color: palette.tileBorder),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      QuestionCard(
                        question: presented,
                        languageCode: languageCode,
                        showResult: true,
                        showExplanation: true,
                      ),
                      if (!hasExplanation) ...[
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            l10n.reviewNoExplanation,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: palette.ink.withValues(alpha: 0.65),
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EmptyReviewView extends StatelessWidget {
  const _EmptyReviewView({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: palette.successSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 46,
                  color: palette.success,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: palette.ink.withValues(alpha: 0.7),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Theme filter on the red header.
class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = ErablePalette.of(context);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected
            ? Colors.white
            : palette.deepRed.withValues(alpha: 0.55),
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: selected ? ErablePalette.light.red : Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WrongQuestionTile extends StatelessWidget {
  const _WrongQuestionTile({
    required this.question,
    required this.languageCode,
    required this.onTap,
  });

  final Question question;
  final String languageCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);

    return ChunkyPressable(
      color: theme.colorScheme.surface,
      edgeColor: palette.tileBorder,
      borderColor: palette.tileBorder,
      depth: 3,
      borderRadius: 18,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(8, 4, 10, 4),
                  decoration: BoxDecoration(
                    color: palette.blush,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        themeIcon(question.theme),
                        size: 15,
                        color: palette.red,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          localizedThemeLabel(l10n, question.theme),
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.brightness == Brightness.dark
                                ? palette.ink
                                : palette.deepRed,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              if (question.timeSensitive)
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Icon(
                    Icons.schedule,
                    size: 16,
                    color: palette.ink.withValues(alpha: 0.55),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            question.text(languageCode),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.reviewTapToInspect,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: palette.ink.withValues(alpha: 0.6),
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: palette.red),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReviewQuizScaffold extends StatelessWidget {
  const _ReviewQuizScaffold({
    required this.questions,
    required this.currentIndex,
    required this.selectedOption,
    required this.languageCode,
    required this.onSelectOption,
    required this.onAdvance,
    required this.onClose,
  });

  final List<PresentedQuestion> questions;
  final int currentIndex;
  final int? selectedOption;
  final String languageCode;
  final ValueChanged<int> onSelectOption;
  final VoidCallback onAdvance;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);

    final current = questions[currentIndex];
    final hasAnswered = selectedOption != null;
    final isCorrect = hasAnswered && selectedOption == current.correctIndex;
    final isLast = currentIndex + 1 >= questions.length;
    final progressValue =
        (currentIndex + (hasAnswered ? 1 : 0)) / questions.length;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        leading: IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.close),
          onPressed: onClose,
        ),
        title: TweenAnimationBuilder<double>(
          tween: Tween(end: progressValue),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          builder: (context, v, _) => ChunkyProgressBar(
            value: v,
            height: 14,
            color: palette.red,
            trackColor: palette.track,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 12, end: 16),
            child: Center(
              child: Text(
                l10n.reviewQuizProgress(currentIndex + 1, questions.length),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: palette.red,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: ErableConstrained(
          maxWidth: 640,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  ErableStatusPill(
                    label: l10n.reviewQuizTitle,
                    background: palette.blush,
                    foreground: theme.brightness == Brightness.dark
                        ? palette.ink
                        : palette.deepRed,
                  ),
                  ErableStatusPill(
                    icon: themeIcon(current.question.theme),
                    label: localizedThemeLabel(l10n, current.question.theme),
                    background: palette.track,
                    foreground: palette.ink.withValues(alpha: 0.75),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              QuestionCard(
                question: current,
                languageCode: languageCode,
                selectedIndex: selectedOption,
                showResult: hasAnswered,
                showExplanation: true,
                onSelectOption: hasAnswered ? null : onSelectOption,
              ),
              if (hasAnswered) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isCorrect ? palette.successSoft : palette.blush,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isCorrect
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        color: isCorrect ? palette.success : palette.red,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          isCorrect
                              ? l10n.reviewQuizCorrectFeedback
                              : l10n.reviewQuizWrongFeedback,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: palette.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                ChunkyEdge(
                  enabled: true,
                  child: FilledButton.icon(
                    onPressed: onAdvance,
                    icon: Icon(
                      isLast
                          ? Icons.check_rounded
                          : Icons.arrow_forward_rounded,
                    ),
                    label: Text(
                      isLast ? l10n.reviewQuizFinish : l10n.reviewQuizNext,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
