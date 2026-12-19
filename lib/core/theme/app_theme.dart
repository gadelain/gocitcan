import 'package:material_ui/material_ui.dart';

/// Canadian flag red, the brand color of the "Feuille d'érable" design.
const Color kCanadianRed = Color(0xFFE3121B);

/// Gold of the practice "streak" state (beaver bubble, progress bar fill and
/// milestone accents).
const Color kStreakGold = Color(0xFFF2A516);

/// Font family bundled in `assets/fonts` (Bricolage Grotesque, SIL OFL).
const String kAppFontFamily = 'BricolageGrotesque';

/// Brand palette of the "Feuille d'érable" design, exposed as a
/// [ThemeExtension] so widgets can read the chunky-button colors that do not
/// map cleanly onto Material roles.
@immutable
class ErablePalette extends ThemeExtension<ErablePalette> {
  const ErablePalette({
    required this.red,
    required this.deepRed,
    required this.blush,
    required this.ink,
    required this.success,
    required this.successSoft,
    required this.track,
    required this.tileBorder,
    required this.badge,
  });

  /// Main brand red (hero background, primary buttons, progress fills).
  final Color red;

  /// Darker red used for the "3D" button edge and emphasis text.
  final Color deepRed;

  /// Pale pink surface (tags, icon tiles, feedback sheet).
  final Color blush;

  /// Primary text color (reddish near-black instead of neutral grey).
  final Color ink;

  /// Correct-answer color (the only non-red hue of the palette).
  final Color success;

  /// Soft background for correct-answer feedback.
  final Color successSoft;

  /// Empty part of progress bars.
  final Color track;

  /// Border and bottom edge of idle answer tiles.
  final Color tileBorder;

  /// Background of idle letter badges.
  final Color badge;

  static const light = ErablePalette(
    red: kCanadianRed,
    deepRed: Color(0xFF9E0B12),
    blush: Color(0xFFFFE6E4),
    ink: Color(0xFF2A0A0C),
    success: Color(0xFF0E7A5C),
    successSoft: Color(0xFFE0F3EC),
    track: Color(0xFFF3ECEC),
    tileBorder: Color(0xFFEADADA),
    badge: Color(0xFFF6EFEF),
  );

  static const dark = ErablePalette(
    red: Color(0xFFD3111A),
    deepRed: Color(0xFF7A070D),
    blush: Color(0xFF3A1416),
    ink: Color(0xFFFBEDEC),
    success: Color(0xFF3FBF94),
    successSoft: Color(0xFF12352B),
    track: Color(0xFF3A2224),
    tileBorder: Color(0xFF4A2A2C),
    badge: Color(0xFF3A2224),
  );

  static ErablePalette of(BuildContext context) =>
      Theme.of(context).extension<ErablePalette>() ?? light;

  @override
  ErablePalette copyWith({
    Color? red,
    Color? deepRed,
    Color? blush,
    Color? ink,
    Color? success,
    Color? successSoft,
    Color? track,
    Color? tileBorder,
    Color? badge,
  }) {
    return ErablePalette(
      red: red ?? this.red,
      deepRed: deepRed ?? this.deepRed,
      blush: blush ?? this.blush,
      ink: ink ?? this.ink,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      track: track ?? this.track,
      tileBorder: tileBorder ?? this.tileBorder,
      badge: badge ?? this.badge,
    );
  }

  @override
  ErablePalette lerp(ThemeExtension<ErablePalette>? other, double t) {
    if (other is! ErablePalette) return this;
    return ErablePalette(
      red: Color.lerp(red, other.red, t)!,
      deepRed: Color.lerp(deepRed, other.deepRed, t)!,
      blush: Color.lerp(blush, other.blush, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      track: Color.lerp(track, other.track, t)!,
      tileBorder: Color.lerp(tileBorder, other.tileBorder, t)!,
      badge: Color.lerp(badge, other.badge, t)!,
    );
  }
}

class AppTheme {
  const AppTheme._();

  static ThemeData light() => _build(Brightness.light, ErablePalette.light);

  static ThemeData dark() => _build(Brightness.dark, ErablePalette.dark);

  static ThemeData _build(Brightness brightness, ErablePalette p) {
    final isDark = brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF1C1011) : Colors.white;

    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: kCanadianRed,
          brightness: brightness,
        ).copyWith(
          primary: p.red,
          onPrimary: Colors.white,
          primaryContainer: p.blush,
          onPrimaryContainer: isDark ? p.ink : p.deepRed,
          secondaryContainer: p.blush,
          onSecondaryContainer: isDark ? p.ink : p.deepRed,
          error: isDark ? const Color(0xFFFF6B6B) : p.deepRed,
          errorContainer: p.blush,
          onErrorContainer: isDark ? p.ink : p.deepRed,
          surface: surface,
          onSurface: p.ink,
          outlineVariant: p.tileBorder,
          surfaceContainerHighest: p.track,
        );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      fontFamily: kAppFontFamily,
      scaffoldBackgroundColor: surface,
      extensions: [p],
    );

    final text = base.textTheme.apply(bodyColor: p.ink, displayColor: p.ink);

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );
    const buttonText = TextStyle(
      fontFamily: kAppFontFamily,
      fontWeight: FontWeight.w800,
      fontSize: 16,
    );

    return base.copyWith(
      textTheme: text.copyWith(
        headlineLarge: text.headlineLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.6,
        ),
        headlineMedium: text.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
        headlineSmall: text.headlineSmall?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: surface,
        foregroundColor: p.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: kAppFontFamily,
          fontWeight: FontWeight.w800,
          fontSize: 22,
          color: p.ink,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: p.tileBorder, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.red,
          foregroundColor: Colors.white,
          disabledBackgroundColor: p.track,
          disabledForegroundColor: p.ink.withValues(alpha: 0.4),
          minimumSize: const Size.fromHeight(54),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.ink,
          minimumSize: const Size.fromHeight(54),
          side: BorderSide(color: p.ink, width: 2),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: p.blush,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        labelStyle: TextStyle(
          fontFamily: kAppFontFamily,
          fontWeight: FontWeight.w700,
          color: isDark ? p.ink : p.deepRed,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.red,
        linearTrackColor: p.track,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : null,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.red : null,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: p.red,
          selectedForegroundColor: Colors.white,
          foregroundColor: p.ink,
          backgroundColor: surface,
          side: BorderSide(color: p.tileBorder, width: 2),
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: kAppFontFamily,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.tileBorder, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.tileBorder, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.red, width: 2),
        ),
      ),
    );
  }
}
