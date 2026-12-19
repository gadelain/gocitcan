import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/question_repository.dart';
import '../../core/models/question.dart';
import '../../core/progress/progress_models.dart';
import '../../core/progress/progress_provider.dart';
import '../../core/settings/settings_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/beaver_mascot.dart';
import '../../core/widgets/beaver_porthole.dart';
import '../../core/widgets/erable_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../practice/practice_count_selector.dart';
import '../practice/practice_models.dart';
import 'theme_launch_sheet.dart';

/// Mastery summary of one theme within the active question pool.
class _ThemeMastery {
  const _ThemeMastery(this.theme, this.count, this.percent);

  final String theme;
  final int count;
  final int percent;
}

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String? _draftLanguage;
  String? _draftProvince;
  bool _draftProvinceInitialized = false;
  late final BeaverController _beaverController;

  @override
  void initState() {
    super.initState();
    final progress = ref.read(progressProvider);
    final now = ref.read(progressClockProvider)();
    final initialStreak = progress.currentStreak(now);
    _beaverController = BeaverController(initialStreak: initialStreak);
    if (initialStreak > 0) {
      _beaverController.jump();
    }
  }

  @override
  void dispose() {
    _beaverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final poolAsync = ref.watch(questionPoolProvider);
    final progress = ref.watch(progressProvider);
    final now = ref.watch(progressClockProvider)();
    final palette = ErablePalette.of(context);
    final streak = progress.currentStreak(now);

    ref.listen<ProgressState>(progressProvider, (previous, next) {
      final today = ref.read(progressClockProvider)();
      _beaverController.setStreak(next.currentStreak(today));
    });

    if (!_draftProvinceInitialized) {
      _draftLanguage = settings.languageCode;
      _draftProvince = settings.province;
      _draftProvinceInitialized = true;
    }

    final pool = poolAsync.asData?.value ?? const <Question>[];
    final themes = _themeMasteries(pool, progress);
    final masteredCount = pool
        .where((q) => progress.stats[q.id]?.lastCorrect == true)
        .length;
    final wrongCount = progress.wrongQuestionIds.length;

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _Hero(
            pool: pool,
            poolAsync: poolAsync,
            masteredCount: masteredCount,
            streak: streak,
            beaverController: _beaverController,
            province: settings.province,
            nextTheme: settings.onboardingCompleted ? _weakest(themes) : null,
            questionCount: ref.watch(practiceQuestionCountProvider),
            hasProgress: progress.stats.isNotEmpty,
            showCta: settings.onboardingCompleted,
          ),
          ErableConstrained(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!settings.onboardingCompleted) ...[
                    _OnboardingCard(
                      selectedLanguage: _draftLanguage ?? settings.languageCode,
                      selectedProvince: _draftProvince,
                      onLanguageChanged: (lang) {
                        setState(() => _draftLanguage = lang);
                        ref.read(settingsProvider.notifier).setLanguage(lang);
                      },
                      onProvinceChanged: (province) {
                        setState(() => _draftProvince = province);
                      },
                      onContinue: () {
                        ref
                            .read(settingsProvider.notifier)
                            .completeOnboarding(
                              languageCode:
                                  _draftLanguage ?? settings.languageCode,
                              province: _draftProvince,
                            );
                      },
                    ),
                    const SizedBox(height: 18),
                  ],
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _PillButton(
                          title: l10n.homeExamTitle,
                          subtitle: l10n.homeExamPill,
                          onTap: () => context.push('/exam'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _PillButton(
                          key: const Key('home_review_card'),
                          title: l10n.homeReviewPillTitle,
                          subtitle: wrongCount > 0
                              ? l10n.homeReviewSubtitle(wrongCount)
                              : l10n.homeReviewEmptySubtitle,
                          onTap: wrongCount > 0
                              ? () => context.push('/review')
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  _SectionLink(
                    title: l10n.homePracticeTitle,
                    subtitle: l10n.homeThemesHint,
                    onTap: () => context.push('/practice'),
                  ),
                  const SizedBox(height: 6),
                  for (final (i, t) in themes.indexed)
                    _ThemeRow(
                      index: i,
                      animate:
                          settings.animationsEnabled &&
                          !(MediaQuery.maybeDisableAnimationsOf(context) ??
                              false),
                      label: _themeLabel(l10n, t.theme, settings.province),
                      icon: practiceThemeIcon(t.theme),
                      percent: t.percent,
                      onTap: () => _launchTheme(
                        t,
                        _themeLabel(l10n, t.theme, settings.province),
                      ),
                    ),
                  const SizedBox(height: 14),
                  _LinkTile(
                    icon: Icons.bar_chart_rounded,
                    title: l10n.homeStatsTitle,
                    subtitle: l10n.homeStatsSubtitle,
                    color: palette.blush,
                    onTap: () => context.push('/stats'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Asks how many questions to draw, remembers the choice, then starts.
  Future<void> _launchTheme(_ThemeMastery t, String label) async {
    final count = await showThemeLaunchSheet(
      context,
      themeLabel: label,
      themeIcon: practiceThemeIcon(t.theme),
      availableCount: t.count,
      initialCount: ref.read(practiceQuestionCountProvider),
    );
    if (count == null || !mounted) return;
    ref.read(practiceQuestionCountProvider.notifier).state = count;
    context.push(
      PracticeConfig(
        theme: t.theme,
        questionCount: count.effectiveFor(t.count),
        prioritizeUnseenOrWrong: true,
      ).toQuizRoute(),
    );
  }

  List<_ThemeMastery> _themeMasteries(
    List<Question> pool,
    ProgressState progress,
  ) {
    final byTheme = <String, List<Question>>{};
    for (final q in pool) {
      (byTheme[q.theme] ??= []).add(q);
    }
    return [
      for (final theme in kQuestionThemes)
        if (byTheme[theme] case final questions?)
          _ThemeMastery(
            theme,
            questions.length,
            computeMasteryPercent(questions, progress),
          ),
    ];
  }

  /// Theme with the lowest mastery (first in canonical order on ties).
  _ThemeMastery? _weakest(List<_ThemeMastery> themes) {
    _ThemeMastery? best;
    for (final t in themes) {
      if (best == null || t.percent < best.percent) best = t;
    }
    return best;
  }
}

/// Theme label, using the chosen province name for the provincial theme.
String _themeLabel(AppLocalizations l10n, String theme, String? province) =>
    theme == 'province' && province != null
    ? province
    : practiceThemeLabel(l10n, theme);

class _Hero extends StatelessWidget {
  const _Hero({
    required this.pool,
    required this.poolAsync,
    required this.masteredCount,
    required this.streak,
    required this.beaverController,
    required this.province,
    required this.nextTheme,
    required this.questionCount,
    required this.hasProgress,
    required this.showCta,
  });

  final List<Question> pool;
  final AsyncValue<List<Question>> poolAsync;
  final int masteredCount;
  final int streak;
  final BeaverController beaverController;
  final String? province;
  final _ThemeMastery? nextTheme;
  final PracticeQuestionCount questionCount;
  final bool hasProgress;
  final bool showCta;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);
    final total = pool.length;
    final value = total == 0 ? 0.0 : masteredCount / total;
    final percent = (value * 100).round();
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 360;
    final loading = poolAsync.isLoading && total == 0;
    final leafSize = math.min(150.0, math.max(96.0, width * 0.32));

    const onRed = Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: palette.red,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(34)),
      ),
      child: SafeArea(
        bottom: false,
        child: ErableConstrained(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 8, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: _HeroBeaverStreak(
                          controller: beaverController,
                          streak: streak,
                          compact: compact,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.homeSettingsTitle,
                      color: onRed,
                      icon: const Icon(Icons.settings_outlined),
                      onPressed: () => context.push('/settings'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Row(
                    children: [
                      MapleLeafGauge(value: value, size: leafSize),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!loading) ...[
                              Text(
                                l10n.homeMasteryPercent(percent),
                                style: theme.textTheme.headlineLarge?.copyWith(
                                  color: onRed,
                                  height: 1,
                                  fontSize: 36,
                                ),
                              ),
                              Text(
                                l10n.homeMasteryLabel,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: onRed,
                                  height: 1.1,
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                            Text(
                              loading
                                  ? l10n.commonLoading
                                  : l10n.homeMasteryDetail(
                                      masteredCount,
                                      total,
                                    ),
                              maxLines: compact ? 3 : 4,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: onRed.withValues(alpha: 0.9),
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ErableHeroChip(
                        icon: Icons.quiz_outlined,
                        label: poolAsync.hasError
                            ? l10n.commonError
                            : poolAsync.isLoading && total == 0
                            ? l10n.commonLoading
                            : l10n.homePoolSummary(total),
                      ),
                      ErableHeroChip(
                        key: const Key('home_province_chip'),
                        icon: Icons.location_on_outlined,
                        label: province ?? l10n.commonProvinceUnspecified,
                      ),
                    ],
                  ),
                ),
                if (showCta) ...[
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: ChunkyPressable(
                      key: const Key('home_continue_button'),
                      color: Colors.white,
                      edgeColor: palette.deepRed,
                      depth: 5,
                      borderRadius: 18,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 15,
                      ),
                      onTap: () => context.push(
                        nextTheme == null
                            ? '/practice'
                            : PracticeConfig(
                                theme: nextTheme!.theme,
                                questionCount: questionCount.effectiveFor(
                                  nextTheme!.count,
                                ),
                                prioritizeUnseenOrWrong: true,
                              ).toQuizRoute(),
                      ),
                      child: Row(
                        children: [
                          Text(
                            hasProgress
                                ? l10n.homeContinueTitle
                                : l10n.homeStartTitle,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: ErablePalette.light.red,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(width: 12),
                          if (nextTheme != null)
                            Expanded(
                              child: Text(
                                l10n.homeContinueSubtitle(
                                  _themeLabel(l10n, nextTheme!.theme, province),
                                  questionCount.drawCountFor(nextTheme!.count),
                                ),
                                textAlign: TextAlign.end,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: ErablePalette.light.ink.withValues(
                                    alpha: 0.65,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroBeaverStreak extends StatelessWidget {
  const _HeroBeaverStreak({
    required this.controller,
    required this.streak,
    required this.compact,
  });

  final BeaverController controller;
  final int streak;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);
    final hasStreak = streak > 0;
    final portholeSize = compact ? 46.0 : 54.0;

    return Container(
      key: const Key('home_beaver_streak'),
      padding: const EdgeInsets.fromLTRB(4, 4, 14, 4),
      decoration: BoxDecoration(
        color: palette.deepRed.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          BeaverPorthole(
            key: const Key('home_beaver_porthole'),
            controller: controller,
            size: portholeSize,
            semanticLabel: l10n.homeMascotSemantics,
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.local_fire_department_rounded,
                      size: 18,
                      color: hasStreak
                          ? const Color(0xFFFFC24A)
                          : Colors.white.withValues(alpha: 0.6),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        hasStreak
                            ? l10n.homeStreak(streak)
                            : l10n.homeMascotStreakZeroTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 1),
                Text(
                  hasStreak
                      ? l10n.homeMascotStreakSubtitle
                      : l10n.homeMascotStreakZeroSubtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);
    final enabled = onTap != null;
    final edge = enabled ? palette.ink : palette.tileBorder;

    return ChunkyPressable(
      color: theme.colorScheme.surface,
      edgeColor: edge,
      borderColor: edge,
      depth: 3,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: enabled ? palette.ink : palette.ink.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: palette.ink.withValues(alpha: 0.65),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLink extends StatelessWidget {
  const _SectionLink({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleLarge),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: palette.ink.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: palette.red, size: 28),
          ],
        ),
      ),
    );
  }
}

class _ThemeRow extends StatelessWidget {
  const _ThemeRow({
    required this.index,
    required this.animate,
    required this.label,
    required this.icon,
    required this.percent,
    required this.onTap,
  });

  /// Rang de la ligne, pour décaler le remplissage des barres en cascade.
  final int index;
  final bool animate;
  final String label;
  final IconData icon;
  final int percent;
  final VoidCallback onTap;

  static const Duration _fill = Duration(milliseconds: 700);
  static const Duration _stagger = Duration(milliseconds: 70);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: TweenAnimationBuilder<double>(
          // Les barres se remplissent depuis zéro à l'affichage de l'accueil,
          // en cascade d'une ligne à l'autre.
          tween: Tween<double>(begin: animate ? 0 : 1, end: 1),
          duration: animate ? _fill + _stagger * index : Duration.zero,
          curve: Interval(
            animate
                ? (_stagger * index).inMilliseconds /
                      (_fill + _stagger * index).inMilliseconds
                : 0,
            1,
            curve: Curves.easeOutCubic,
          ),
          builder: (context, t, _) => _row(context, theme, palette, t),
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    ThemeData theme,
    ErablePalette palette,
    double t,
  ) {
    final shown = (percent * t).round();
    return Row(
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 6),
              ChunkyProgressBar(
                value: percent / 100 * t,
                color: shown >= 100 ? kStreakGold : palette.red,
                trackColor: palette.track,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 44,
          child: Text(
            '$shown %',
            textAlign: TextAlign.end,
            style: theme.textTheme.labelLarge?.copyWith(
              color: palette.ink.withValues(alpha: 0.6),
            ),
          ),
        ),
      ],
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(icon, color: palette.red, size: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.ink.withValues(alpha: 0.65),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: palette.ink),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingCard extends StatelessWidget {
  const _OnboardingCard({
    required this.selectedLanguage,
    required this.selectedProvince,
    required this.onLanguageChanged,
    required this.onProvinceChanged,
    required this.onContinue,
  });

  final String selectedLanguage;
  final String? selectedProvince;
  final ValueChanged<String> onLanguageChanged;
  final ValueChanged<String?> onProvinceChanged;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.blush,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.homeWelcomeTitle, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(l10n.homeWelcomeSubtitle, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          Text(l10n.settingsLanguageLabel, style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'fr', label: Text(l10n.settingsLanguageFr)),
              ButtonSegment(value: 'en', label: Text(l10n.settingsLanguageEn)),
            ],
            selected: {selectedLanguage},
            onSelectionChanged: (values) => onLanguageChanged(values.first),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String?>(
            isExpanded: true,
            initialValue: selectedProvince,
            decoration: InputDecoration(
              labelText: l10n.settingsProvinceLabel,
              filled: true,
              fillColor: theme.colorScheme.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            items: [
              DropdownMenuItem<String?>(
                value: null,
                child: Text(l10n.commonProvinceUnspecified),
              ),
              for (final province in kCanadianProvinces)
                DropdownMenuItem<String?>(
                  value: province,
                  child: Text(province),
                ),
            ],
            onChanged: onProvinceChanged,
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: onContinue, child: Text(l10n.commonContinue)),
        ],
      ),
    );
  }
}
