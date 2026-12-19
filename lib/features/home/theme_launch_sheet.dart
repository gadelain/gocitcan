import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/erable_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../practice/practice_count_selector.dart';
import '../practice/practice_models.dart';

/// Opens the "how many questions?" sheet for a theme launched from Home.
///
/// Resolves to the chosen count when the user starts the session, or `null`
/// when the sheet is dismissed. The caller saves the choice and navigates.
Future<PracticeQuestionCount?> showThemeLaunchSheet(
  BuildContext context, {
  required String themeLabel,
  required IconData themeIcon,
  required int availableCount,
  required PracticeQuestionCount initialCount,
}) {
  return showModalBottomSheet<PracticeQuestionCount>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => ThemeLaunchSheet(
      themeLabel: themeLabel,
      themeIcon: themeIcon,
      availableCount: availableCount,
      initialCount: initialCount,
    ),
  );
}

/// Bottom sheet content: theme name, question-count selector, start button.
class ThemeLaunchSheet extends StatefulWidget {
  const ThemeLaunchSheet({
    super.key,
    required this.themeLabel,
    required this.themeIcon,
    required this.availableCount,
    required this.initialCount,
  });

  final String themeLabel;
  final IconData themeIcon;
  final int availableCount;
  final PracticeQuestionCount initialCount;

  @override
  State<ThemeLaunchSheet> createState() => _ThemeLaunchSheetState();
}

class _ThemeLaunchSheetState extends State<ThemeLaunchSheet> {
  late PracticeQuestionCount _selected = widget.initialCount.effectiveFor(
    widget.availableCount,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);

    return SafeArea(
      top: false,
      child: ErableConstrained(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: palette.blush,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(widget.themeIcon, color: palette.red),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.themeLabel,
                          key: const Key('theme_sheet_title'),
                          style: theme.textTheme.titleLarge,
                        ),
                        Text(
                          l10n.commonQuestionsCount(widget.availableCount),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: palette.ink.withValues(alpha: 0.65),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                decoration: BoxDecoration(
                  color: palette.red,
                  borderRadius: BorderRadius.circular(22),
                ),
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
                      selected: _selected,
                      availableCount: widget.availableCount,
                      onChanged: (count) => setState(() => _selected = count),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ChunkyEdge(
                enabled: true,
                child: FilledButton(
                  key: const Key('theme_sheet_start_button'),
                  onPressed: () => Navigator.of(context).pop(_selected),
                  child: Text(l10n.homeStartTitle),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
