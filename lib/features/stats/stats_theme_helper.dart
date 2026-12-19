import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Returns the localized display name for a canonical question [theme].
String localizedThemeLabel(AppLocalizations l10n, String theme) {
  switch (theme) {
    case 'histoire':
      return l10n.statsThemeHistoire;
    case 'gouvernement':
      return l10n.statsThemeGouvernement;
    case 'droits':
      return l10n.statsThemeDroits;
    case 'justice':
      return l10n.statsThemeJustice;
    case 'geographie':
      return l10n.statsThemeGeographie;
    case 'symboles':
      return l10n.statsThemeSymboles;
    case 'economie':
      return l10n.statsThemeEconomie;
    case 'identite':
      return l10n.statsThemeIdentite;
    case 'province':
      return l10n.statsThemeProvince;
    default:
      return theme;
  }
}

/// Returns an icon matching a canonical question [theme].
IconData themeIcon(String theme) {
  switch (theme) {
    case 'histoire':
      return Icons.history_edu_outlined;
    case 'gouvernement':
      return Icons.account_balance_outlined;
    case 'droits':
      return Icons.how_to_vote_outlined;
    case 'justice':
      return Icons.gavel_outlined;
    case 'geographie':
      return Icons.public_outlined;
    case 'symboles':
      return Icons.emoji_flags_outlined;
    case 'economie':
      return Icons.trending_up_outlined;
    case 'identite':
      return Icons.people_outline;
    case 'province':
      return Icons.map_outlined;
    default:
      return Icons.label_outline;
  }
}
