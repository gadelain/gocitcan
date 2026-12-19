import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Max width of page content on tablets and the web.
const double kErableMaxContentWidth = 560;

/// Thick, tactile surface with a solid "edge" under it that sinks when
/// pressed. Used for answer tiles and the main call-to-action buttons.
///
/// Built on [InkWell] so it stays focusable and keyboard-activatable.
class ChunkyPressable extends StatefulWidget {
  const ChunkyPressable({
    super.key,
    required this.child,
    required this.onTap,
    required this.color,
    required this.edgeColor,
    this.borderColor,
    this.borderRadius = 16,
    this.depth = 4,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    this.semanticLabel,
    this.onTapDown,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final Color edgeColor;
  final Color? borderColor;
  final double borderRadius;
  final double depth;
  final EdgeInsetsGeometry padding;
  final String? semanticLabel;
  final VoidCallback? onTapDown;

  @override
  State<ChunkyPressable> createState() => _ChunkyPressableState();
}

class _ChunkyPressableState extends State<ChunkyPressable> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final radius = BorderRadius.circular(widget.borderRadius);
    final sink = _pressed ? widget.depth : 0.0;

    return Padding(
      // Reserve room for the edge so the layout never jumps when pressed.
      padding: EdgeInsets.only(bottom: widget.depth),
      child: AnimatedContainer(
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 70),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, sink, 0),
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: widget.edgeColor,
              offset: Offset(0, widget.depth - sink),
            ),
          ],
        ),
        child: Material(
          color: widget.color,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: widget.borderColor == null
                ? BorderSide.none
                : BorderSide(color: widget.borderColor!, width: 2),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onTapDown: widget.onTap == null || widget.onTapDown == null
                ? null
                : (_) => widget.onTapDown!(),
            onHighlightChanged: (v) {
              if (widget.onTap != null) setState(() => _pressed = v);
            },
            child: Padding(padding: widget.padding, child: widget.child),
          ),
        ),
      ),
    );
  }
}

/// Maple-leaf gauge that fills from the bottom with [value] (0..1).
///
/// The fill animates once when first shown (skipped with reduced motion).
class MapleLeafGauge extends StatelessWidget {
  const MapleLeafGauge({
    super.key,
    required this.value,
    this.size = 150,
    this.color = Colors.white,
    this.animate = true,
  });

  final double value;
  final double size;
  final Color color;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        !animate || (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    final target = value.clamp(0.0, 1.0);
    return Semantics(
      label: '${(target * 100).round()} %',
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: reduceMotion ? target : 0, end: target),
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 1100),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => CustomPaint(
          size: Size.square(size),
          painter: _MapleLeafPainter(fill: v, color: color),
        ),
      ),
    );
  }
}

/// Stylised Canadian flag maple leaf polygon in a 100×100 coordinate space.
const List<Offset> kMapleLeafPolygon = [
  Offset(50, 4),
  Offset(58, 19),
  Offset(66, 16),
  Offset(62, 40),
  Offset(76, 26),
  Offset(79, 34),
  Offset(93, 31),
  Offset(88, 45),
  Offset(95, 49),
  Offset(72, 66),
  Offset(75, 75),
  Offset(53, 71),
  Offset(53, 94),
  Offset(47, 94),
  Offset(47, 71),
  Offset(25, 75),
  Offset(28, 66),
  Offset(5, 49),
  Offset(12, 45),
  Offset(7, 31),
  Offset(21, 34),
  Offset(24, 26),
  Offset(38, 40),
  Offset(34, 16),
  Offset(42, 19),
];

/// Builds a closed maple leaf [Path] fitted inside a square of side [size].
Path buildMapleLeafPath(double size) {
  final s = size / 100;
  return Path()..addPolygon([for (final p in kMapleLeafPolygon) p * s], true);
}

class _MapleLeafPainter extends CustomPainter {
  _MapleLeafPainter({required this.fill, required this.color});

  final double fill;
  final Color color;

  static const double _top = 4;
  static const double _bottom = 94;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 100;
    final path = buildMapleLeafPath(size.shortestSide);

    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.22));

    final fillTop = (_bottom - (_bottom - _top) * fill) * s;
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(0, fillTop, size.width, size.height));
    canvas.drawPath(path, Paint()..color = color);
    canvas.restore();

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5 * s
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_MapleLeafPainter old) =>
      old.fill != fill || old.color != color;
}

/// Thick rounded progress bar used across the "Feuille d'érable" screens.
class ChunkyProgressBar extends StatelessWidget {
  const ChunkyProgressBar({
    super.key,
    required this.value,
    required this.color,
    required this.trackColor,
    this.height = 8,
  });

  final double value;
  final Color color;
  final Color trackColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: trackColor),
            FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: value.clamp(0.0, 1.0),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(height),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Thick rounded progress bar with a spring advance and a single passing shine
/// sweep each time [value] increases.
class SpringChunkyProgressBar extends StatefulWidget {
  const SpringChunkyProgressBar({
    super.key,
    required this.value,
    required this.color,
    required this.trackColor,
    this.height = 14,
    this.animate = true,
  });

  final double value;
  final Color color;
  final Color trackColor;
  final double height;
  final bool animate;

  @override
  State<SpringChunkyProgressBar> createState() =>
      _SpringChunkyProgressBarState();
}

