import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../design/arene_colors.dart';
import '../design/tokens.dart';

class BadgeEarnedOverlay extends StatefulWidget {
  const BadgeEarnedOverlay({
    super.key,
    required this.image,
    required this.name,
    this.onClose,
    this.duration = const Duration(milliseconds: 1400),
  });

  final String image;
  final String name;
  final VoidCallback? onClose;
  final Duration duration;

  @override
  State<BadgeEarnedOverlay> createState() => _BadgeEarnedOverlayState();
}

class _BadgeEarnedOverlayState extends State<BadgeEarnedOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  Timer? _closeTimer;
  var _closeRequested = false;

  @override
  void initState() {
    super.initState();
    unawaited(HapticFeedback.mediumImpact());
    _controller.forward();
    _closeTimer = Timer(const Duration(seconds: 2), _close);
  }

  @override
  void dispose() {
    _closeTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _close() {
    if (_closeRequested) return;
    _closeRequested = true;
    if (widget.onClose != null) {
      widget.onClose!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion && _controller.value != 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _controller.value = 1;
      });
    }
    return Scaffold(
      backgroundColor: AreneColors.abyss,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _close,
        child: SafeArea(
          child: Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final progress = reduceMotion ? 1.0 : _controller.value;
                final badgeProgress = Curves.easeOutBack.transform(
                  (progress / .22).clamp(0, 1),
                );
                final badgeOpacity = Curves.easeOut.transform(
                  (progress / .18).clamp(0, 1),
                );
                final textVisible = progress >= .25;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Opacity(
                      opacity: badgeOpacity,
                      child: Transform.scale(
                        scale: badgeProgress,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 220,
                              height: 220,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    AreneColors.gold.withValues(alpha: .38),
                                    AreneColors.gold.withValues(alpha: 0),
                                  ],
                                ),
                              ),
                            ),
                            Image.asset(
                              widget.image,
                              width: 160,
                              height: 160,
                              fit: BoxFit.contain,
                              cacheWidth:
                                  (160 * MediaQuery.devicePixelRatioOf(context))
                                      .round(),
                              cacheHeight:
                                  (160 * MediaQuery.devicePixelRatioOf(context))
                                      .round(),
                              semanticLabel: widget.name,
                            ),
                            if (!reduceMotion)
                              Positioned.fill(
                                child: ClipOval(
                                  child: Align(
                                    alignment: Alignment(-1 + progress * 2, 0),
                                    child: Container(
                                      width: 38,
                                      height: 200,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            AreneColors.gold.withValues(
                                              alpha: 0,
                                            ),
                                            AreneColors.gold.withValues(
                                              alpha: .68,
                                            ),
                                            AreneColors.gold.withValues(
                                              alpha: 0,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (textVisible) ...[
                      const SizedBox(height: AreneTokens.space16),
                      Text(
                        '+1 badge',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: AreneColors.gold,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: AreneTokens.space8),
                      Text(
                        widget.name,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(color: AreneColors.ivory),
                      ),
                    ],
                    const SizedBox(height: AreneTokens.space32),
                    Text(
                      'Touche pour continuer',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: AreneColors.muted),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
