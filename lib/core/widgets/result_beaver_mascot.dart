import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'beaver_mascot.dart';
import 'beaver_porthole.dart';

/// Castor en hublot accompagné d'une grande bulle, affiché en haut des écrans
/// de fin d'entraînement et de résultat d'examen blanc.
///
/// Déclenche [BeaverController.win] en cas de réussite ou
/// [BeaverController.think] en cas d'échec lorsque [animate] est actif, et
/// reste statique sinon. La bulle apparaît depuis sa pointe, juste après.
class ResultBeaverMascot extends StatefulWidget {
  const ResultBeaverMascot({
    super.key,
    required this.isVictory,
    required this.animate,
    required this.title,
    required this.message,
    this.size,
    this.semanticLabel,
    this.bubbleKey,
    @visibleForTesting this.controller,
  });

  final bool isVictory;
  final bool animate;

  /// Titre de la bulle (ex. « Sans faute ! »).
  final String title;

  /// Texte de la bulle, personnalisé selon le résultat.
  final String message;

  /// Diamètre du hublot ; 84 px par défaut, 68 px sur écran étroit.
  final double? size;
  final String? semanticLabel;
  final Key? bubbleKey;

  @visibleForTesting
  final BeaverController? controller;

  @override
  State<ResultBeaverMascot> createState() => _ResultBeaverMascotState();
}

class _ResultBeaverMascotState extends State<ResultBeaverMascot> {
  BeaverController? _ownedController;

  BeaverController get _controller =>
      widget.controller ?? (_ownedController ??= BeaverController());

  @override
  void initState() {
    super.initState();
    _triggerOutcomeIfAnimated();
  }

  @override
  void didUpdateWidget(covariant ResultBeaverMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      if (widget.controller != null) {
        _ownedController?.dispose();
        _ownedController = null;
      } else {
        _ownedController ??= BeaverController();
      }
      _triggerOutcomeIfAnimated();
      return;
    }

    if (oldWidget.isVictory != widget.isVictory ||
        (!oldWidget.animate && widget.animate)) {
      _triggerOutcomeIfAnimated();
    }
  }

  void _triggerOutcomeIfAnimated() {
    if (!widget.animate) return;
    if (widget.isVictory) {
      _controller.win();
    } else {
      _controller.think();
    }
  }

  @override
  void dispose() {
    _ownedController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final size = widget.size ?? (mediaQuery.size.width < 360 ? 68.0 : 84.0);

    return MediaQuery(
      data: mediaQuery.copyWith(disableAnimations: !widget.animate),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          BeaverPorthole(
            controller: _controller,
            size: size,
            semanticLabel: widget.semanticLabel ?? '',
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _ResultBubble(
              key: widget.bubbleKey,
              title: widget.title,
              message: widget.message,
              animate: widget.animate,
            ),
          ),
        ],
      ),
    );
  }
}

/// Grande bulle blanche avec une pointe tournée vers le castor.
class _ResultBubble extends StatelessWidget {
  const _ResultBubble({
    super.key,
    required this.title,
    required this.message,
    required this.animate,
  });

  final String title;
  final String message;
  final bool animate;

  static const double _tailWidth = 12;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);
    const fill = Colors.white;
    // La bulle reste blanche en mode sombre : encre claire illisible, on
    // force donc l'encre du thème clair.
    final ink = ErablePalette.light.ink;

    final bubble = Semantics(
      container: true,
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CustomPaint(
            size: const Size(_tailWidth, 20),
            painter: _ResultTailPainter(fill),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: palette.deepRed.withValues(alpha: 0.45),
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: ink,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: ink.withValues(alpha: 0.82),
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    if (!animate) return bubble;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 520),
      curve: const Interval(0.35, 1, curve: Curves.easeOutBack),
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.scale(
          scale: 0.6 + 0.4 * t,
          alignment: AlignmentDirectional.centerStart,
          child: child,
        ),
      ),
      child: bubble,
    );
  }
}

class _ResultTailPainter extends CustomPainter {
  const _ResultTailPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width + 1, 0)
      ..quadraticBezierTo(size.width * 0.4, size.height * 0.45, 0, size.height)
      ..quadraticBezierTo(
        size.width * 0.6,
        size.height * 0.85,
        size.width + 1,
        size.height,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _ResultTailPainter oldDelegate) =>
      oldDelegate.color != color;
}
