import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/question.dart';
import '../../core/progress/progress_provider.dart';
import '../../core/settings/settings_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/erable_widgets.dart';
import '../../l10n/app_localizations.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: erableRedAppBar(
        context,
        rounded: true,
        title: Text(l10n.settingsTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
        children: [
          ErableConstrained(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Section(
                  icon: Icons.translate_rounded,
                  title: l10n.settingsLanguageLabel,
                  child: SegmentedButton<String>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: 'fr',
                        label: Text(l10n.settingsLanguageFr),
                      ),
                      ButtonSegment(
                        value: 'en',
                        label: Text(l10n.settingsLanguageEn),
                      ),
                    ],
                    selected: {settings.languageCode},
                    onSelectionChanged: (values) =>
                        settingsNotifier.setLanguage(values.first),
                  ),
                ),
                _Section(
                  icon: Icons.location_on_outlined,
                  title: l10n.settingsProvinceLabel,
                  child: DropdownButtonFormField<String?>(
                    isExpanded: true,
                    initialValue: settings.province,
                    decoration: InputDecoration(
                      helperText: l10n.settingsProvinceHelper,
                      helperMaxLines: 3,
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
                    onChanged: (value) => settingsNotifier.setProvince(value),
                  ),
                ),
                _Section(
                  icon: Icons.contrast_rounded,
                  title: l10n.settingsThemeLabel,
                  child: SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text(l10n.settingsThemeSystem),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text(l10n.settingsThemeLight),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text(l10n.settingsThemeDark),
                      ),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (values) =>
                        settingsNotifier.setThemeMode(values.first),
                  ),
                ),
                ErableTile(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: SwitchListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    title: Text(
                      l10n.settingsMunicipalLabel,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    subtitle: Text(
                      l10n.settingsMunicipalHelper,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.ink.withValues(alpha: 0.65),
                      ),
                    ),
                    value: settings.includeMunicipal,
                    onChanged: settingsNotifier.setIncludeMunicipal,
                  ),
                ),
                const SizedBox(height: 24),
                _Section(
                  icon: Icons.auto_awesome_rounded,
                  title: l10n.settingsFeedbackSection,
                  child: ErableTile(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SwitchListTile(
                          key: const Key('settings_animations_switch'),
                          title: Text(
                            l10n.settingsAnimationsLabel,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          subtitle: Text(
                            l10n.settingsAnimationsHelper,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: palette.ink.withValues(alpha: 0.65),
                            ),
                          ),
                          value: settings.animationsEnabled,
                          onChanged: settingsNotifier.setAnimationsEnabled,
                        ),
                        Divider(
                          height: 1,
                          thickness: 1,
                          indent: 16,
                          endIndent: 16,
                          color: palette.tileBorder,
                        ),
                        SwitchListTile(
                          key: const Key('settings_sounds_switch'),
                          title: Text(
                            l10n.settingsSoundsLabel,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          subtitle: Text(
                            l10n.settingsSoundsHelper,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: palette.ink.withValues(alpha: 0.65),
                            ),
                          ),
                          value: settings.soundsEnabled,
                          onChanged: settingsNotifier.setSoundsEnabled,
                        ),
                        Divider(
                          height: 1,
                          thickness: 1,
                          indent: 16,
                          endIndent: 16,
                          color: palette.tileBorder,
                        ),
                        SwitchListTile(
                          key: const Key('settings_haptics_switch'),
                          title: Text(
                            l10n.settingsHapticsLabel,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          subtitle: Text(
                            l10n.settingsHapticsHelper,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: palette.ink.withValues(alpha: 0.65),
                            ),
                          ),
                          value: settings.hapticsEnabled,
                          onChanged: settingsNotifier.setHapticsEnabled,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Material(
                  color: palette.blush,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _confirmReset(context, ref),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, color: palette.red),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.settingsResetProgressTitle,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: theme.brightness == Brightness.dark
                                        ? palette.ink
                                        : palette.red,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  l10n.settingsResetProgressSubtitle,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: palette.ink.withValues(alpha: 0.7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded, color: palette.red),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.settingsResetConfirmTitle),
        content: Text(l10n.settingsResetConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonReset),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(progressProvider.notifier).reset();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.settingsResetDone)));
      }
    }
  }
}

/// Settings group: an icon + heavy title over its control.
class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = ErablePalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: palette.blush,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: palette.red),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
