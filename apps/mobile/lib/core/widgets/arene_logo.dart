import 'package:flutter/material.dart';

import '../design/arene_colors.dart';
import '../design/arene_images.dart';
import '../design/tokens.dart';

class AreneLogo extends StatelessWidget {
  const AreneLogo({
    super.key,
    this.size = AreneTokens.logoSize,
    this.glow = false,
  });

  final double size;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final crownHeight = size * .45;
    final isLight = Theme.of(context).brightness == Brightness.light;
    return Semantics(
      label: 'Arène',
      child: ExcludeSemantics(
        child: SizedBox(
          height: size + crownHeight,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (glow)
                Positioned(
                  left: size * .4,
                  top: size * .04,
                  width: size * .8,
                  height: size * .8,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          AreneColors.action.withValues(alpha: .32),
                          AreneColors.action.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              if (isLight)
                ColorFiltered(
                  colorFilter: const ColorFilter.matrix(_logoLightMatrix),
                  child: Image.asset(
                    AreneImages.logo,
                    height: size + crownHeight,
                    fit: BoxFit.contain,
                  ),
                )
              else
                Image.asset(
                  AreneImages.logo,
                  height: size + crownHeight,
                  fit: BoxFit.contain,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

const _logoLightMatrix = <double>[
  0.8888,
  -1.716,
  -0.0246528,
  0,
  0.8518528 * 255,
  -0.5112,
  -0.316,
  -0.0246528,
  0,
  0.8518528 * 255,
  -0.5112,
  -1.716,
  1.1737472,
  0,
  1.0534528 * 255,
  0,
  0,
  0,
  1,
  0,
];
