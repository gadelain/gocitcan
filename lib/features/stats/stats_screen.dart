import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/question_repository.dart';
import '../../core/models/question.dart';
import '../../core/progress/progress_models.dart';
import '../../core/progress/progress_provider.dart';
import '../../core/settings/settings_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/erable_widgets.dart';
import '../../l10n/app_localizations.dart';
import 'stats_theme_helper.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final progress = ref.watch(progressProvider);
    final poolAsync = ref.watch(questionPoolProvider);

    final hasNoActivity =
        progress.stats.isEmpty && progress.examHistory.isEmpty;

    return Scaffold(
      appBar: erableRedAppBar(context, title: Text(l10n.statsTitle)),
      body: poolAsync.when(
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
        data: (pool) {
          if (hasNoActivity) {
            return _EmptyStatsView(
              title: l10n.statsEmptyTitle,
              subtitle: l10n.statsEmptySubtitle,
            );
          }

          return _PopulatedStatsView(
            pool: pool,
            progress: progress,
            languageCode: settings.languageCode,
          );
        },
      ),
    );
  }
}

class _EmptyStatsView extends StatelessWidget {
  const _EmptyStatsView({required this.title, required this.subtitle});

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
              ExcludeSemantics(
                child: MapleLeafGauge(value: 0, size: 96, color: palette.red),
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

class _PopulatedStatsView extends StatelessWidget {
  const _PopulatedStatsView({
    required this.pool,
    required this.progress,
    required this.languageCode,
  });

  final List<Question> pool;
  final ProgressState progress;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);

    final seenInPool = pool
        .where((q) => (progress.stats[q.id]?.seenCount ?? 0) > 0)
        .length;
    final totalPool = pool.length;
    final seenRatio = totalPool > 0 ? (seenInPool / totalPool) : 0.0;
    final accuracyPercent = (progress.accuracy * 100).round();

    final themeRows = _computeThemeStats(pool, progress.stats);

    // Not lazy: the page is short and keeps the overview mounted.
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ErableHeroPanel(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.statsOverviewSection,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 12),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _HeroMetric(
                          label: l10n.statsQuestionsSeenLabel,
                          value: l10n.statsQuestionsSeenValue(
                            seenInPool,
                            totalPool,
                          ),
                          detail: '${(seenRatio * 100).round()} %',
                          progressValue: seenRatio,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: VerticalDivider(
                          width: 2,
                          thickness: 2,
                          color: palette.deepRed,
                        ),
                      ),
                      Expanded(
                        child: _HeroMetric(
                          label: l10n.statsGlobalAccuracyLabel,
                          value: progress.totalAnswered == 0
                              ? '—'
                              : '$accuracyPercent %',
                          detail: l10n.statsGlobalAccuracyDetail(
                            progress.totalCorrect,
                            progress.totalAnswered,
                          ),
                          progressValue: progress.accuracy,
                        ),
                      ),
                    ],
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
                  if (themeRows.isNotEmpty) ...[
                    ErableSectionTitle(l10n.statsThemeMasterySection),
                    const SizedBox(height: 6),
                    for (final row in themeRows) _ThemeMasteryBar(stat: row),
                    const SizedBox(height: 22),
                  ],
                  ErableSectionTitle(l10n.statsExamHistorySection),
                  const SizedBox(height: 10),
                  if (progress.examHistory.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: palette.blush,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.assignment_outlined, color: palette.red),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.statsExamEmpty,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    _ExamTrendCard(exams: progress.examHistory),
                    const SizedBox(height: 12),
                    for (var i = 0; i < progress.examHistory.length; i++) ...[
                      if (i > 0) const SizedBox(height: 8),
                      _ExamHistoryTile(
                        exam: progress.examHistory[i],
                        languageCode: languageCode,
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<_ThemeStatData> _computeThemeStats(
    List<Question> pool,
    Map<int, QuestionStat> stats,
  ) {
    final grouped = <String, List<Question>>{};
    for (final q in pool) {
      grouped.putIfAbsent(q.theme, () => <Question>[]).add(q);
    }

    final orderedThemes = <String>[
      for (final t in kQuestionThemes)
        if (grouped.containsKey(t)) t,
      for (final t in grouped.keys)
        if (!kQuestionThemes.contains(t)) t,
    ];

    return [
      for (final theme in orderedThemes)
        _buildSingleThemeStat(theme, grouped[theme]!, stats),
    ];
  }

  _ThemeStatData _buildSingleThemeStat(
    String theme,
    List<Question> questions,
    Map<int, QuestionStat> stats,
  ) {
    var seen = 0;
    var answered = 0;
    var correct = 0;

    for (final q in questions) {
      final stat = stats[q.id];
      if (stat != null && stat.seenCount > 0) {
        seen++;
        answered += stat.seenCount;
        correct += stat.correctCount;
      }
    }

    return _ThemeStatData(
      theme: theme,
      totalQuestions: questions.length,
      seenQuestions: seen,
      totalAnswered: answered,
      totalCorrect: correct,
    );
  }
}

class _ThemeStatData {
  const _ThemeStatData({
    required this.theme,
    required this.totalQuestions,
    required this.seenQuestions,
    required this.totalAnswered,
    required this.totalCorrect,
  });

  final String theme;
  final int totalQuestions;
  final int seenQuestions;
  final int totalAnswered;
  final int totalCorrect;

  double get accuracy =>
      totalAnswered == 0 ? 0.0 : totalCorrect / totalAnswered;
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({
    required this.label,
    required this.value,
    required this.detail,
    required this.progressValue,
  });

  final String label;
  final String value;
  final String detail;
  final double progressValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);
    const onRed = Colors.white;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelLarge?.copyWith(
            color: onRed.withValues(alpha: 0.85),
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            value,
            style: theme.textTheme.headlineLarge?.copyWith(
              color: onRed,
              fontSize: 34,
              height: 1.1,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          detail,
          style: theme.textTheme.bodySmall?.copyWith(
            color: onRed.withValues(alpha: 0.85),
          ),
        ),
        const Spacer(),
        const SizedBox(height: 10),
        ChunkyProgressBar(
          value: progressValue,
          color: onRed,
          trackColor: palette.deepRed,
        ),
      ],
    );
  }
}

