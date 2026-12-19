import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/question_repository.dart';
import '../../core/models/question.dart';
import '../../core/progress/progress_models.dart';
import '../../core/progress/progress_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/erable_widgets.dart';
import '../../l10n/app_localizations.dart';
import 'practice_count_selector.dart';
import 'practice_models.dart';

class PracticeScreen extends ConsumerStatefulWidget {
  const PracticeScreen({super.key});

  @override
  ConsumerState<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends ConsumerState<PracticeScreen> {
  String? _selectedTheme;
  bool _prioritizeUnseenOrWrong = false;
  bool _errorsOnly = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final poolAsync = ref.watch(questionPoolProvider);
    final progress = ref.watch(progressProvider);

    return poolAsync.when(
      loading: () => Scaffold(
        appBar: erableRedAppBar(
          context,
          rounded: true,
          title: Text(l10n.practiceTitle),
        ),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Scaffold(
        appBar: erableRedAppBar(
          context,
          rounded: true,
          title: Text(l10n.practiceTitle),
        ),
        body: Center(
          child: Text(
            l10n.commonError,
            style: TextStyle(color: colorScheme.error),
          ),
        ),
      ),
      data: (pool) => _buildContent(context, pool, progress),
    );
  }

  Widget _buildContent(
    BuildContext context,
    List<Question> pool,
    ProgressState progress,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);

    final wrongIdSet = progress.wrongQuestionIds.toSet();
    final wrongInPool = [
      for (final q in pool)
        if (wrongIdSet.contains(q.id)) q,
    ];
    final hasErrors = wrongInPool.isNotEmpty;
    final effectiveErrorsOnly = _errorsOnly && hasErrors;

    final storedCount = ref.watch(practiceQuestionCountProvider);
    final baseConfig = PracticeConfig(
      theme: _selectedTheme,
      questionCount: PracticeQuestionCount.all,
      errorsOnly: effectiveErrorsOnly,
    );
    final availableCount = filterPracticeQuestions(
      pool,
      progress,
      baseConfig,
    ).length;
    // A remembered step that is too large for this theme falls back to "all"
    // without overwriting the remembered choice.
    final questionCount = storedCount.effectiveFor(availableCount);

    final config = baseConfig.copyWith(
      questionCount: questionCount,
      prioritizeUnseenOrWrong: effectiveErrorsOnly
          ? false
          : _prioritizeUnseenOrWrong,
    );

    final drawCount = questionCount.limit == null
        ? availableCount
        : min(questionCount.limit!, availableCount);

    // Group questions by theme for display.
    final byTheme = <String, List<Question>>{
      for (final t in kQuestionThemes) t: [],
    };
    for (final q in pool) {
      byTheme.putIfAbsent(q.theme, () => []).add(q);
    }

    return Scaffold(
      appBar: erableRedAppBar(context, title: Text(l10n.practiceTitle)),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          ErableHeroPanel(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.practiceQuestionCountLabel,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 10),
                PracticeCountSelector(
                  selected: questionCount,
                  availableCount: availableCount,
                  onChanged: (count) =>
                      ref.read(practiceQuestionCountProvider.notifier).state =
                          count,
                ),
              ],
            ),
          ),
          ErableConstrained(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ErableSectionTitle(l10n.practiceOptionsTitle),
                  const SizedBox(height: 10),
                  ErableTile(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: Text(
                            l10n.practicePrioritizeLabel,
                            style: _switchTitle(theme),
                          ),
                          subtitle: Text(
                            l10n.practicePrioritizeHelper,
                            style: _switchSubtitle(theme, palette),
                          ),
                          value: effectiveErrorsOnly
                              ? false
                              : _prioritizeUnseenOrWrong,
                          onChanged: effectiveErrorsOnly
                              ? null
                              : (value) {
                                  setState(
                                    () => _prioritizeUnseenOrWrong = value,
                                  );
                                },
                        ),
                        Divider(
                          height: 2,
                          thickness: 2,
                          color: palette.tileBorder,
                        ),
                        SwitchListTile(
                          key: const Key('practice_errors_only_switch'),
                          title: Text(
                            l10n.practiceErrorsOnlyLabel,
                            style: _switchTitle(theme),
                          ),
                          subtitle: Text(
                            hasErrors
                                ? l10n.practiceErrorsOnlyHelper(
                                    wrongInPool.length,
                                  )
                                : l10n.practiceErrorsOnlyEmpty,
                            style: _switchSubtitle(theme, palette),
                          ),
                          value: effectiveErrorsOnly,
                          onChanged: hasErrors
                              ? (value) {
                                  setState(() => _errorsOnly = value);
                                }
                              : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  ErableSectionTitle(l10n.practiceThemesTitle),
                  const SizedBox(height: 10),
                  _ThemeTile(
                    themeKey: null,
                    label: practiceThemeLabel(l10n, null),
                    icon: practiceThemeIcon(null),
                    availableCount: effectiveErrorsOnly
                        ? wrongInPool.length
                        : pool.length,
                    masteryPercent: computeMasteryPercent(pool, progress),
                    errorsOnly: effectiveErrorsOnly,
                    selected: _selectedTheme == null,
                    onTap: () => setState(() => _selectedTheme = null),
                  ),
                  for (final themeKey in kQuestionThemes)
                    Builder(
                      builder: (context) {
                        final themeQuestions =
                            byTheme[themeKey] ?? const <Question>[];
                        final themeErrorCount = effectiveErrorsOnly
                            ? themeQuestions
                                  .where((q) => wrongIdSet.contains(q.id))
                                  .length
                            : themeQuestions.length;
                        return _ThemeTile(
                          themeKey: themeKey,
                          label: practiceThemeLabel(l10n, themeKey),
                          icon: practiceThemeIcon(themeKey),
                          availableCount: themeErrorCount,
                          masteryPercent: computeMasteryPercent(
                            themeQuestions,
                            progress,
                          ),
                          errorsOnly: effectiveErrorsOnly,
                          selected: _selectedTheme == themeKey,
                          onTap: () =>
                              setState(() => _selectedTheme = themeKey),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              top: BorderSide(color: palette.tileBorder, width: 2),
            ),
          ),
          child: ErableConstrained(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (drawCount == 0) ...[
                    Text(
                      l10n.practiceNoQuestionsAvailable,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.red,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  ChunkyEdge(
                    enabled: drawCount > 0,
                    child: FilledButton.icon(
                      key: const Key('practice_start_button'),
                      onPressed: drawCount > 0
                          ? () => context.push(config.toQuizRoute())
                          : null,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(l10n.practiceStartButton(drawCount)),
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

  TextStyle? _switchTitle(ThemeData theme) => theme.textTheme.titleSmall
      ?.copyWith(fontWeight: FontWeight.w800, fontSize: 15);

  TextStyle? _switchSubtitle(ThemeData theme, ErablePalette palette) => theme
      .textTheme
      .bodySmall
      ?.copyWith(color: palette.ink.withValues(alpha: 0.65));
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
    required this.themeKey,
    required this.label,
    required this.icon,
    required this.availableCount,
    required this.masteryPercent,
    required this.errorsOnly,
    required this.selected,
    required this.onTap,
  });

  final String? themeKey;
  final String label;
  final IconData icon;
  final int availableCount;
  final int masteryPercent;
  final bool errorsOnly;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);

    final countLabel = errorsOnly
        ? l10n.practiceErrorsCount(availableCount)
        : l10n.commonQuestionsCount(availableCount);
    final border = selected ? palette.red : palette.tileBorder;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Semantics(
        selected: selected,
        child: ChunkyPressable(
          key: Key('practice_theme_${themeKey ?? 'all'}'),
          color: selected ? palette.blush : theme.colorScheme.surface,
          edgeColor: border,
          borderColor: border,
          depth: 3,
          borderRadius: 18,
          padding: const EdgeInsets.all(12),
          onTap: onTap,
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: selected ? palette.red : palette.blush,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 21,
                  color: selected ? Colors.white : palette.red,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$countLabel · ${l10n.practiceMasteredPercent(masteryPercent)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: availableCount == 0
                            ? palette.red
                            : palette.ink.withValues(alpha: 0.65),
                      ),
                    ),
                    const SizedBox(height: 7),
                    ChunkyProgressBar(
                      value: masteryPercent / 100,
                      color: palette.red,
                      trackColor: selected
                          ? theme.colorScheme.surface
                          : palette.track,
                      height: 6,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected
                    ? palette.red
                    : palette.ink.withValues(alpha: 0.35),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