class _SpringChunkyProgressBarState extends State<SpringChunkyProgressBar>
    with TickerProviderStateMixin {
  late final AnimationController _fillController;
  late final AnimationController _shineController;
  late double _fromValue;
  late double _toValue;

  bool _shouldAnimate(BuildContext context) =>
      widget.animate &&
      !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);

  @override
  void initState() {
    super.initState();
    _fromValue = widget.value.clamp(0.0, 1.0);
    _toValue = _fromValue;
    _fillController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
      value: 1,
    );
    _shineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  @override
  void didUpdateWidget(covariant SpringChunkyProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.value.clamp(0.0, 1.0);
    if ((next - _toValue).abs() > 0.0001) {
      final previous = _currentValue();
      final increased = next > _toValue;
      _fromValue = previous;
      _toValue = next;

      if (_shouldAnimate(context)) {
        _fillController.forward(from: 0);
        if (increased) {
          _shineController.forward(from: 0);
        }
      } else {
        _fillController.value = 1;
        _shineController.value = 0;
      }
    }
  }

  double _currentValue() {
    final t = Curves.easeOutBack.transform(_fillController.value);
    return (_fromValue + (_toValue - _fromValue) * t).clamp(0.0, 1.0);
  }

  @override
  void dispose() {
    _fillController.dispose();
    _shineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final animate = _shouldAnimate(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.height),
      child: SizedBox(
        height: widget.height,
        child: AnimatedBuilder(
          animation: Listenable.merge([_fillController, _shineController]),
          builder: (context, _) {
            final widthFactor = animate ? _currentValue() : _toValue;
            final showShine = animate && _shineController.isAnimating;
            final shineT = _shineController.value;

            return Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: widget.trackColor),
                FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: widthFactor,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(widget.height),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ColoredBox(color: widget.color),
                        // Reflet supérieur discret façon barre brillante.
                        Positioned(
                          left: 6,
                          right: 6,
                          top: 2.5,
                          height: (widget.height * 0.24).clamp(2.0, 4.0),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.24),
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        ),
                        if (showShine)
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final w = constraints.maxWidth;
                              if (w <= 0) return const SizedBox.shrink();
                              final bandWidth = (w * 0.45).clamp(24.0, 88.0);
                              final dx =
                                  -bandWidth + (w + bandWidth * 2) * shineT;
                              return Transform.translate(
                                offset: Offset(dx, 0),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Container(
                                    width: bandWidth,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.white.withValues(alpha: 0),
                                          Colors.white.withValues(alpha: 0.52),
                                          Colors.white.withValues(alpha: 0),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Centers [child] and caps its width on large screens.
class ErableConstrained extends StatelessWidget {
  const ErableConstrained({
    super.key,
    required this.child,
    this.maxWidth = kErableMaxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    // heightFactor keeps it from stretching vertically (e.g. in a
    // bottomNavigationBar).
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Flat red app bar that blends into an [ErableHeroPanel] below it.
PreferredSizeWidget erableRedAppBar(
  BuildContext context, {
  Widget? title,
  Widget? leading,
  bool automaticallyImplyLeading = true,
  List<Widget>? actions,

  /// Rounds the bottom edge when no [ErableHeroPanel] follows the bar.
  bool rounded = false,
}) {
  final palette = ErablePalette.of(context);
  return AppBar(
    shape: rounded
        ? const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
          )
        : null,
    backgroundColor: palette.red,
    foregroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    leading: leading,
    automaticallyImplyLeading: automaticallyImplyLeading,
    actions: actions,
    titleTextStyle: Theme.of(context).textTheme.titleLarge
        ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
    title: title,
  );
}

/// Red header block with a rounded bottom edge, placed under
/// [erableRedAppBar].
class ErableHeroPanel extends StatelessWidget {
  const ErableHeroPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 4, 20, 24),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final palette = ErablePalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.red,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(34)),
      ),
      child: ErableConstrained(
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Small translucent chip used on the red hero.
class ErableHeroChip extends StatelessWidget {
  const ErableHeroChip({
    super.key,
    required this.icon,
    required this.label,
    this.value,
  });

  final IconData icon;
  final String label;

  /// Optional bold value shown after [label].
  final String? value;

  @override
  Widget build(BuildContext context) {
    final palette = ErablePalette.of(context);
    final style = Theme.of(context).textTheme.labelMedium
        ?.copyWith(color: Colors.white, fontWeight: FontWeight.w600);
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 10, 4),
      decoration: BoxDecoration(
        color: palette.deepRed.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: Colors.white),
          const SizedBox(width: 5),
          Flexible(
            child: Text(label, overflow: TextOverflow.ellipsis, style: style),
          ),
          if (value != null) ...[
            const SizedBox(width: 6),
            Text(
              value!,
              style: style?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Rounded status label (verdicts, pass/fail badges).
class ErableStatusPill extends StatelessWidget {
  const ErableStatusPill({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(icon == null ? 12 : 8, 5, 12, 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: foreground),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: foreground, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bordered white surface used for grouped content.
class ErableTile extends StatelessWidget {
  const ErableTile({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = ErablePalette.of(context);
    // A Material (not a decorated box) so list tiles inside keep their ink.
    return Material(
      color: color ?? Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: palette.tileBorder, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Section heading in the heavy display weight.
class ErableSectionTitle extends StatelessWidget {
  const ErableSectionTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(title, style: Theme.of(context).textTheme.titleLarge);
  }
}

/// Adds a solid "3D" edge under a regular filled button.
class ChunkyEdge extends StatelessWidget {
  const ChunkyEdge({
    super.key,
    required this.enabled,
    required this.child,
    this.radius = 16,
    this.edgeColor,
  });

  final bool enabled;
  final Widget child;
  final double radius;
  final Color? edgeColor;

  @override
  Widget build(BuildContext context) {
    final palette = ErablePalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: edgeColor ?? palette.deepRed,
                  offset: const Offset(0, 5),
                ),
              ]
            : const [],
      ),
      child: child,
    );
  }
}