class _ThemeMasteryBar extends StatelessWidget {
  const _ThemeMasteryBar({required this.stat});

  final _ThemeStatData stat;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);

    final hasAnswers = stat.totalAnswered > 0;
    final accuracyPercent = (stat.accuracy * 100).round();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: palette.blush,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(themeIcon(stat.theme), size: 21, color: palette.red),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  localizedThemeLabel(l10n, stat.theme),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                ChunkyProgressBar(
                  value: stat.accuracy,
                  color: hasAnswers && accuracyPercent >= 100
                      ? kStreakGold
                      : palette.red,
                  trackColor: palette.track,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.statsThemeSeenDetail(
                    stat.seenQuestions,
                    stat.totalQuestions,
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: palette.ink.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 64,
            child: Text(
              hasAnswers ? '$accuracyPercent %' : l10n.statsNoAnswerYet,
              textAlign: TextAlign.end,
              style: hasAnswers
                  ? theme.textTheme.titleSmall?.copyWith(
                      color: palette.red,
                      fontWeight: FontWeight.w800,
                    )
                  : theme.textTheme.labelSmall?.copyWith(
                      color: palette.ink.withValues(alpha: 0.55),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExamTrendCard extends StatelessWidget {
  const _ExamTrendCard({required this.exams});

  final List<ExamResult> exams;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);

    // Display up to the 10 most recent exams in chronological order (left -> right).
    final chronological = exams.take(10).toList().reversed.toList();

    return ErableTile(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.statsExamChartTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.statsExamPassThreshold,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: palette.ink.withValues(alpha: 0.65),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: CustomPaint(
              painter: _ExamScoresChartPainter(
                exams: chronological,
                lineColor: palette.red,
                passColor: palette.success,
                failColor: palette.red,
                gridColor: palette.tileBorder,
                thresholdColor: palette.ink,
                dotCenterColor: theme.colorScheme.surface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExamScoresChartPainter extends CustomPainter {
  _ExamScoresChartPainter({
    required this.exams,
    required this.lineColor,
    required this.passColor,
    required this.failColor,
    required this.gridColor,
    required this.thresholdColor,
    required this.dotCenterColor,
  });

  final List<ExamResult> exams;
  final Color lineColor;
  final Color passColor;
  final Color failColor;
  final Color gridColor;
  final Color thresholdColor;
  final Color dotCenterColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (exams.isEmpty || size.width <= 0 || size.height <= 0) return;

    const padX = 12.0;
    const padY = 10.0;
    final chartWidth = (size.width - padX * 2).clamp(1.0, double.infinity);
    final chartHeight = (size.height - padY * 2).clamp(1.0, double.infinity);

    double yForRatio(double ratio) {
      return padY + chartHeight * (1.0 - ratio.clamp(0.0, 1.0));
    }

    // Subtle horizontal grid lines at 0%, 50%, 100%.
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (final level in const [0.0, 0.5, 1.0]) {
      final y = yForRatio(level);
      canvas.drawLine(Offset(padX, y), Offset(size.width - padX, y), gridPaint);
    }

    // Dashed 75% pass threshold line.
    final passY = yForRatio(0.75);
    final thresholdPaint = Paint()
      ..color = thresholdColor.withValues(alpha: 0.5)
      ..strokeWidth = 1.5;
    const dashWidth = 6.0;
    const dashSpace = 4.0;
    var startX = padX;
    final endX = size.width - padX;
    while (startX < endX) {
      final nextX = (startX + dashWidth).clamp(padX, endX);
      canvas.drawLine(
        Offset(startX, passY),
        Offset(nextX, passY),
        thresholdPaint,
      );
      startX += dashWidth + dashSpace;
    }

    // Compute data point coordinates.
    final points = <Offset>[];
    for (var i = 0; i < exams.length; i++) {
      final exam = exams[i];
      final ratio = exam.total > 0 ? (exam.score / exam.total) : 0.0;
      final x = exams.length == 1
          ? size.width / 2
          : padX + (chartWidth * i / (exams.length - 1));
      final y = yForRatio(ratio);
      points.add(Offset(x, y));
    }

    // Draw area + connecting polyline if >= 2 points.
    if (points.length >= 2) {
      final areaPath = Path()..moveTo(points.first.dx, yForRatio(0.0));
      for (final p in points) {
        areaPath.lineTo(p.dx, p.dy);
      }
      areaPath
        ..lineTo(points.last.dx, yForRatio(0.0))
        ..close();

      final areaPaint = Paint()
        ..color = lineColor.withValues(alpha: 0.12)
        ..style = PaintingStyle.fill;
      canvas.drawPath(areaPath, areaPaint);

      final linePath = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 1; i < points.length; i++) {
        linePath.lineTo(points[i].dx, points[i].dy);
      }

      final linePaint = Paint()
        ..color = lineColor
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(linePath, linePaint);
    }

    // Draw individual point markers colored by pass/fail.
    for (var i = 0; i < points.length; i++) {
      final point = points[i];
      final passed = exams[i].passed;
      final dotColor = passed ? passColor : failColor;

      canvas.drawCircle(point, 6, Paint()..color = dotColor);
      canvas.drawCircle(point, 2.6, Paint()..color = dotCenterColor);
    }
  }

  @override
  bool shouldRepaint(covariant _ExamScoresChartPainter oldDelegate) {
    return oldDelegate.exams != exams ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.passColor != passColor ||
        oldDelegate.failColor != failColor ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.thresholdColor != thresholdColor ||
        oldDelegate.dotCenterColor != dotCenterColor;
  }
}

class _ExamHistoryTile extends StatelessWidget {
  const _ExamHistoryTile({required this.exam, required this.languageCode});

  final ExamResult exam;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);

    final passed = exam.passed;
    final percent = exam.total > 0
        ? ((exam.score / exam.total) * 100).round()
        : 0;
    final minutes = (exam.duration.inSeconds / 60).round();
    final formattedDate = DateFormat.yMMMd(languageCode)
        .add_Hm()
        .format(exam.date.toLocal());

    return ErableTile(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: passed ? palette.successSoft : palette.blush,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              passed ? Icons.verified_outlined : Icons.cancel_outlined,
              color: passed ? palette.success : palette.red,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.statsExamScoreValue(exam.score, exam.total, percent),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$formattedDate · ${l10n.statsExamDurationMinutes(minutes)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: palette.ink.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ErableStatusPill(
            label: passed ? l10n.statsExamPassed : l10n.statsExamFailed,
            background: passed ? palette.successSoft : palette.blush,
            foreground: passed ? palette.success : palette.red,
          ),
        ],
      ),
    );
  }
}
