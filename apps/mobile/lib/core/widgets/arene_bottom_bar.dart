import 'package:flutter/material.dart';

import '../design/arene_palette.dart';
import '../design/arene_colors.dart';
import '../design/tokens.dart';

class AreneBottomBar extends StatelessWidget {
  const AreneBottomBar({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
    required this.onPublish,
    this.homeNewCount = 0,
  });

  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback onPublish;
  final int homeNewCount;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.bottomBar,
        border: Border(top: BorderSide(color: palette.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AreneTokens.bottomBarHeight,
          child: Row(
            children: [
              _Destination(
                label: 'Accueil',
                icon: Icons.home_outlined,
                selected: currentIndex == 0,
                badgeCount: homeNewCount,
                onTap: () => onDestinationSelected(0),
              ),
              _Destination(
                label: 'Duels',
                icon: Icons.sports_mma_outlined,
                customIcon: const _CrossedSwordsIcon(),
                selected: currentIndex == 1,
                onTap: () => onDestinationSelected(1),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AreneTokens.space8,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AreneColors.action,
                      boxShadow: [
                        BoxShadow(
                          color: AreneColors.action.withValues(alpha: .28),
                          blurRadius: AreneTokens.publishGlowBlur,
                        ),
                        BoxShadow(
                          color: AreneColors.action.withValues(alpha: .14),
                          blurRadius: AreneTokens.publishGlowBlur * 1.5,
                        ),
                      ],
                    ),
                    child: SizedBox.square(
                      dimension: AreneTokens.publishButtonSize,
                      child: Semantics(
                        button: true,
                        label: 'Publier',
                        child: IconButton(
                          tooltip: 'Publier',
                          onPressed: onPublish,
                          icon: const Icon(
                            Icons.add,
                            size: AreneTokens.iconSize,
                          ),
                          style: IconButton.styleFrom(
                            backgroundColor: AreneColors.action,
                            foregroundColor: palette.followButtonForeground,
                            fixedSize: const Size.square(
                              AreneTokens.publishButtonSize,
                            ),
                            shape: const CircleBorder(),
                            shadowColor: Colors.transparent,
                            elevation: 0,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              _Destination(
                label: 'Défis',
                icon: Icons.local_fire_department_outlined,
                selected: currentIndex == 2,
                onTap: () => onDestinationSelected(2),
              ),
              _Destination(
                label: 'Profil',
                icon: Icons.person_outline,
                selected: currentIndex == 3,
                onTap: () => onDestinationSelected(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Destination extends StatelessWidget {
  const _Destination({
    required this.label,
    required this.icon,
    this.customIcon,
    this.badgeCount = 0,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Widget? customIcon;
  final int badgeCount;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = selected ? palette.actionText : palette.secondaryText;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: badgeCount > 0
            ? '$label, $badgeCount nouvelles publications'
            : label,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: AreneTokens.bottomBarHeight,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    if (customIcon case final customIcon?)
                      IconTheme(
                        data: IconThemeData(
                          color: color,
                          size: AreneTokens.iconSize,
                        ),
                        child: customIcon,
                      )
                    else
                      Icon(icon, size: AreneTokens.iconSize, color: color),
                    if (badgeCount > 0)
                      Positioned(
                        top: -AreneTokens.space8,
                        right: -AreneTokens.space12,
                        child: Semantics(
                          label: '$badgeCount nouvelles publications',
                          child: Container(
                            constraints: const BoxConstraints(
                              minWidth: 18,
                              minHeight: 18,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AreneColors.action,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Text(
                              badgeCount > 9 ? '9+' : '$badgeCount',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: palette.campForeground,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: AreneTokens.space2),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CrossedSwordsIcon extends StatelessWidget {
  const _CrossedSwordsIcon();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size.square(AreneTokens.iconSize),
      painter: _CrossedSwordsPainter(
        IconTheme.of(context).color ?? context.palette.secondaryText,
      ),
    );
  }
}

class _CrossedSwordsPainter extends CustomPainter {
  const _CrossedSwordsPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final bladePaint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final hiltPaint = Paint()
      ..color = color
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    final firstBlade = Path()
      ..moveTo(size.width * .18, size.height * .8)
      ..lineTo(size.width * .78, size.height * .2);
    final secondBlade = Path()
      ..moveTo(size.width * .82, size.height * .8)
      ..lineTo(size.width * .22, size.height * .2);
    canvas.drawPath(firstBlade, bladePaint);
    canvas.drawPath(secondBlade, bladePaint);
    canvas.drawLine(
      Offset(size.width * .08, size.height * .7),
      Offset(size.width * .28, size.height * .9),
      hiltPaint,
    );
    canvas.drawLine(
      Offset(size.width * .72, size.height * .9),
      Offset(size.width * .92, size.height * .7),
      hiltPaint,
    );
    canvas.drawLine(
      Offset(size.width * .08, size.height * .9),
      Offset(size.width * .18, size.height * .8),
      hiltPaint,
    );
    canvas.drawLine(
      Offset(size.width * .92, size.height * .9),
      Offset(size.width * .82, size.height * .8),
      hiltPaint,
    );
  }

  @override
  bool shouldRepaint(_CrossedSwordsPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Main navigation at the top, like Facebook (founder's choice, 7 Nov. 2026):
/// one row of icons under the status bar, the active tab underlined in Arène
/// orange. Same destinations and counters as [AreneBottomBar], which stays for
/// the show screens whose mock-ups keep a bottom bar.
class AreneTopTabs extends StatelessWidget {
  const AreneTopTabs({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
    required this.onPublish,
    this.homeNewCount = 0,
  });

  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback onPublish;
  final int homeNewCount;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: palette.bottomBar,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: palette.line)),
        ),
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: 52,
            child: Row(
              children: [
                _TopTab(
                  label: 'Accueil',
                  icon: Icons.home_outlined,
                  selectedIcon: Icons.home,
                  selected: currentIndex == 0,
                  badgeCount: homeNewCount,
                  onTap: () => onDestinationSelected(0),
                ),
                _TopTab(
                  label: 'Duels',
                  customIcon: const _CrossedSwordsIcon(),
                  selected: currentIndex == 1,
                  onTap: () => onDestinationSelected(1),
                ),
                _TopTab(
                  label: 'Publier',
                  icon: Icons.add_circle,
                  selected: false,
                  accent: true,
                  onTap: onPublish,
                ),
                _TopTab(
                  label: 'Défis',
                  icon: Icons.local_fire_department_outlined,
                  selectedIcon: Icons.local_fire_department,
                  selected: currentIndex == 2,
                  onTap: () => onDestinationSelected(2),
                ),
                _TopTab(
                  label: 'Profil',
                  icon: Icons.person_outline,
                  selectedIcon: Icons.person,
                  selected: currentIndex == 3,
                  onTap: () => onDestinationSelected(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopTab extends StatelessWidget {
  const _TopTab({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.selectedIcon,
    this.customIcon,
    this.badgeCount = 0,
    this.accent = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final IconData? selectedIcon;
  final Widget? customIcon;
  final int badgeCount;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = accent || selected ? AreneColors.action : palette.icon;
    final glyph =
        customIcon ??
        Icon(
          selected ? (selectedIcon ?? icon) : icon,
          size: accent ? 30 : 26,
          color: color,
        );
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: badgeCount > 0
            ? '$label, $badgeCount nouvelles publications'
            : label,
        excludeSemantics: true,
        child: InkWell(
          key: ValueKey('onglet-$label'),
          onTap: onTap,
          child: Stack(
            alignment: Alignment.center,
            children: [
              IconTheme(
                data: IconThemeData(color: color),
                child: Tooltip(message: label, child: glyph),
              ),
              if (badgeCount > 0)
                Positioned(
                  top: 6,
                  right: 18,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: AreneColors.error,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      badgeCount > 9 ? '9+' : '$badgeCount',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AreneColors.ivory,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 0,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 3,
                  decoration: BoxDecoration(
                    color: selected ? AreneColors.action : Colors.transparent,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(3),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
