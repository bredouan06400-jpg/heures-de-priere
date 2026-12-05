import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../shared/l10n_extensions.dart';

/// Explique comment calibrer la boussole (mouvement en 8, objets métalliques).
Future<void> showCalibrationSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) {
        final l = ctx.l10n;
        final theme = Theme.of(ctx);
        final steps = [
          (Icons.all_inclusive, l.calibrationStep1),
          (Icons.do_not_touch_outlined, l.calibrationStep2),
          (Icons.phone_android, l.calibrationStep3),
          (Icons.crop_landscape, l.calibrationStep4),
        ];
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.calibrationTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const SizedBox(height: 120, child: _FigureEightAnimation()),
                for (final (icon, text) in steps)
                  ListTile(
                    leading: Icon(icon, color: theme.colorScheme.primary),
                    title: Text(text),
                  ),
              ],
            ),
          ),
        );
      },
    );

/// Animation d'un téléphone qui décrit un « 8 » (lemniscate).
class _FigureEightAnimation extends StatefulWidget {
  const _FigureEightAnimation();

  @override
  State<_FigureEightAnimation> createState() => _FigureEightAnimationState();
}

class _FigureEightAnimationState extends State<_FigureEightAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );

  @override
  void initState() {
    super.initState();
    // Respecte le réglage « réduire les animations ».
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.of(context).disableAnimations) {
        _controller.value = 0.125;
      } else {
        _controller.repeat();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _EightPainter(_controller.value, color),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _EightPainter extends CustomPainter {
  _EightPainter(this.t, this.color);

  final double t;
  final Color color;

  Offset _point(double u, Size size) {
    // Lemniscate de Bernoulli paramétrée.
    final a = size.width * 0.3;
    final s = math.sin(u), c = math.cos(u);
    final d = 1 + s * s;
    return size.center(Offset(a * c / d, a * s * c / d * 1.4));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    for (var i = 0; i <= 100; i++) {
      final p = _point(i / 100 * 2 * math.pi, size);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color.withValues(alpha: 0.35),
    );
    final p = _point(t * 2 * math.pi, size);
    final phone = RRect.fromRectAndRadius(
      Rect.fromCenter(center: p, width: 18, height: 32),
      const Radius.circular(4),
    );
    canvas.drawRRect(phone, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_EightPainter old) => old.t != t || old.color != color;
}
