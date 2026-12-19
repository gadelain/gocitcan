import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/question_repository.dart';
import '../../core/feedback/feedback_service.dart';
import '../../core/settings/settings_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/erable_widgets.dart';
import '../../core/widgets/question_card.dart';
import '../../l10n/app_localizations.dart';
import 'exam_controller.dart';

class ExamScreen extends ConsumerStatefulWidget {
  const ExamScreen({super.key});

  @override
  ConsumerState<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends ConsumerState<ExamScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(examControllerProvider.notifier).syncClock();
    }
  }

  Future<void> _confirmExit(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.examExitConfirmTitle),
        content: Text(l10n.examExitConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.examExitConfirmAction),
          ),
        ],
      ),
    );
    if (shouldLeave == true && context.mounted) {
      ref.read(examControllerProvider.notifier).reset();
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/');
      }
    }
  }

  Future<void> _handleFinish(BuildContext context, ExamState examState) async {
    if (examState.unansweredCount > 0) {
      final l10n = AppLocalizations.of(context)!;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.examFinishConfirmTitle),
          content: Text(l10n.examFinishConfirmBody(examState.unansweredCount)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.examFinishConfirmAction),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    await ref.read(examControllerProvider.notifier).finishExam();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ExamState>(examControllerProvider, (previous, next) {
      if (previous?.phase == ExamPhase.inProgress &&
          next.phase == ExamPhase.finished &&
          mounted) {
        context.go('/exam/result');
      }
    });

    final examState = ref.watch(examControllerProvider);
    if (examState.phase != ExamPhase.inProgress) {
      return const _ExamIntroView();
    }

    return _ActiveExamView(
      examState: examState,
      onConfirmExit: () => _confirmExit(context),
      onFinish: () => _handleFinish(context, examState),
    );
  }
}

class _ExamIntroView extends ConsumerWidget {
  const _ExamIntroView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);
    final settings = ref.watch(settingsProvider);
    final poolAsync = ref.watch(questionPoolProvider);

    const onRed = Colors.white;

    return Scaffold(
      appBar: erableRedAppBar(context, title: Text(l10n.examTitle)),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          ErableHeroPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.examIntroTitle,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: onRed,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.examIntroSubtitle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: onRed.withValues(alpha: 0.9),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 18),
                poolAsync.when(
                  data: (pool) {
                    if (pool.isEmpty) {
                      return Text(
                        l10n.examNoQuestions,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: onRed,
                        ),
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: ErableHeroChip(
                            icon: Icons.quiz_outlined,
                            label: l10n.examPoolInfo(pool.length),
                          ),
                        ),
                        const SizedBox(height: 14),
                        ChunkyPressable(
                          key: const Key('exam_start_button'),
                          color: Colors.white,
                          edgeColor: palette.deepRed,
                          depth: 5,
                          borderRadius: 18,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 15,
                          ),
                          onTap: () => ref
                              .read(examControllerProvider.notifier)
                              .startExam(),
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
                                  l10n.examStartButton,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: ErablePalette.light.red,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                  loading: () => ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      minHeight: 8,
                      color: onRed,
                      backgroundColor: palette.deepRed,
                    ),
                  ),
                  error: (_, _) => Text(
                    l10n.commonError,
                    style: theme.textTheme.titleSmall?.copyWith(color: onRed),
                  ),
                ),
              ],
            ),
          ),
          ErableConstrained(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ErableSectionTitle(l10n.examRulesTitle),
                  const SizedBox(height: 8),
                  _RuleRow(
                    icon: Icons.quiz_outlined,
                    text: l10n.examRuleQuestions,
                  ),
                  _RuleRow(
                    icon: Icons.timer_outlined,
                    text: l10n.examRuleDuration,
                  ),
                  _RuleRow(
                    icon: Icons.verified_outlined,
                    text: l10n.examRulePass,
                  ),
                  _RuleRow(
                    icon: Icons.visibility_off_outlined,
                    text: l10n.examRuleNoFeedback,
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: palette.blush,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              color: palette.red,
                              size: 20,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                l10n.examProvinceLabel,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: palette.ink.withValues(alpha: 0.7),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          settings.province ?? l10n.commonProvinceUnspecified,
                          style: theme.textTheme.titleLarge,
                        ),
                        if (settings.province == null) ...[
                          const SizedBox(height: 6),
                          Text(
                            l10n.examProvinceUnspecifiedHint,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: palette.ink.withValues(alpha: 0.7),
                            ),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () => context.push('/settings'),
                            icon: const Icon(Icons.settings_outlined),
                            label: Text(l10n.examOpenSettings),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = ErablePalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: palette.blush,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 21, color: palette.red),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}

