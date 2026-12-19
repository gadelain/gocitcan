import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'beaver_mascot.dart';

/// Portrait rond du castor : le fond crème de l'animation Rive devient le fond
/// d'un avatar cerclé de blanc, zoomé sur la tête et le buste.
class BeaverPorthole extends StatelessWidget {
  const BeaverPorthole({
    super.key,
    required this.controller,
    required this.size,
    required this.semanticLabel,
  });

  final BeaverController controller;
  final double size;
  final String semanticLabel;

  /// Facteur de zoom et point visé (fraction du cadre du castor) ramené au
  /// centre du hublot.
  static const double _zoom = 1.9;
  static const Offset _focus = Offset(0.47, 0.56);

  @override
  Widget build(BuildContext context) {
    final palette = ErablePalette.of(context);

    return Container(
      width: size + 6,
      height: size + 6,
      decoration: BoxDecoration(
        color: BeaverMascot.canvasColor,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [BoxShadow(color: palette.deepRed, spreadRadius: 2)],
      ),
      child: ClipOval(
        child: Transform.scale(
          scale: _zoom,
          child: Transform.translate(
            offset: Offset((0.5 - _focus.dx) * size, (0.5 - _focus.dy) * size),
            child: BeaverMascot(
              controller: controller,
              size: size,
              semanticLabel: semanticLabel,
              borderRadius: BorderRadius.zero,
            ),
          ),
        ),
      ),
    );
  }
}
