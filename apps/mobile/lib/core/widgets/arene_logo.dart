import 'package:flutter/material.dart';

import '../design/arene_colors.dart';
import '../design/arene_text.dart';
import '../design/tokens.dart';

class AreneLogo extends StatelessWidget {
  const AreneLogo({super.key, this.size = AreneTokens.logoSize});

  final double size;

  @override
  Widget build(BuildContext context) {
    final crownHeight = size * .45;
    final crownWidth = crownHeight * 1.25;
    return Semantics(
      label: 'Arène',
      child: ExcludeSemantics(
        child: SizedBox(
          height: size + crownHeight,
          child: Align(
            alignment: Alignment.bottomLeft,
            widthFactor: 1,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Text(
                  'ARÈNE',
                  style: AreneText.logo(size)
                      .copyWith(color: AreneColors.ivory),
                ),
                Positioned(
                  left: size * .08,
                  top: -crownHeight,
                  child: CustomPaint(
                    size: Size(crownWidth, crownHeight),
                    painter: const _LogoCrownPainter(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LogoCrownPainter extends CustomPainter {
  const _LogoCrownPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height * .2)
      ..lineTo(size.width * .25, size.height * .48)
      ..lineTo(size.width * .5, 0)
      ..lineTo(size.width * .75, size.height * .48)
      ..lineTo(size.width, size.height * .2)
      ..lineTo(size.width * .87, size.height)
      ..lineTo(size.width * .13, size.height)
      ..close();
    final glow = Paint()
      ..color = AreneColors.action.withValues(alpha: .55)
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        AreneTokens.space4,
      );
    canvas.drawPath(path, glow);
    canvas.drawPath(path, Paint()..color = AreneColors.action);
  }

  @override
  bool shouldRepaint(_LogoCrownPainter oldDelegate) => false;
}
