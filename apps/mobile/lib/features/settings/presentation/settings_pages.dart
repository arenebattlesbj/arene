import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/arene_palette.dart';
import '../../../core/design/arene_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/settings/theme_preference.dart';
import '../../../core/widgets/arene_card.dart';
import '../../auth/auth_session_provider.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    final pseudo = ref.watch(authSessionProvider).user?.pseudo;
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Paramètres'),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AreneTokens.space16),
                children: [
                  AreneCard(
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 31,
                          backgroundColor: AreneColors.action,
                          child: Text(
                            pseudo == null || pseudo.isEmpty
                                ? 'M'
                                : pseudo.substring(0, 1).toUpperCase(),
                          ),
                        ),
                        const SizedBox(width: AreneTokens.space12),
                        Expanded(
                          child: Text(
                            'Mon profil',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.go('/profil'),
                          child: const Text('Modifier'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AreneTokens.space12),
                  _SettingsLink(
                    icon: Icons.lock_outline,
                    label: 'Compte et sécurité',
                    onTap: () => context.push('/securite'),
                  ),
                  _SettingsLink(
                    icon: Icons.visibility_outlined,
                    label: 'Confidentialité',
                    onTap: () => context.push('/confidentialite'),
                  ),
                  _SettingsLink(
                    icon: Icons.data_saver_on_outlined,
                    label: 'Économie de données',
                    onTap: () => context.push('/economie-donnees'),
                  ),
                  _SettingsLink(
                    icon: Icons.notifications_none,
                    label: 'Notifications',
                    onTap: () => context.push('/notifications'),
                  ),
                  _SettingsLink(
                    icon: Icons.palette_outlined,
                    label: 'Apparence',
                    onTap: _showAppearance,
                  ),
                  _SettingsLink(
                    icon: Icons.shield_outlined,
                    label: 'Comptes bloqués',
                    onTap: () => context.push('/comptes-bloques'),
                  ),
                  _SettingsLink(
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'Paiements et portefeuille',
                    onTap: () => context.push('/portefeuille'),
                  ),
                  _SettingsLink(
                    icon: Icons.help_outline,
                    label: 'Aide et support',
                    onTap: () => context.push('/aide'),
                  ),
                  _SettingsLink(
                    icon: Icons.info_outline,
                    label: 'À propos d’Arène',
                    onTap: _showAbout,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AreneTokens.space16,
                0,
                AreneTokens.space16,
                AreneTokens.space16,
              ),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _confirmSignOut,
                  icon: const Icon(Icons.logout, color: AreneColors.error),
                  label: const Text(
                    'Se déconnecter',
                    style: TextStyle(color: AreneColors.error),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(
                      AreneTokens.buttonHeight,
                    ),
                    side: BorderSide(color: context.palette.line),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: const Text('Tu pourras te reconnecter à tout moment.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    await ref.read(authSessionProvider.notifier).logout();
    if (!mounted) return;

    final errorMessage = ref.read(authSessionProvider).errorMessage;
    context.go('/lancement');
    if (errorMessage != null) {
      messenger.showSnackBar(
        SnackBar(
          content: const Text('La déconnexion n’a pas abouti. Réessaie.'),
          backgroundColor: AreneColors.error,
        ),
      );
    }
  }

  Future<void> _showAppearance() async {
    final selected =
        ref.read(themePreferenceProvider).asData?.value ??
        AreneThemePreference.nuit;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Apparence'),
        content: RadioGroup<AreneThemePreference>(
          groupValue: selected,
          onChanged: (preference) {
            if (preference != null) {
              _saveAppearance(dialogContext, preference);
            }
          },
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile(
                title: Text('Sombre'),
                value: AreneThemePreference.nuit,
              ),
              RadioListTile(
                title: Text('Clair'),
                value: AreneThemePreference.clair,
              ),
              RadioListTile(
                title: Text('Comme le téléphone'),
                value: AreneThemePreference.systeme,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveAppearance(
    BuildContext dialogContext,
    AreneThemePreference preference,
  ) async {
    try {
      await ref
          .read(themePreferenceProvider.notifier)
          .setPreference(preference);
      if (dialogContext.mounted) Navigator.pop(dialogContext);
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'préférence d’apparence',
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d’enregistrer ce choix. Réessaie.'),
          backgroundColor: AreneColors.error,
        ),
      );
    }
  }

  void _showAbout() {
    _showInfoDialog('À propos d’Arène', 'Arène · Version de prévisualisation');
  }

  void _showInfoDialog(String title, String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
}

class _SettingsLink extends StatelessWidget {
  const _SettingsLink({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AreneTokens.space8),
      child: AreneCard(
        padding: EdgeInsets.zero,
        child: Material(
          color: context.palette.card,
          borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
          child: ListTile(
            leading: Icon(icon),
            title: Text(label),
            trailing: Icon(
              Icons.chevron_right,
              color: context.palette.secondaryText,
            ),
            onTap: onTap,
          ),
        ),
      ),
    );
  }
}
