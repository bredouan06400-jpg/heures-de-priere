import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../domain/learn_content.dart';

extension PostureL10n on Posture {
  String label(AppLocalizations l) => switch (this) {
    Posture.none || Posture.standing => l.postureStanding,
    Posture.takbir => l.postureTakbir,
    Posture.bowing => l.postureBowing,
    Posture.prostrating => l.postureProstrating,
    Posture.sitting => l.postureSitting,
    Posture.salam => l.postureSalam,
  };
}

/// Silhouette schématique d'une position de la prière.
///
/// Dessinée en code (aucune image à embarquer), sobre et sans visage, et
/// annoncée par les lecteurs d'écran.
class PosturePictogram extends StatelessWidget {
  const PosturePictogram({required this.posture, this.size = 120, super.key});

  final Posture posture;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      image: true,
      label: posture.label(AppLocalizations.of(context)),
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _PosturePainter(
            posture,
            figure: scheme.primary,
            ground: scheme.secondary,
          ),
        ),
      ),
    );
  }
}

class _PosturePainter extends CustomPainter {
  _PosturePainter(this.posture, {required this.figure, required this.ground});

  final Posture posture;
  final Color figure;
  final Color ground;

  @override
  void paint(Canvas canvas, Size size) {
    // Dessin dans un repère de 100 × 100.
    final s = size.shortestSide / 100;
    canvas.scale(s);
    final body = Paint()
      ..color = figure
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final head = Paint()..color = figure;
    final floor = Paint()
      ..color = ground
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(8, 95), const Offset(92, 95), floor);

    void path(List<Offset> points) {
      final p = Path()..moveTo(points.first.dx, points.first.dy);
      for (final o in points.skip(1)) {
        p.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(p, body);
    }

    switch (posture) {
      case Posture.none:
      case Posture.standing:
        canvas.drawCircle(const Offset(50, 14), 8, head);
        path(const [Offset(50, 24), Offset(50, 58)]);
        path(const [Offset(44, 92), Offset(50, 58), Offset(56, 92)]);
        // Mains posées sur la poitrine.
        path(const [Offset(50, 30), Offset(60, 42), Offset(48, 44)]);
      case Posture.takbir:
        canvas.drawCircle(const Offset(50, 14), 8, head);
        path(const [Offset(50, 24), Offset(50, 58)]);
        path(const [Offset(44, 92), Offset(50, 58), Offset(56, 92)]);
        // Mains levées à hauteur des oreilles.
        path(const [Offset(50, 30), Offset(38, 30), Offset(38, 14)]);
        path(const [Offset(50, 30), Offset(62, 30), Offset(62, 14)]);
      case Posture.bowing:
        canvas.drawCircle(const Offset(20, 56), 8, head);
        path(const [Offset(29, 56), Offset(64, 56)]);
        path(const [Offset(60, 92), Offset(64, 56), Offset(68, 92)]);
        // Mains sur les genoux.
        path(const [Offset(36, 56), Offset(58, 76)]);
      case Posture.prostrating:
        canvas.drawCircle(const Offset(22, 86), 8, head);
        path(const [Offset(30, 82), Offset(66, 64)]);
        path(const [Offset(66, 64), Offset(60, 92), Offset(88, 92)]);
        // Mains au sol, de part et d'autre de la tête.
        path(const [Offset(38, 78), Offset(34, 92)]);
      case Posture.sitting:
      case Posture.salam:
        final turned = posture == Posture.salam;
        canvas.drawCircle(Offset(turned ? 64 : 58, 40), 8, head);
        if (turned) {
          // Petits traits indiquant le mouvement de la tête.
          final hint = Paint()
            ..color = figure.withValues(alpha: 0.5)
            ..strokeWidth = 2
            ..strokeCap = StrokeCap.round;
          canvas
            ..drawLine(const Offset(76, 34), const Offset(84, 30), hint)
            ..drawLine(const Offset(77, 42), const Offset(86, 42), hint);
        }
        path(const [Offset(58, 50), Offset(62, 86)]);
        // Jambes repliées sous le corps.
        path(const [Offset(62, 86), Offset(36, 88), Offset(70, 92)]);
        // Mains sur les cuisses.
        path(const [Offset(59, 58), Offset(46, 80)]);
    }
  }

  @override
  bool shouldRepaint(_PosturePainter old) =>
      old.posture != posture || old.figure != figure || old.ground != ground;
}
