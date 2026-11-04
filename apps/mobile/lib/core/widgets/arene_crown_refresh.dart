import 'package:flutter/material.dart';

import '../design/arene_colors.dart';

class AreneCrownRefresh extends StatefulWidget {
  const AreneCrownRefresh({super.key, this.compact = false});

  final bool compact;

  @override
  State<AreneCrownRefresh> createState() => _AreneCrownRefreshState();
}

class _AreneCrownRefreshState extends State<AreneCrownRefresh>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulse = Tween<double>(
      begin: 0.82,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.compact ? 28.0 : 42.0;
    return Semantics(
      label: 'Actualisation de l’accueil',
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) =>
            Transform.scale(scale: _pulse.value, child: child),
        child: SizedBox.square(
          dimension: size,
          child: CustomPaint(painter: _AreneCrownPainter(AreneColors.action)),
        ),
      ),
    );
  }
}

class _AreneCrownPainter extends CustomPainter {
  const _AreneCrownPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final width = size.width;
    final height = size.height;
    final path = Path()
      ..moveTo(width * 0.08, height * 0.62)
      ..lineTo(width * 0.08, height * 0.28)
      ..lineTo(width * 0.34, height * 0.48)
      ..lineTo(width * 0.50, height * 0.16)
      ..lineTo(width * 0.66, height * 0.48)
      ..lineTo(width * 0.92, height * 0.28)
      ..lineTo(width * 0.92, height * 0.62)
      ..close();
    canvas.drawPath(path, paint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(width * 0.08, height * 0.64, width * 0.84, height * 0.18),
        Radius.circular(height * 0.08),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _AreneCrownPainter oldDelegate) =>
      oldDelegate.color != color;
}
