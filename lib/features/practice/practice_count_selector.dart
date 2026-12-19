import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/erable_widgets.dart';
import 'practice_models.dart';

/// Last question-count choice made on the practice screen (session only).
final practiceQuestionCountProvider = StateProvider<PracticeQuestionCount>(
  (ref) => PracticeQuestionCount.ten,
);

/// Four-step selector (10 / 20 / 30 / 40) shown on the red practice header.
///
/// Steps larger than [availableCount] are disabled; the first step shows
/// [availableCount] instead of 10 when fewer questions match. [selected] is
/// expected to already be a valid step (see
/// [PracticeQuestionCount.effectiveFor]).
class PracticeCountSelector extends StatelessWidget {
  const PracticeCountSelector({
    super.key,
    required this.selected,
    required this.availableCount,
    required this.onChanged,
  });

  final PracticeQuestionCount selected;
  final int availableCount;
  final ValueChanged<PracticeQuestionCount> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final (i, count) in PracticeQuestionCount.selectable.indexed) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: _CountChoice(
              key: Key('practice_count_${count.queryValue}'),
              // Only the first step can exceed the pool (it then draws it all).
              label: count == PracticeQuestionCount.ten
                  ? '${count.drawCountFor(availableCount)}'
                  : '${count.limit}',
              selected: selected == count,
              enabled: count.isAvailableFor(availableCount),
              onTap: () => onChanged(count),
            ),
          ),
        ],
      ],
    );
  }
}

class _CountChoice extends StatelessWidget {
  const _CountChoice({
    super.key,
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = ErablePalette.of(context);
    final textColor = selected
        ? ErablePalette.light.red
        : Colors.white.withValues(alpha: enabled ? 1 : 0.45);
    return Semantics(
      selected: selected,
      enabled: enabled,
      button: true,
      child: ChunkyPressable(
        color: selected
            ? Colors.white
            : palette.deepRed.withValues(alpha: enabled ? 0.55 : 0.25),
        edgeColor: selected ? palette.deepRed : Colors.transparent,
        depth: selected ? 4 : 0,
        borderRadius: 16,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        onTap: enabled ? onTap : null,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontSize: 18, color: textColor),
          ),
        ),
      ),
    );
  }
}
