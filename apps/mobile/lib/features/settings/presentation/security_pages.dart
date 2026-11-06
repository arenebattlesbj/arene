import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/arene_palette.dart';
import '../../../core/design/arene_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/network/arene_network_client_provider.dart';
import '../../../core/widgets/arene_card.dart';
import '../../auth/auth_session_provider.dart';
import '../../auth/domain/auth_session.dart';

class AccountSecurityPage extends ConsumerStatefulWidget {
  const AccountSecurityPage({super.key, this.hasPassword = true});

  final bool hasPassword;

  @override
  ConsumerState<AccountSecurityPage> createState() =>
      _AccountSecurityPageState();
}

class _AccountSecurityPageState extends ConsumerState<AccountSecurityPage> {
  Map<String, dynamic>? _overview;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final client = await ref.read(areneNetworkClientProvider.future);
      final response = await client.dio.get<Map<String, dynamic>>(
        '/moi/securite',
      );
      if (mounted) {
        setState(() {
          _overview = response.data;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final overview = _overview;
    final devices = (overview?['devices'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList(growable: false);
    final providers =
        (overview?['linkedProviders'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .toSet();
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Compte et sécurité'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : overview == null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Les réglages du compte sont indisponibles.'),
                  TextButton(onPressed: _load, child: const Text('Réessayer')),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(AreneTokens.space16),
              children: [
                _sectionTitle(context, 'Tes coordonnées'),
                AreneCard(
                  child: Column(
                    children: [
                      _SecurityRow(
                        icon: Icons.email_outlined,
                        title: 'Mon e-mail',
                        value: overview['email'] as String? ?? '',
                        status: overview['emailVerified'] == true
                            ? 'Adresse vérifiée'
                            : null,
                        action: 'Changer',
                        onPressed: _changeEmail,
                      ),
                      const Divider(height: AreneTokens.space24),
                      _SecurityRow(
                        icon: Icons.phone_outlined,
                        title: 'Mon téléphone',
                        value: overview['phone'] as String? ?? 'Facultatif',
                        action: overview['phone'] == null
                            ? 'Ajouter'
                            : 'Changer',
                        onPressed: _changePhone,
                      ),
                      const Divider(height: AreneTokens.space24),
                      _SecurityRow(
                        icon: Icons.password_outlined,
                        title: 'Mot de passe',
                        value: overview['hasPassword'] == true
                            ? 'Protégé'
                            : 'Connexion sociale',
                        action: overview['hasPassword'] == true
                            ? 'Changer'
                            : 'Créer',
                        onPressed: _changePassword,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AreneTokens.space20),
                _sectionTitle(context, 'Comptes liés'),
                AreneCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _ProviderRow(
                        name: 'Google',
                        linked: providers.contains('google'),
                        onPressed: () => _toggleProvider('google'),
                      ),
                      const Divider(height: 1),
                      _ProviderRow(
                        name: 'Facebook',
                        linked: providers.contains('facebook'),
                        onPressed: () => _toggleProvider('facebook'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AreneTokens.space20),
                _sectionTitle(context, 'Appareils connectés'),
                AreneCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final device in devices) ...[
                        ListTile(
                          leading: Icon(
                            device['current'] == true
                                ? Icons.phone_android
                                : Icons.devices,
                            color: device['current'] == true
                                ? AreneColors.action
                                : context.palette.secondaryText,
                          ),
                          title: Text(device['name'] as String? ?? 'Appareil'),
                          subtitle: Text(_deviceActivity(device)),
                          trailing: device['current'] == true
                              ? const Icon(
                                  Icons.check_circle,
                                  color: AreneColors.success,
                                )
                              : IconButton(
                                  tooltip: 'Déconnecter ${device['name']}',
                                  icon: const Icon(Icons.logout),
                                  onPressed: () =>
                                      _disconnectDevice(device['id'] as String),
                                ),
                        ),
                        if (device != devices.last) const Divider(height: 1),
                      ],
                      if (devices.any((device) => device['current'] != true))
                        TextButton.icon(
                          onPressed: _disconnectOtherDevices,
                          icon: const Icon(Icons.logout),
                          label: const Text(
                            'Déconnecter tous les autres appareils',
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AreneTokens.space20),
                _sectionTitle(context, 'Vérification en deux étapes'),
                AreneCard(
                  padding: EdgeInsets.zero,
                  child: Material(
                    color: context.palette.card,
                    child: SwitchListTile(
                      title: const Text('Double vérification'),
                      subtitle: Text(
                        overview['twoFactorEnabled'] == true
                            ? 'Activée sur les nouveaux appareils'
                            : 'Facultative pour ton compte',
                      ),
                      value: overview['twoFactorEnabled'] == true,
                      onChanged: _toggleTwoFactor,
                    ),
                  ),
                ),
                const SizedBox(height: AreneTokens.space20),
                _sectionTitle(context, 'Alertes de sécurité'),
                AreneCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final alert
                          in (overview['alerts'] as List<dynamic>? ?? const [])
                              .whereType<Map<String, dynamic>>())
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            alert['message'] as String? ??
                                'Nouvelle connexion détectée',
                          ),
                          trailing: TextButton(
                            onPressed: () =>
                                _reportUnknownDevice(alert['id'] as String),
                            child: const Text('Ce n’était pas moi'),
                          ),
                        ),
                      if ((overview['alerts'] as List<dynamic>? ?? const [])
                          .isEmpty)
                        const Text('Aucune alerte de sécurité récente.'),
                    ],
                  ),
                ),
                const SizedBox(height: AreneTokens.space20),
                _sectionTitle(context, 'Informations personnelles'),
                AreneCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ton solde restant sera perdu. Tu as 30 jours pour changer d’avis.',
                      ),
                      const SizedBox(height: AreneTokens.space8),
                      TextButton(
                        onPressed: _confirmDeletion,
                        style: TextButton.styleFrom(
                          foregroundColor: AreneColors.error,
                        ),
                        child: const Text('Supprimer mon compte'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AreneTokens.space24),
              ],
            ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) => Padding(
    padding: const EdgeInsets.only(
      left: AreneTokens.space4,
      bottom: AreneTokens.space8,
    ),
    child: Text(title, style: Theme.of(context).textTheme.titleSmall),
  );

  String _deviceActivity(Map<String, dynamic> device) {
    final lastSeen = DateTime.tryParse(device['lastSeenAt'] as String? ?? '');
    final activity = lastSeen == null
        ? 'Dernière activité inconnue'
        : 'Actif le ${lastSeen.toLocal()}';
    return device['current'] == true
        ? 'Cet appareil · $activity'
        : '${device['platform'] ?? 'Appareil'} · $activity';
  }

  Future<Map<String, String>?> _prompt(
    String title,
    List<(String, String)> fields,
  ) async {
    final controllers = fields.map((_) => TextEditingController()).toList();
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var index = 0; index < fields.length; index++)
              TextField(
                controller: controllers[index],
                obscureText: fields[index].$2 == 'password',
                keyboardType: fields[index].$2 == 'email'
                    ? TextInputType.emailAddress
                    : TextInputType.text,
                decoration: InputDecoration(labelText: fields[index].$1),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, {
              for (var index = 0; index < fields.length; index++)
                fields[index].$1: controllers[index].text.trim(),
            }),
            child: const Text('Continuer'),
          ),
        ],
      ),
    );
    for (final controller in controllers) {
      controller.dispose();
    }
    return result;
  }

  Future<bool> _request(
    String method,
    String path, {
    Map<String, Object?>? data,
  }) async {
    try {
      final client = await ref.read(areneNetworkClientProvider.future);
      switch (method) {
        case 'POST':
          await client.dio.post<void>(path, data: data);
        case 'PATCH':
          await client.dio.patch<void>(path, data: data);
        case 'DELETE':
          await client.dio.delete<void>(path, data: data);
      }
      await _load();
      return true;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Cette action n’a pas pu aboutir. Vérifie les informations et réessaie.',
            ),
          ),
        );
      }
      return false;
    }
  }

  Future<void> _changeEmail() async {
    final values = await _prompt('Changer d’e-mail', [
      ('Nouvelle adresse', 'email'),
      ('Mot de passe', 'password'),
    ]);
    if (values == null) return;
    final requested = await _request(
      'POST',
      '/moi/securite/email/demander',
      data: {
        'email': values['Nouvelle adresse'],
        'password': values['Mot de passe'],
      },
    );
    if (!requested) return;
    final code = await _prompt('Confirmer la nouvelle adresse', [
      ('Code reçu par e-mail', 'text'),
    ]);
    if (code != null) {
      await _request(
        'POST',
        '/moi/securite/email/confirmer',
        data: {'code': code['Code reçu par e-mail']},
      );
    }
  }

  Future<void> _changePhone() async {
    final values = await _prompt('Téléphone facultatif', [
      ('Numéro avec indicatif ou vide pour retirer', 'text'),
    ]);
    if (values == null) return;
    await _request(
      'PATCH',
      '/moi/securite/telephone',
      data: {'phone': values.values.first.isEmpty ? null : values.values.first},
    );
  }

  Future<void> _changePassword() async {
    final values = await _prompt('Changer de mot de passe', [
      ('Mot de passe actuel', 'password'),
      ('Nouveau mot de passe', 'password'),
      ('Confirmer le nouveau mot de passe', 'password'),
    ]);
    if (values == null) return;
    if (!mounted) return;
    if (values['Nouveau mot de passe'] !=
        values['Confirmer le nouveau mot de passe']) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Les deux nouveaux mots de passe ne correspondent pas.',
          ),
        ),
      );
      return;
    }
    await _request(
      'POST',
      '/moi/securite/mot-de-passe',
      data: {
        'password': values['Mot de passe actuel'],
        'newPassword': values['Nouveau mot de passe'],
      },
    );
  }

  Future<void> _toggleProvider(String provider) async {
    final linked = (_overview?['linkedProviders'] as List<dynamic>? ?? const [])
        .contains(provider);
    if (linked) {
      final values = await _prompt('Délier $provider', [
        ('Mot de passe', 'password'),
      ]);
      if (values == null) return;
      await _request(
        'DELETE',
        '/moi/securite/comptes-lies/$provider',
        data: {'password': values.values.first},
      );
      return;
    }
    try {
      final client = await ref.read(areneNetworkClientProvider.future);
      await client.dio.post<void>('/moi/securite/confirmation-code');
      final code = await _prompt('Confirmer la liaison', [
        ('Code reçu par e-mail', 'text'),
      ]);
      if (code == null) return;
      final socialProvider = provider == 'facebook'
          ? SocialProvider.facebook
          : SocialProvider.google;
      final token = await ref
          .read(identitySignInGatewayProvider)
          .acquireToken(socialProvider);
      if (token == null) return;
      await _request(
        'POST',
        '/moi/securite/comptes-lies/$provider',
        data: {'token': token, 'confirmationCode': code.values.first},
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('La liaison du compte n’a pas abouti.')),
        );
      }
    }
  }

  Future<void> _disconnectDevice(String id) async {
    await _request('DELETE', '/moi/securite/appareils/$id');
  }

  Future<void> _disconnectOtherDevices() async {
    await _request('DELETE', '/moi/securite/appareils');
  }

  Future<void> _toggleTwoFactor(bool enabled) async {
    final values = await _prompt('Confirmer la sécurité', [
      ('Mot de passe', 'password'),
    ]);
    if (values == null) return;
    await _request(
      'PATCH',
      '/moi/securite/deux-etapes',
      data: {'enabled': enabled, 'password': values.values.first},
    );
  }

  Future<void> _reportUnknownDevice(String id) async {
    await _request('POST', '/moi/securite/alertes/$id/non-moi');
  }

  Future<void> _confirmDeletion() async {
    var credits = 0;
    try {
      final client = await ref.read(areneNetworkClientProvider.future);
      final wallet = await client.dio.get<Map<String, dynamic>>('/wallet');
      credits = wallet.data?['credits'] as int? ?? 0;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Le solde du portefeuille n’a pas pu être chargé.'),
          ),
        );
      }
      return;
    }
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer ton compte ?'),
        content: Text(
          'Ton solde de $credits crédits sera perdu. Les données personnelles seront supprimées après 30 jours ; le journal comptable anonymisé est conservé si la loi l’exige.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Continuer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      final client = await ref.read(areneNetworkClientProvider.future);
      await client.dio.post<void>('/moi/securite/suppression/code');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Le code de confirmation n’a pas pu être envoyé.'),
          ),
        );
      }
      return;
    }
    final values = await _prompt('Confirmer la suppression', [
      ('Ton pseudo', 'text'),
      ('Code reçu par e-mail', 'text'),
    ]);
    if (values == null) return;
    final deleted = await _request(
      'DELETE',
      '/moi/securite/compte',
      data: {
        'pseudo': values['Ton pseudo'],
        'confirmationCode': values['Code reçu par e-mail'],
      },
    );
    if (deleted && mounted) context.go('/connexion');
  }
}

