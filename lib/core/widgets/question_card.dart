import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../models/question.dart';
import '../theme/app_theme.dart';
import 'erable_widgets.dart';
import 'maple_leaf_particles.dart';

/// Reusable widget displaying a [PresentedQuestion], selectable answer options
/// as thick lettered tiles, optional answered state (green/red), optional
/// explanation, and a subtle badge when [PresentedQuestion.timeSensitive].
///
/// Lorsque [animateFeedback] est `false` (comportement par défaut, utilisé par
/// l'examen blanc et la révision), aucune animation de résultat ni particule
/// n'est exécutée.
class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.question,
    required this.languageCode,
    this.selectedIndex,
    this.showResult = false,
    this.showExplanation = true,
    this.onSelectOption,
    this.animateFeedback = false,
    this.animateSelection = false,
    this.animationsEnabled = true,
    this.onOptionTapFeedback,
    this.mascot,
  });

  final PresentedQuestion question;
  final String languageCode;
  final int? selectedIndex;
  final bool showResult;
  final bool showExplanation;
  final ValueChanged<int>? onSelectOption;

  /// Active les animations dynamiques de réponse (rebond, coche dessinée,
  /// éclat de feuilles, tremblement sur erreur, délai 200 ms sur la bonne
  /// réponse). Laisser à `false` pour l'examen blanc.
  final bool animateFeedback;

  /// Active uniquement un léger « pop » d'échelle neutre au choix d'une
  /// réponse, sans couleur verte/rouge ni icône de correction (mode examen).
  final bool animateSelection;

  /// Réglage utilisateur d'activation des animations (combiné avec
  /// [MediaQuery.disableAnimationsOf]).
  final bool animationsEnabled;

  /// Callback optionnel appelé dès le toucher d'une tuile (pour son/vibration
  /// de tap et événement mascotte).
  final VoidCallback? onOptionTapFeedback;

  /// Emplacement optionnel documenté pour afficher une mascotte (ex. Rive) à
  /// côté de l'énoncé de la question.
  final Widget? mascot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    final options = question.options(languageCode);
    final explanation = question.explanation(languageCode);

    final promptText = Text(
      question.text(languageCode),
      style: theme.textTheme.headlineSmall?.copyWith(fontSize: 23, height: 1.2),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (question.timeSensitive) ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: palette.badge,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.schedule, size: 14, color: palette.ink),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      l10n.commonTimeSensitiveBadge,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: palette.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        if (mascot != null)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: promptText),
              const SizedBox(width: 12),
              mascot!,
            ],
          )
        else
          promptText,
        const SizedBox(height: 20),
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(height: 6),
          _OptionTile(
            key: ValueKey('option_${question.id}_$i'),
            label: options[i],
            index: i,
            isSelected: selectedIndex == i,
            isCorrect: i == question.correctIndex,
            showResult: showResult,
            animateFeedback: animateFeedback,
            animateSelection: animateSelection,
            animationsEnabled: animationsEnabled,
            onTapFeedback: onOptionTapFeedback,
            onTap: onSelectOption == null ? null : () => onSelectOption!(i),
          ),
        ],
        if (showResult && showExplanation && explanation != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: palette.blush,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.commonExplanationTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.brightness == Brightness.dark
                        ? palette.ink
                        : palette.red,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  explanation,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _OptionTile extends StatefulWidget {
  const _OptionTile({
    super.key,
    required this.label,
    required this.index,
    required this.isSelected,
    required this.isCorrect,
    required this.showResult,
    required this.animateFeedback,
    required this.animateSelection,
    required this.animationsEnabled,
    required this.onTapFeedback,
    required this.onTap,
  });

  final String label;
  final int index;
  final bool isSelected;
  final bool isCorrect;
  final bool showResult;
  final bool animateFeedback;
  final bool animateSelection;
  final bool animationsEnabled;
  final VoidCallback? onTapFeedback;
  final VoidCallback? onTap;

  @override
  State<_OptionTile> createState() => _OptionTileState();
}

class _OptionTileState extends State<_OptionTile>
    with TickerProviderStateMixin {
  late final AnimationController _tapBounceController;
  late final Animation<double> _tapBounceScale;

  late final AnimationController _badgeFlipController;
  late final Animation<double> _badgeRotation;
  late final Animation<double> _checkProgress;

  late final AnimationController _pulseController;
  late final Animation<double> _pulseScale;

  Timer? _delayedRevealTimer;
  bool _correctRevealed = false;
  bool _showLeafBurst = false;
  bool _shakeTriggered = false;
  bool _tapFeedbackSent = false;

  bool _effectiveAnimate(BuildContext context) {
    if (!widget.animateFeedback || !widget.animationsEnabled) return false;
    return !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
  }

  bool _effectiveSelectionAnimate(BuildContext context) {
    if (!widget.animateSelection || !widget.animationsEnabled) return false;
    return !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
  }

  bool _effectiveTapBounce(BuildContext context) =>
      _effectiveAnimate(context) || _effectiveSelectionAnimate(context);

  @override
  void initState() {
    super.initState();

    _tapBounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _tapBounceScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 0.97,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 35,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 0.97,
          end: 1.02,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 35,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.02,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 30,
      ),
    ]).animate(_tapBounceController);

    _badgeFlipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
    );
    _badgeRotation = Tween<double>(begin: 0, end: math.pi).animate(
      CurvedAnimation(
        parent: _badgeFlipController,
        curve: const Interval(0.0, 0.55, curve: Curves.easeInOutCubic),
      ),
    );
    _checkProgress = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _badgeFlipController,
        curve: const Interval(0.45, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _pulseScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 1.035,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.035,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 55,
      ),
    ]).animate(_pulseController);

    if (widget.showResult && widget.isCorrect) {
      _correctRevealed = true;
      _badgeFlipController.value = 1;
    }
  }

  @override
  void didUpdateWidget(covariant _OptionTile oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!widget.animateFeedback) {
      _cancelTimers();
      _correctRevealed = widget.showResult && widget.isCorrect;
      _showLeafBurst = false;
      _shakeTriggered = false;
      return;
    }

    final animate = _effectiveAnimate(context);

    if (!oldWidget.showResult && widget.showResult) {
      if (widget.isCorrect && widget.isSelected) {
        // Bonne réponse sélectionnée : coche qui pivote + éclat de feuilles.
        _correctRevealed = true;
        if (animate) {
          _showLeafBurst = true;
          _badgeFlipController.forward(from: 0);
        } else {
          _showLeafBurst = false;
          _badgeFlipController.value = 1;
        }
      } else if (widget.isSelected && !widget.isCorrect) {
        // Mauvaise réponse choisie : tremblement horizontal (~350 ms, 8 px).
        _shakeTriggered = animate;
      } else if (widget.isCorrect && !widget.isSelected) {
        // Bonne réponse révélée après erreur : 200 ms plus tard avec pulsation.
        _cancelTimers();
        if (animate) {
          _correctRevealed = false;
          _delayedRevealTimer = Timer(const Duration(milliseconds: 200), () {
            if (!mounted) return;
            setState(() {
              _correctRevealed = true;
            });
            _badgeFlipController.forward(from: 0);
            _pulseController.forward(from: 0);
          });
        } else {
          _correctRevealed = true;
          _badgeFlipController.value = 1;
        }
      }
    } else if (oldWidget.showResult && !widget.showResult) {
      _cancelTimers();
      _correctRevealed = false;
      _showLeafBurst = false;
      _shakeTriggered = false;
      _badgeFlipController.reset();
      _pulseController.reset();
    } else if (widget.showResult && widget.isCorrect && !animate) {
      _cancelTimers();
      _correctRevealed = true;
      _showLeafBurst = false;
      _badgeFlipController.value = 1;
    }
  }

  void _cancelTimers() {
    _delayedRevealTimer?.cancel();
    _delayedRevealTimer = null;
  }

  @override
  void dispose() {
    _cancelTimers();
    _tapBounceController.dispose();
    _badgeFlipController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _handleTapDown() {
    if (widget.onTap == null) return;
    _tapFeedbackSent = true;
    widget.onTapFeedback?.call();
    if (_effectiveTapBounce(context)) {
      _tapBounceController.forward(from: 0);
    }
  }

  void _handleTap() {
    if (widget.onTap == null) return;
    if (!_tapFeedbackSent) {
      widget.onTapFeedback?.call();
      if (_effectiveTapBounce(context)) {
        _tapBounceController.forward(from: 0);
      }
    }
    _tapFeedbackSent = false;
    widget.onTap!.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);
    final animate = _effectiveAnimate(context);

    final showAsCorrect = widget.animateFeedback
        ? (widget.showResult && widget.isCorrect && _correctRevealed)
        : (widget.showResult && widget.isCorrect);
    final showAsWrong =
        widget.showResult && widget.isSelected && !widget.isCorrect;

    var edge = palette.tileBorder;
    var badgeColor = palette.badge;
    var badgeText = palette.ink;
    var textColor = palette.ink;
    var fill = theme.colorScheme.surface;
    Widget? trailing;

    if (showAsCorrect) {
      edge = palette.success;
      badgeColor = palette.success;
      badgeText = Colors.white;
      fill = palette.successSoft;
      if (!widget.animateFeedback) {
        trailing = Icon(Icons.check_rounded, color: palette.success, size: 22);
      }
    } else if (showAsWrong) {
      edge = palette.red;
      badgeColor = palette.red;
      badgeText = Colors.white;
      textColor = theme.brightness == Brightness.dark
          ? palette.ink
          : palette.deepRed;
      fill = palette.blush;
      trailing = Icon(Icons.close_rounded, color: palette.red, size: 22);
    } else if (widget.isSelected) {
      edge = palette.ink;
      badgeColor = palette.ink;
      badgeText = theme.colorScheme.surface;
    }

    final letter = String.fromCharCode(0x41 + widget.index);

    final badge = widget.animateFeedback
        ? _buildAnimatedBadge(
            theme: theme,
            letter: letter,
            badgeColor: badgeColor,
            badgeText: badgeText,
            showCheck: showAsCorrect,
            animate: animate,
          )
        : Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(9),
            ),
            child: ExcludeSemantics(
              child: Text(
                letter,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: badgeText,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          );

    final interceptTap =
        widget.animateFeedback ||
        widget.animateSelection ||
        widget.onTapFeedback != null;

    Widget tile = Semantics(
      selected: widget.isSelected,
      child: ChunkyPressable(
        color: fill,
        edgeColor: edge,
        borderColor: edge,
        onTapDown: interceptTap ? _handleTapDown : null,
        onTap: widget.onTap == null
            ? null
            : (interceptTap ? _handleTap : widget.onTap),
        child: Row(
          children: [
            badge,
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.label,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing],
          ],
        ),
      ),
    );

    if (!widget.animateFeedback) {
      if (_effectiveSelectionAnimate(context)) {
        return AnimatedBuilder(
          animation: _tapBounceController,
          builder: (context, child) {
            final scale = _tapBounceScale.value;
            if ((scale - 1.0).abs() < 0.0001) return child!;
            return Transform.scale(scale: scale, child: child);
          },
          child: tile,
        );
      }
      return tile;
    }

    // Rebond au toucher (0.97 -> 1.02 -> 1) + pulsation légère sur la bonne
    // réponse révélée après une erreur.
    if (animate) {
      tile = AnimatedBuilder(
        animation: Listenable.merge([_tapBounceController, _pulseController]),
        builder: (context, child) {
          final scale = _tapBounceScale.value * _pulseScale.value;
          if ((scale - 1.0).abs() < 0.0001) return child!;
          return Transform.scale(scale: scale, child: child);
        },
        child: tile,
      );

      // Tremblement horizontal sur mauvaise réponse : 3 oscillations, 350 ms,
      // amplitude 8 px.
      if (showAsWrong && _shakeTriggered) {
        tile = tile.animate().shakeX(hz: 8.6, amount: 8, duration: 350.ms);
      }

      // 6 petites feuilles d'érable rouges et vertes sur bonne réponse choisie.
      if (_showLeafBurst) {
        tile = Stack(
          clipBehavior: Clip.none,
          children: [
            tile,
            Positioned.fill(
              child: MapleLeafBurst(
                key: ValueKey('maple_burst_${widget.index}'),
                active: _showLeafBurst,
                animate: animate,
              ),
            ),
          ],
        );
      }
    }

    return tile;
  }

  Widget _buildAnimatedBadge({
    required ThemeData theme,
    required String letter,
    required Color badgeColor,
    required Color badgeText,
    required bool showCheck,
    required bool animate,
  }) {
    Widget letterChild() => ExcludeSemantics(
      child: Text(
        letter,
        style: theme.textTheme.labelLarge?.copyWith(
          color: badgeText,
          fontWeight: FontWeight.w800,
        ),
      ),
    );

    if (!showCheck) {
      return AnimatedContainer(
        duration: animate ? const Duration(milliseconds: 180) : Duration.zero,
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: badgeColor,
          borderRadius: BorderRadius.circular(9),
        ),
        child: letterChild(),
      );
    }

    if (!animate) {
      return Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: badgeColor,
          borderRadius: BorderRadius.circular(9),
        ),
        child: CustomPaint(
          size: const Size.square(18),
          painter: _AnimatedCheckmarkPainter(progress: 1.0, color: badgeText),
        ),
      );
    }

    return AnimatedBuilder(
      animation: _badgeFlipController,
      builder: (context, _) {
        final angle = _badgeRotation.value;
        final flipped = angle >= math.pi / 2;
        final matrix = Matrix4.identity()
          ..setEntry(3, 2, 0.002)
          ..rotateY(angle);

        return Transform(
          alignment: Alignment.center,
          transform: matrix,
          child: Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(9),
            ),
            child: flipped
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(math.pi),
                    child: CustomPaint(
                      size: const Size.square(18),
                      painter: _AnimatedCheckmarkPainter(
                        progress: _checkProgress.value,
                        color: badgeText,
                      ),
                    ),
                  )
                : letterChild(),
          ),
        );
      },
    );
  }
}

/// Dessine progressivement une coche blanche de [progress] 0.0 à 1.0.
class _AnimatedCheckmarkPainter extends CustomPainter {
  const _AnimatedCheckmarkPainter({
    required this.progress,
    required this.color,
  });

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final path = Path()
      ..moveTo(size.width * 0.18, size.height * 0.54)
      ..lineTo(size.width * 0.42, size.height * 0.78)
      ..lineTo(size.width * 0.84, size.height * 0.26);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final metrics = path.computeMetrics();
    for (final metric in metrics) {
      final extract = metric.extractPath(
        0,
        metric.length * progress.clamp(0, 1),
      );
      canvas.drawPath(extract, paint);
    }
  }

  @override
  bool shouldRepaint(_AnimatedCheckmarkPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