/// Amber used to flag questions to come back to (also the streak flame).
const Color _kFlagColor = Color(0xFFFFC24A);

class _ActiveExamView extends ConsumerWidget {
  const _ActiveExamView({
    required this.examState,
    required this.onConfirmExit,
    required this.onFinish,
  });

  final ExamState examState;
  final VoidCallback onConfirmExit;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(examControllerProvider.notifier);
    final question = examState.currentQuestion;

    if (question == null) {
      return const SizedBox.shrink();
    }

    final total = examState.totalQuestions;
    final hasNext = examState.currentIndex + 1 < total;
    final effectiveAnimate = animationsActive(
      context,
      settingEnabled: settings.animationsEnabled,
    );
    const compactButton = EdgeInsets.symmetric(horizontal: 8);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        onConfirmExit();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: l10n.commonBack,
            icon: const Icon(Icons.close_rounded),
            onPressed: onConfirmExit,
          ),
          titleSpacing: 0,
          title: Text(
            l10n.examQuestionProgress(examState.currentIndex + 1, total),
            style: theme.textTheme.titleMedium?.copyWith(
              color: palette.red,
              fontWeight: FontWeight.w800,
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: _TimerBadge(
                remaining: examState.remaining,
                isLowTime: examState.isLowTime,
                animate: effectiveAnimate,
              ),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
          children: [
            ErableConstrained(
              maxWidth: 640,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ChunkyProgressBar(
                    value: total == 0 ? 0 : examState.answeredCount / total,
                    color: palette.red,
                    trackColor: palette.track,
                    height: 12,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.examAnsweredProgress(
                            examState.answeredCount,
                            total,
                          ),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: palette.ink.withValues(alpha: 0.65),
                          ),
                        ),
                      ),
                      _FlagToggle(
                        flagged: examState.isCurrentFlagged,
                        onTap: notifier.toggleFlag,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  QuestionCard(
                    question: question,
                    languageCode: settings.languageCode,
                    selectedIndex: examState.selectedAnswerForCurrent,
                    showResult: false,
                    showExplanation: false,
                    animateSelection: true,
                    animationsEnabled: settings.animationsEnabled,
                    onOptionTapFeedback: () {
                      unawaited(ref.read(feedbackServiceProvider).tap());
                    },
                    onSelectOption: notifier.selectAnswer,
                  ),
                  const SizedBox(height: 20),
                  _QuestionPillGrid(
                    examState: examState,
                    onSelectQuestion: notifier.goToQuestion,
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: ErableConstrained(
            maxWidth: 640,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(padding: compactButton),
                      onPressed: examState.currentIndex > 0
                          ? notifier.previousQuestion
                          : null,
                      child: Text(
                        l10n.examPreviousButton,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        padding: compactButton,
                        backgroundColor: palette.blush,
                        // Red on the dark blush lacks contrast.
                        foregroundColor: theme.brightness == Brightness.dark
                            ? palette.ink
                            : palette.red,
                      ),
                      onPressed: onFinish,
                      child: Text(
                        l10n.examFinishButton,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChunkyEdge(
                      enabled: hasNext,
                      child: FilledButton(
                        style: FilledButton.styleFrom(padding: compactButton),
                        onPressed: hasNext ? notifier.nextQuestion : null,
                        child: Text(
                          l10n.examNextButton,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FlagToggle extends StatelessWidget {
  const _FlagToggle({required this.flagged, required this.onTap});

  final bool flagged;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = ErablePalette.of(context);
    final fg = flagged ? ErablePalette.light.ink : palette.ink;
    return Semantics(
      toggled: flagged,
      child: ChunkyPressable(
        color: flagged ? _kFlagColor : Theme.of(context).colorScheme.surface,
        edgeColor: flagged ? const Color(0xFFB7841F) : palette.tileBorder,
        borderColor: flagged ? const Color(0xFFB7841F) : palette.tileBorder,
        depth: 3,
        borderRadius: 99,
        padding: const EdgeInsets.fromLTRB(10, 5, 14, 5),
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              flagged ? Icons.flag_rounded : Icons.outlined_flag_rounded,
              size: 18,
              color: fg,
            ),
            const SizedBox(width: 4),
            Text(
              flagged ? l10n.examUnflagQuestion : l10n.examFlagQuestion,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: fg, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimerBadge extends StatefulWidget {
  const _TimerBadge({
    required this.remaining,
    required this.isLowTime,
    this.animate = true,
  });

  final Duration remaining;
  final bool isLowTime;
  final bool animate;

  @override
  State<_TimerBadge> createState() => _TimerBadgeState();
}

class _TimerBadgeState extends State<_TimerBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  bool _shouldPulse(BuildContext context) {
    if (!widget.isLowTime || !widget.animate) return false;
    return !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
  }

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant _TimerBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPulse();
  }

  void _syncPulse() {
    final shouldPulse = _shouldPulse(context);
    if (shouldPulse) {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else if (_pulseController.isAnimating || _pulseController.value != 0) {
      _pulseController.stop();
      _pulseController.value = 0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);
    final fg = widget.isLowTime ? Colors.white : theme.colorScheme.surface;
    final shouldPulse = _shouldPulse(context);

    Widget buildBadge({required Color bg, List<BoxShadow>? boxShadow}) {
      return Container(
        key: const Key('exam_timer_badge'),
        padding: const EdgeInsets.fromLTRB(9, 6, 12, 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(99),
          boxShadow: boxShadow,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              widget.isLowTime
                  ? Icons.warning_amber_rounded
                  : Icons.timer_outlined,
              size: 17,
              color: fg,
            ),
            const SizedBox(width: 5),
            Text(
              formatExamDuration(widget.remaining),
              style: theme.textTheme.labelLarge?.copyWith(
                color: fg,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      );
    }

    if (!shouldPulse) {
      return buildBadge(bg: widget.isLowTime ? palette.red : palette.ink);
    }

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_pulseController.value);
        final bg = Color.lerp(palette.red, palette.deepRed, t * 0.42)!;
        final scale = 1.0 + 0.045 * t;
        return Transform.scale(
          scale: scale,
          child: buildBadge(
            bg: bg,
            boxShadow: [
              BoxShadow(
                color: palette.red.withValues(alpha: 0.36 * t),
                blurRadius: 10 * t,
                spreadRadius: 1.5 * t,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _QuestionPillGrid extends StatelessWidget {
  const _QuestionPillGrid({
    required this.examState,
    required this.onSelectQuestion,
  });

  final ExamState examState;
  final ValueChanged<int> onSelectQuestion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = ErablePalette.of(context);

    return ErableTile(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < examState.totalQuestions; i++)
                _QuestionPill(
                  key: Key('exam_pill_$i'),
                  number: i + 1,
                  isCurrent: i == examState.currentIndex,
                  isAnswered: examState.answers.containsKey(i),
                  isFlagged: examState.flagged.contains(i),
                  onTap: () => onSelectQuestion(i),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _LegendItem(
                color: palette.red,
                borderColor: palette.red,
                label: l10n.examGridLegendAnswered,
              ),
              _LegendItem(
                color: Theme.of(context).colorScheme.surface,
                borderColor: palette.tileBorder,
                label: l10n.examGridLegendUnanswered,
              ),
              _LegendItem(
                color: _kFlagColor,
                borderColor: _kFlagColor,
                label: l10n.examGridLegendFlagged,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuestionPill extends StatelessWidget {
  const _QuestionPill({
    super.key,
    required this.number,
    required this.isCurrent,
    required this.isAnswered,
    required this.isFlagged,
    required this.onTap,
  });

  final int number;
  final bool isCurrent;
  final bool isAnswered;
  final bool isFlagged;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);

    final Color bg;
    final Color fg;
    var border = palette.tileBorder;
    if (isFlagged) {
      bg = _kFlagColor;
      fg = ErablePalette.light.ink;
      border = _kFlagColor;
    } else if (isAnswered) {
      bg = palette.red;
      fg = Colors.white;
      border = palette.red;
    } else {
      bg = theme.colorScheme.surface;
      fg = palette.ink;
    }
    if (isCurrent) border = palette.ink;

    final radius = BorderRadius.circular(12);
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: isCurrent
            ? [BoxShadow(color: palette.ink, offset: const Offset(0, 3))]
            : const [],
      ),
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: border, width: isCurrent ? 2.5 : 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Text(
              '$number',
              style: theme.textTheme.labelLarge?.copyWith(
                color: fg,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.borderColor,
    required this.label,
  });

  final Color color;
  final Color borderColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: borderColor, width: 2),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}