class CreatorVerificationPage extends StatefulWidget {
  const CreatorVerificationPage({
    super.key,
    this.initialStatus = CreatorVerificationStatus.notRequested,
    this.refusalReason,
  });

  final CreatorVerificationStatus initialStatus;
  final String? refusalReason;

  @override
  State<CreatorVerificationPage> createState() =>
      _CreatorVerificationPageState();
}

class _CreatorVerificationPageState extends State<CreatorVerificationPage> {
  final _socialLinks = TextEditingController();
  final _followerCount = TextEditingController();
  final _presentation = TextEditingController();
  late final _status = widget.initialStatus;

  bool get _submitted => _status != CreatorVerificationStatus.notRequested;

  @override
  void dispose() {
    _socialLinks.dispose();
    _followerCount.dispose();
    _presentation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Vérification créateur'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AreneTokens.space16),
        children: [
          const AreneCard(
            child: Text('La vérification des créateurs arrivera bientôt.'),
          ),
          if (!_submitted) const SizedBox(height: AreneTokens.space16),
          AreneCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.shield_outlined, color: AreneColors.action),
                const SizedBox(height: AreneTokens.space12),
                Text(
                  _statusTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AreneTokens.space8),
                Text(_statusDescription),
              ],
            ),
          ),
          if (!_submitted) ...[
            const SizedBox(height: AreneTokens.space16),
            TextField(
              controller: _socialLinks,
              maxLines: 3,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Liens vers tes autres réseaux',
                hintText: 'https://…',
              ),
            ),
            const SizedBox(height: AreneTokens.space12),
            TextField(
              controller: _followerCount,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(labelText: 'Nombre d’abonnés'),
            ),
            const SizedBox(height: AreneTokens.space12),
            TextField(
              controller: _presentation,
              maxLines: 4,
              maxLength: 500,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Présente-toi en quelques mots',
              ),
            ),
            const SizedBox(height: AreneTokens.space8),
            const AreneCard(
              child: Text(
                'Nous ne demandons et ne conservons aucune pièce d’identité dans l’application.',
              ),
            ),
            const SizedBox(height: AreneTokens.space16),
            FilledButton(
              onPressed: _canSubmit ? _submit : null,
              child: const Text('Envoyer ma demande'),
            ),
          ],
        ],
      ),
    );
  }

  bool get _canSubmit =>
      _socialLinks.text.trim().isNotEmpty &&
      int.tryParse(_followerCount.text.trim()) != null &&
      _presentation.text.trim().isNotEmpty;

  String get _statusTitle => switch (_status) {
    CreatorVerificationStatus.notRequested => 'Demander la vérification',
    CreatorVerificationStatus.pending => 'Demande envoyée',
    CreatorVerificationStatus.verified => 'Créateur vérifié',
    CreatorVerificationStatus.rejected => 'Demande refusée',
  };

  String get _statusDescription => switch (_status) {
    CreatorVerificationStatus.notRequested => 'Le bouclier d’Arène confirme l’identité d’un créateur. Nous vérifions les informations hors de l’application.',
    CreatorVerificationStatus.pending => 'Notre équipe étudie ta demande. La vérification se fait hors de l’application.',
    CreatorVerificationStatus.verified =>
      'Ton identité a été vérifiée par l’équipe Arène.',
    CreatorVerificationStatus.rejected =>
      widget.refusalReason?.trim().isNotEmpty == true
          ? 'Demande refusée : ${widget.refusalReason}'
          : 'Ta demande a été refusée. Contacte l’équipe Arène pour connaître la raison.',
  };

  void _submit() => ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text(
        'Demande non envoyée : cette fonction n’est pas encore disponible.',
      ),
    ),
  );
}

enum CreatorVerificationStatus { notRequested, pending, verified, rejected }

class _SecurityRow extends StatelessWidget {
  const _SecurityRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.action,
    required this.onPressed,
    this.status,
  });

  final IconData icon;
  final String title;
  final String value;
  final String action;
  final String? status;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon, color: context.palette.secondaryText),
    title: Text(title),
    subtitle: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value),
        if (status != null)
          Text(status!, style: const TextStyle(color: AreneColors.success)),
      ],
    ),
    trailing: TextButton(onPressed: onPressed, child: Text(action)),
  );
}

class _ProviderRow extends StatelessWidget {
  const _ProviderRow({
    required this.name,
    required this.linked,
    required this.onPressed,
  });

  final String name;
  final bool linked;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(name),
    subtitle: Text(linked ? 'Compte lié' : 'Non lié'),
    trailing: TextButton(
      onPressed: onPressed,
      child: Text(linked ? 'Délier' : 'Lier'),
    ),
  );
}
