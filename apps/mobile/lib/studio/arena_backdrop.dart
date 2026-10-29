import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// La scène de l'arène derrière le créateur : faisceaux aux couleurs du camp, sol lumineux,
/// lumières des téléphones du public. Dessinée par Flutter, sans 3D (D-024).
class ArenaBackdrop extends StatefulWidget {
  const ArenaBackdrop({super.key, required this.camp});

  final Color camp;

  @override
  State<ArenaBackdrop> createState() => _ArenaBackdropState();
}

class _ArenaBackdropState extends State<ArenaBackdrop> with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(vsync: this, duration: const Duration(seconds: 60))..repeat();

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BackdropPainter(_clock, widget.camp),
      child: const SizedBox.expand(),
    );
  }
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter(this.clock, this.camp) : super(repaint: clock);

  final Animation<double> clock;
  final Color camp;

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value * 60;
    final w = size.width, h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -.2),
          radius: 1.1,
          colors: [Color.lerp(AreneColors.surface, camp, .25)!, AreneColors.night, const Color(0xFF07080D)],
          stops: const [0, .55, 1],
        ).createShader(Offset.zero & size),
    );

    // Faisceaux : deux à la couleur du camp, un ivoire au centre.
    final beam = Paint()..blendMode = BlendMode.plus;
    for (var i = 0; i < 3; i++) {
      final color = i == 1 ? AreneColors.ivory : camp;
      final angle = math.sin(t * .45 + i * 1.9) * .32;
      canvas.save();
      canvas.translate(w * (.2 + .3 * i), -h * .03);
      canvas.rotate(angle);
      beam.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withValues(alpha: i == 1 ? .22 : .32), color.withValues(alpha: 0)],
      ).createShader(Rect.fromLTWH(-w * .2, 0, w * .4, h));
      canvas.drawPath(
        Path()
          ..moveTo(-w * .015, 0)
          ..lineTo(w * .015, 0)
          ..lineTo(w * .17, h * 1.05)
          ..lineTo(-w * .17, h * 1.05)
          ..close(),
        beam,
      );
      canvas.restore();
    }

    // Projecteur au-dessus de la personne et sol de la scène.
    canvas.drawCircle(
      Offset(w / 2, h * .22),
      w * .6,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = RadialGradient(colors: [AreneColors.ivory.withValues(alpha: .12), AreneColors.ivory.withValues(alpha: 0)])
            .createShader(Rect.fromCircle(center: Offset(w / 2, h * .22), radius: w * .6)),
    );
    final floor = Rect.fromCenter(center: Offset(w / 2, h * .9), width: w * 1.3, height: h * .2);
    canvas.drawOval(
      floor,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = RadialGradient(colors: [camp.withValues(alpha: .45), camp.withValues(alpha: 0)]).createShader(floor),
    );

    // Le public : une lumière par téléphone, orange à gauche, bleu à droite.
    final dot = Paint()..blendMode = BlendMode.plus;
    for (var i = 0; i < 90; i++) {
      final x = (i * 37 % 100) / 100 * w;
      final y = h * (.84 + (i * 13 % 16) / 100);
      final glow = .45 + .55 * math.sin(t * (1.5 + i % 5) + i);
      dot.color = (x < w / 2 ? AreneColors.campA : AreneColors.campB).withValues(alpha: .35 + .45 * glow);
      canvas.drawCircle(Offset(x, y), 1.6 + glow, dot);
    }
  }

  @override
  bool shouldRepaint(_BackdropPainter old) => old.camp != camp;
}
