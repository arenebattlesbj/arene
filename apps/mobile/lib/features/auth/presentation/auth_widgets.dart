import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/arene_colors.dart';
import '../../../core/design/arene_images.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/arene_logo.dart';

class AuthBackground extends StatelessWidget {
  const AuthBackground({super.key, required this.child, this.launch = false});

  final Widget child;
  final bool launch;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (launch)
          Image.asset(
            AreneImages.fonds.lancement,
            fit: BoxFit.cover,
            alignment: Alignment.center,
          )
        else
          const ColoredBox(color: AreneColors.abyss),
        if (launch) ...[
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.sizeOf(context).height * .68,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, .45),
                  radius: .72,
                  colors: [
                    AreneColors.abyss.withValues(alpha: .78),
                    AreneColors.abyss.withValues(alpha: 0),
                  ],
                  stops: const [0, 1],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: MediaQuery.sizeOf(context).height * .4,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AreneColors.abyss.withValues(alpha: 0),
                    AreneColors.abyss.withValues(alpha: .94),
                  ],
                ),
              ),
            ),
          ),
        ] else
          const ColoredBox(color: AreneColors.abyss),
        SafeArea(child: child),
      ],
    );
  }
}

class AuthLogoHeader extends StatelessWidget {
  const AuthLogoHeader({
    super.key,
    this.title,
    this.logoSize = AreneTokens.space32,
    this.logoGlow = false,
  });

  final String? title;
  final double logoSize;
  final bool logoGlow;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: double.infinity,
          child: Center(
            child: SizedBox(
              width: logoSize * 3.5,
              child: AreneLogo(size: logoSize, glow: logoGlow),
            ),
          ),
        ),
        if (title case final title?)
          Padding(
            padding: const EdgeInsets.only(top: AreneTokens.space16),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
      ],
    );
  }
}

class AuthBackButton extends StatelessWidget {
  const AuthBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: IconButton(
        tooltip: 'Retour',
        onPressed: () => context.pop(),
        icon: const Icon(Icons.arrow_back),
      ),
    );
  }
}

class SocialAuthButton extends StatelessWidget {
  const SocialAuthButton({
    super.key,
    required this.provider,
    required this.onPressed,
  });

  final String provider;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final initial = provider == 'Google' ? 'G' : 'f';
    return SizedBox(
      height: AreneTokens.buttonHeight,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AreneColors.ivory,
          backgroundColor: AreneColors.surface,
          side: const BorderSide(color: AreneColors.line),
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: AreneTokens.space16,
              backgroundColor: AreneColors.ivory,
              child: Text(
                initial,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: provider == 'Google'
                      ? AreneColors.campB
                      : AreneColors.action,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: AreneTokens.space12),
            Text('Continuer avec $provider'),
          ],
        ),
      ),
    );
  }
}

class AuthDivider extends StatelessWidget {
  const AuthDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AreneColors.line)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AreneTokens.space16),
          child: Text('ou', style: Theme.of(context).textTheme.bodyMedium),
        ),
        const Expanded(child: Divider(color: AreneColors.line)),
      ],
    );
  }
}

class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    super.key,
    required this.prefix,
    required this.label,
    required this.location,
  });

  final String prefix;
  final String label;
  final String location;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        Text(prefix, style: Theme.of(context).textTheme.bodyMedium),
        TextButton(
          onPressed: () => context.go(location),
          style: TextButton.styleFrom(
            foregroundColor: AreneColors.action,
            padding: const EdgeInsets.symmetric(horizontal: AreneTokens.space4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            textStyle: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(decoration: TextDecoration.underline),
          ),
          child: Text(label),
        ),
      ],
    );
  }
}
