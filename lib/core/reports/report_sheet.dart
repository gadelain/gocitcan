import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../models/question.dart';
import '../settings/settings_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/erable_widgets.dart';
import 'question_report.dart';
import 'report_service.dart';

/// Small round flag button that opens the report sheet for [question].
///
/// [selectedIndex] is the displayed option the user picked, if any. The flag
/// is filled once the question has been reported from this device.
class QuestionReportButton extends ConsumerWidget {
  const QuestionReportButton({
    super.key,
    required this.question,
    required this.languageCode,
    this.selectedIndex,
    this.color,
  });

  final PresentedQuestion question;
  final String languageCode;
  final int? selectedIndex;

  /// Icon color; defaults to the theme ink.
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final palette = ErablePalette.of(context);
    final reported = ref.watch(
      reportedQuestionIdsProvider.select((ids) => ids.contains(question.id)),
    );
    final iconColor = color ?? palette.ink;

    return IconButton(
      key: Key('report_button_${question.id}'),
      tooltip: reported
          ? l10n.reportButtonTooltipDone
          : l10n.reportButtonTooltip,
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(
        backgroundColor: iconColor.withValues(alpha: 0.10),
        minimumSize: const Size(40, 40),
      ),
      icon: Icon(
        reported ? Icons.flag_rounded : Icons.outlined_flag_rounded,
        color: iconColor,
        size: 22,
      ),
      onPressed: () => showQuestionReportSheet(
        context,
        question: question,
        languageCode: languageCode,
        selectedIndex: selectedIndex,
      ),
    );
  }
}

/// Opens the report sheet; shows a thank-you snack bar once submitted.
Future<void> showQuestionReportSheet(
  BuildContext context, {
  required PresentedQuestion question,
  required String languageCode,
  int? selectedIndex,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = AppLocalizations.of(context)!;
  final delivery = await showModalBottomSheet<ReportDelivery>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => QuestionReportSheet(
      question: question,
      languageCode: languageCode,
      selectedIndex: selectedIndex,
    ),
  );
  if (delivery == null) return;
  messenger?.showSnackBar(
    SnackBar(
      content: Text(
        delivery == ReportDelivery.sent
            ? l10n.reportThanksSent
            : l10n.reportThanksQueued,
      ),
    ),
  );
}

/// Sheet content: category chips, optional comment and send button.
class QuestionReportSheet extends ConsumerStatefulWidget {
  const QuestionReportSheet({
    super.key,
    required this.question,
    required this.languageCode,
    this.selectedIndex,
  });

  final PresentedQuestion question;
  final String languageCode;
  final int? selectedIndex;

  @override
  ConsumerState<QuestionReportSheet> createState() =>
      _QuestionReportSheetState();
}

class _QuestionReportSheetState extends ConsumerState<QuestionReportSheet> {
  ReportCategory? _category;
  final _comment = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  String _label(AppLocalizations l10n, ReportCategory c) => switch (c) {
    ReportCategory.wrongAnswer => l10n.reportCategoryWrongAnswer,
    ReportCategory.wrongExplanation => l10n.reportCategoryWrongExplanation,
    ReportCategory.typoTranslation => l10n.reportCategoryTypoTranslation,
    ReportCategory.outdated => l10n.reportCategoryOutdated,
    ReportCategory.other => l10n.reportCategoryOther,
  };

  static String _platform() {
    if (kIsWeb) return 'other';
    if (Platform.isAndroid) return 'android';
    if (Platform.isIOS) return 'ios';
    return 'other';
  }

  Future<void> _send() async {
    final category = _category;
    if (category == null || _sending) return;
    setState(() => _sending = true);

    final q = widget.question;
    final lang = widget.languageCode;
    final options = q.options(lang);
    final selected = widget.selectedIndex;
    final comment = _comment.text.trim();
    final appVersion = await ref
        .read(appVersionProvider.future)
        .catchError((_) => null);

    final report = QuestionReport(
      reportId: QuestionReport.newReportId(),
      questionId: q.id,
      category: category,
      language: lang,
      comment: comment.isEmpty ? null : comment,
      questionText: q.text(lang),
      selectedAnswer: (selected != null && selected < options.length)
          ? options[selected]
          : null,
      correctAnswer: options[q.correctIndex],
      province: ref.read(settingsProvider).province,
      appVersion: appVersion,
      platform: _platform(),
    );
    final delivery = await ref
        .read(reportedQuestionIdsProvider.notifier)
        .submit(report);
    if (mounted) Navigator.of(context).pop(delivery);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);
    final alreadyReported = ref.watch(
      reportedQuestionIdsProvider.select(
        (ids) => ids.contains(widget.question.id),
      ),
    );
    final muted = palette.ink.withValues(alpha: 0.65);

    return Padding(
      // Keep the comment field above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: ErableConstrained(
          child: SingleChildScrollView(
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
                      child: Icon(Icons.flag_rounded, color: palette.red),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.reportSheetTitle,
                            key: const Key('report_sheet_title'),
                            style: theme.textTheme.titleLarge,
                          ),
                          Text(
                            l10n.reportSheetQuestionId(widget.question.id),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (alreadyReported) ...[
                  const SizedBox(height: 10),
                  Text(
                    l10n.reportSheetAlreadyReported,
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  l10n.reportSheetCategoryLabel,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in ReportCategory.values)
                      ChoiceChip(
                        key: Key('report_category_${c.wireValue}'),
                        label: Text(_label(l10n, c)),
                        selected: _category == c,
                        onSelected: _sending
                            ? null
                            : (_) => setState(() => _category = c),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  key: const Key('report_comment_field'),
                  controller: _comment,
                  enabled: !_sending,
                  maxLength: 500,
                  minLines: 2,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l10n.reportSheetCommentLabel,
                    hintText: l10n.reportSheetCommentHint,
                    border: const OutlineInputBorder(),
                  ),
                ),
                Text(
                  l10n.reportSheetPrivacy,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
                const SizedBox(height: 14),
                ChunkyEdge(
                  enabled: _category != null && !_sending,
                  child: FilledButton.icon(
                    key: const Key('report_send_button'),
                    onPressed: _category == null || _sending ? null : _send,
                    icon: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_rounded),
                    label: Text(l10n.reportSheetSend),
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
