import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/feedback/feedback_service.dart';
import '../../core/progress/progress_models.dart';
import '../../core/reports/report_sheet.dart';
import '../../core/settings/settings_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/erable_widgets.dart';
import '../../core/widgets/maple_leaf_particles.dart';
import '../../core/widgets/question_card.dart';
import '../../core/widgets/result_beaver_mascot.dart';
import '../../l10n/app_localizations.dart';
import 'exam_controller.dart';

class ExamResultScreen extends ConsumerStatefulWidget {
  const ExamResultScreen({super.key});

  @override
  ConsumerState<ExamResultScreen> createState() => _ExamResultScreenState();
}

class _ExamResultScreenState extends ConsumerState<ExamResultScreen> {
  ExamResult? _announcedResult;

  @override
  void initState() {
    super.initState();
    _announceIfNeeded(ref.read(examControllerProvider).result);
  }

  void _announceIfNeeded(ExamResult? result) {
    if (result == null || identical(result, _announcedResult)) return;
    _announcedResult = result;
    if (result.passed) {
      unawaited(ref.read(feedbackServiceProvider).success());
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ExamResult?>(
      examControllerProvider.select((s) => s.result),
      (previous, next) => _announceIfNeeded(next),
    );

    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final examState = ref.watch(examControllerProvider);
    final settings = ref.watch(settingsProvider);
    final effectiveAnimate = animationsActive(
      context,
      settingEnabled: settings.animationsEnabled,
    );
    final result = examState.result;

    if (result == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.examResultTitle)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.examResultEmpty,
                  style: theme.textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    ref.read(examControllerProvider.notifier).reset();
                    context.go('/exam');
                  },
                  child: Text(l10n.examResultNewExamButton),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () {
                    ref.read(examControllerProvider.notifier).reset();
                    context.go('/');
                  },
                  child: Text(l10n.examResultHomeButton),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final passed = result.passed;
    final ratio = result.total == 0 ? 0.0 : result.score / result.total;
    final passScore = result.total == kExamQuestionCount
        ? kExamPassScore
        : (result.total * 0.75).ceil();
    final (bubbleTitle, bubbleMessage) = _bubbleText(
      l10n,
      score: result.score,
      total: result.total,
      passScore: passScore,
    );
    final palette = ErablePalette.of(context);
    const onRed = Colors.white;

    return Scaffold(
      appBar: erableRedAppBar(
        context,
        automaticallyImplyLeading: false,
        title: Text(l10n.examResultTitle),
      ),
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
                      key: const Key('exam_result_beaver'),
                      bubbleKey: const Key('exam_result_bubble'),
                      isVictory: passed,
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
                          size: 112,
                          animate: effectiveAnimate,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.examResultScoreLabel,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: onRed.withValues(alpha: 0.85),
                                ),
                              ),
                              TweenAnimationBuilder<double>(
                                tween: Tween<double>(
                                  begin: effectiveAnimate ? 0 : 1,
                                  end: 1,
                                ),
                                duration: effectiveAnimate
                                    ? const Duration(milliseconds: 900)
                                    : Duration.zero,
                                curve: Curves.easeOutCubic,
                                builder: (context, t, _) {
                                  final shownScore = (result.score * t).round();
                                  return FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: AlignmentDirectional.centerStart,
                                    child: Text(
                                      '$shownScore / ${result.total}',
                                      key: const Key('exam_result_score_text'),
                                      style: theme.textTheme.headlineLarge
                                          ?.copyWith(
                                            color: onRed,
                                            fontSize: 42,
                                            height: 1.05,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 8),
                              ErableStatusPill(
                                icon: passed
                                    ? Icons.check_circle_rounded
                                    : Icons.cancel_rounded,
                                label: passed
                                    ? l10n.examResultPassed
                                    : l10n.examResultFailed,
                                background: Colors.white,
                                foreground: passed
                                    ? ErablePalette.light.success
                                    : ErablePalette.light.red,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _ExamPassThresholdGauge(
                      score: result.score,
                      total: result.total,
                      passScore: passScore,
                      animate: effectiveAnimate,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        ErableHeroChip(
                          icon: Icons.timer_outlined,
                          label: l10n.examResultTimeUsedLabel,
                          value: formatExamDuration(result.duration),
                        ),
                        if (examState.timedOut)
                          ErableHeroChip(
                            icon: Icons.timer_off_outlined,
                            label: l10n.examResultTimedOut,
                          ),
                        ErableHeroChip(
                          icon: Icons.flag_outlined,
                          label: l10n.examResultPassThreshold,
                        ),
                      ],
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
                      ChunkyEdge(
                        enabled: true,
                        child: FilledButton.icon(
                          onPressed: () {
                            ref.read(examControllerProvider.notifier).reset();
                            context.go('/exam');
                          },
                          icon: const Icon(Icons.refresh_rounded),
                          label: Text(l10n.examResultNewExamButton),
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          ref.read(examControllerProvider.notifier).reset();
                          context.go('/');
                        },
                        icon: const Icon(Icons.home_outlined),
                        label: Text(l10n.examResultHomeButton),
                      ),
                      const SizedBox(height: 28),
                      ErableSectionTitle(l10n.examResultReviewTitle),
                      const SizedBox(height: 12),
                      for (var i = 0; i < examState.questions.length; i++) ...[
                        _ReviewQuestionItem(
                          index: i,
                          total: examState.questions.length,
                          examState: examState,
                          languageCode: settings.languageCode,
                        ),
                        if (i + 1 < examState.questions.length)
                          Divider(
                            height: 40,
                            thickness: 2,
                            color: palette.tileBorder,
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (passed && effectiveAnimate)
            const Positioned.fill(
              child: MapleLeafRain(
                key: Key('exam_result_leaf_rain'),
                animate: true,
              ),
            ),
        ],
      ),
    );
  }
}

/// Jauge horizontale animée mettant en évidence le seuil de réussite (15/20).
/// Texte de la grande bulle du castor selon l'écart au seuil de réussite.
(String, String) _bubbleText(
  AppLocalizations l10n, {
  required int score,
  required int total,
  required int passScore,
}) {
  if (total > 0 && score >= total) {
    return (
      l10n.resultBeaverPerfectTitle,
      l10n.examResultBeaverPerfectBody(total),
    );
  }
  if (score == passScore) {
    return (l10n.examResultBeaverJustTitle, l10n.examResultBeaverJustBody);
  }
  if (score > passScore) {
    return (
      l10n.examResultBeaverPassedTitle,
      l10n.examResultBeaverPassedBody(score, total, passScore),
    );
  }
  final gap = passScore - score;
  if (gap <= 2) {
    return (
      l10n.examResultBeaverCloseTitle,
      l10n.examResultBeaverCloseBody(gap),
    );
  }
  return (l10n.examResultBeaverFailedTitle, l10n.examResultEncouragement);
}

class _ExamPassThresholdGauge extends StatelessWidget {
  const _ExamPassThresholdGauge({
    required this.score,
    required this.total,
    required this.passScore,
    required this.animate,
  });

  final int score;
  final int total;
  final int passScore;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);
    const onRed = Colors.white;

    final targetRatio = total <= 0 ? 0.0 : (score / total).clamp(0.0, 1.0);
    final passRatio = total <= 0 ? 0.75 : (passScore / total).clamp(0.0, 1.0);
    final reduceMotion =
        !animate || (MediaQuery.maybeDisableAnimationsOf(context) ?? false);

    return TweenAnimationBuilder<double>(
      key: const Key('exam_result_threshold_gauge'),
      tween: Tween<double>(
        begin: reduceMotion ? targetRatio : 0.0,
        end: targetRatio,
      ),
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        final shownPercent = (value * 100).round();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.examResultThresholdGaugeLabel(passScore, total),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: onRed.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$shownPercent %',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: onRed,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 22,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final markerLeft = (width * passRatio - 2).clamp(
                    0.0,
                    width > 4 ? width - 4 : 0.0,
                  );
                  return Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          height: 12,
                          width: width,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              ColoredBox(
                                color: palette.deepRed.withValues(alpha: 0.55),
                              ),
                              FractionallySizedBox(
                                alignment: AlignmentDirectional.centerStart,
                                widthFactor: value.clamp(0.0, 1.0),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: onRed,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: markerLeft,
                        top: 0,
                        bottom: 0,
                        child: Container(
                          key: const Key('exam_result_threshold_marker'),
                          width: 4,
                          decoration: BoxDecoration(
                            color: onRed,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: palette.deepRed,
                              width: 1,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 2),
            SizedBox(
              height: 18,
              child: Stack(
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      '0',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: onRed.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment(passRatio * 2 - 1, 0),
                    child: Text(
                      '$passScore/$total',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: onRed,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      '$total',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: onRed.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ReviewQuestionItem extends StatelessWidget {
  const _ReviewQuestionItem({
    required this.index,
    required this.total,
    required this.examState,
    required this.languageCode,
  });

  final int index;
  final int total;
  final ExamState examState;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);
    final question = examState.questions[index];
    final selected = examState.answers[index];

    final isUnanswered = selected == null;
    final isCorrect = !isUnanswered && selected == question.correctIndex;

    final ErableStatusPill status;
    if (isUnanswered) {
      status = ErableStatusPill(
        icon: Icons.help_outline_rounded,
        label: l10n.examResultStatusUnanswered,
        background: palette.track,
        foreground: palette.ink.withValues(alpha: 0.75),
      );
    } else if (isCorrect) {
      status = ErableStatusPill(
        icon: Icons.check_rounded,
        label: l10n.examResultStatusCorrect,
        background: palette.successSoft,
        foreground: palette.success,
      );
    } else {
      status = ErableStatusPill(
        icon: Icons.close_rounded,
        label: l10n.examResultStatusIncorrect,
        background: palette.blush,
        foreground: palette.red,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.examQuestionProgress(index + 1, total),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: palette.red,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            status,
            const SizedBox(width: 4),
            QuestionReportButton(
              question: question,
              languageCode: languageCode,
              selectedIndex: selected,
            ),
          ],
        ),
        const SizedBox(height: 10),
        QuestionCard(
          question: question,
          languageCode: languageCode,
          selectedIndex: selected,
          showResult: true,
          showExplanation: true,
        ),
      ],
    );
  }
}
