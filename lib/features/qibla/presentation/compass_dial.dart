import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/utils/geo_math.dart';

/// Cadran de boussole.
///
/// Le cadran tourne pour que son « N » indique le nord géographique ; la
/// Kaaba est placée sur le cadran à l'angle de la Qibla. Le repère fixe en
/// haut représente la direction vers laquelle pointe le téléphone.
class CompassDial extends StatelessWidget {
  const CompassDial({
    required this.heading,
    required this.qiblaBearing,
    required this.aligned,
    required this.cardinals,
    required this.semanticLabel,
    super.key,
  });

  /// Cap géographique de l'appareil (degrés).
  final double heading;
  final double qiblaBearing;
  final bool aligned;

  /// Libellés N, E, S, O dans la langue de l'interface.
  final List<String> cardinals;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: semanticLabel,
      image: true,
      child: AspectRatio(
        aspectRatio: 1,
        child: CustomPaint(
          painter: _DialPainter(
            heading: heading,
            qiblaBearing: qiblaBearing,
            aligned: aligned,
            cardinals: cardinals,
            ring: scheme.onSurface,
            muted: scheme.onSurfaceVariant,
            north: scheme.error,
            accent: aligned ? AppColors.aligned : scheme.secondary,
            textDirection: Directionality.of(context),
          ),
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.heading,
    required this.qiblaBearing,
    required this.aligned,
    required this.cardinals,
    required this.ring,
    required this.muted,
    required this.north,
    required this.accent,
    required this.textDirection,
  });

  final double heading;
  final double qiblaBearing;
  final bool aligned;
  final List<String> cardinals;
  final Color ring;
  final Color muted;
  final Color north;
  final Color accent;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 * 0.86;

    // Halo vert quand le téléphone est aligné sur la Qibla.
    if (aligned) {
      canvas.drawCircle(
        c,
        r * 1.1,
        Paint()..color = accent.withValues(alpha: 0.18),
      );
    }

    // --- Partie mobile : tourne de -cap pour garder le nord au nord ---
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-degToRad(heading));

    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = ring.withValues(alpha: 0.6),
    );

    // Graduations : tous les 5°, plus longues tous les 30°.
    for (var deg = 0; deg < 360; deg += 5) {
      final major = deg % 30 == 0;
      final a = degToRad(deg.toDouble());
      final outer = Offset(math.sin(a) * r, -math.cos(a) * r);
      final inner = Offset(
        math.sin(a) * (r - (major ? 14 : 7)),
        -math.cos(a) * (r - (major ? 14 : 7)),
      );
      canvas.drawLine(
        inner,
        outer,
        Paint()
          ..color = major ? ring : muted.withValues(alpha: 0.6)
          ..strokeWidth = major ? 2 : 1,
      );
    }

    // Points cardinaux.
    for (var i = 0; i < 4; i++) {
      final a = i * math.pi / 2;
      final pos = Offset(math.sin(a) * (r - 32), -math.cos(a) * (r - 32));
      _drawText(
        canvas,
        cardinals[i],
        pos,
        TextStyle(
          color: i == 0 ? north : ring,
          fontSize: r * 0.13,
          fontWeight: FontWeight.bold,
        ),
      );
    }

    // Graduations chiffrées tous les 30° (entre les points cardinaux).
    for (var deg = 30; deg < 360; deg += 30) {
      if (deg % 90 == 0) continue;
      final a = degToRad(deg.toDouble());
      final pos = Offset(math.sin(a) * (r - 30), -math.cos(a) * (r - 30));
      _drawText(
        canvas,
        '$deg',
        pos,
        TextStyle(color: muted, fontSize: r * 0.075),
      );
    }

    // Kaaba sur le cadran, à l'angle de la Qibla, reliée au centre.
    final qa = degToRad(qiblaBearing);
    final kaabaPos = Offset(math.sin(qa) * (r - 4), -math.cos(qa) * (r - 4));
    canvas.drawLine(
      Offset.zero,
      kaabaPos * 0.78,
      Paint()
        ..color = accent
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    _drawKaaba(canvas, kaabaPos, r * 0.16, -degToRad(heading));
    canvas.restore();

    // --- Partie fixe : repère du téléphone en haut et centre ---
    final marker = Path()
      ..moveTo(c.dx, c.dy - r - 14)
      ..lineTo(c.dx - 10, c.dy - r - 30)
      ..lineTo(c.dx + 10, c.dy - r - 30)
      ..close();
    canvas.drawPath(marker, Paint()..color = aligned ? accent : ring);
    canvas.drawCircle(c, 6, Paint()..color = ring);
  }

  /// Petite Kaaba stylisée (cube noir, bande dorée), toujours droite.
  void _drawKaaba(Canvas canvas, Offset center, double size, double counter) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-counter); // annule la rotation du cadran
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: size,
      height: size,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.inflate(3), const Radius.circular(4)),
      Paint()..color = accent,
    );
    canvas.drawRect(rect, Paint()..color = const Color(0xFF111111));
    canvas.drawRect(
      Rect.fromLTWH(rect.left, rect.top + size * 0.22, size, size * 0.14),
      Paint()..color = AppColors.gold,
    );
    canvas.restore();
  }

  void _drawText(Canvas canvas, String text, Offset center, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: textDirection,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.heading != heading ||
      old.qiblaBearing != qiblaBearing ||
      old.aligned != aligned ||
      old.accent != accent ||
      old.ring != ring;
}
