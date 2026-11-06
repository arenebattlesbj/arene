import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/arene_palette.dart';
import '../../../core/design/tokens.dart';
import '../../../core/network/arene_network_client_provider.dart';
import '../../../core/widgets/arene_card.dart';

class AccountPreferencesPage extends ConsumerStatefulWidget {
  const AccountPreferencesPage({super.key, this.dataSaverOnly = false});

  final bool dataSaverOnly;

  @override
  ConsumerState<AccountPreferencesPage> createState() =>
      _AccountPreferencesPageState();
}

class _AccountPreferencesPageState
    extends ConsumerState<AccountPreferencesPage> {
  Map<String, bool>? _values;
  bool _saving = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final client = await ref.read(areneNetworkClientProvider.future);
      final response = await client.dio.get<Map<String, dynamic>>(
        '/profiles/me/preferences',
      );
      final data = response.data;
      if (data == null) throw StateError('Réponse de préférences absente.');
      final values = <String, bool>{};
      for (final key in const [
        'privateAccount',
        'allowDuels',
        'allowComments',
        'showSeasonCredits',
        'dataSaver',
      ]) {
        final value = data[key];
        if (value is! bool) {
          throw StateError('Préférence "$key" invalide.');
        }
        values[key] = value;
      }
      if (mounted) setState(() => _values = values);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  Future<void> _update(String key, bool value) async {
    setState(() => _saving = true);
    try {
      final client = await ref.read(areneNetworkClientProvider.future);
      await client.dio.patch<void>(
        '/profiles/me/preferences',
        data: {key: value},
      );
      if (mounted) {
        setState(() {
          _values![key] = value;
          _error = null;
        });
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d’enregistrer ce réglage.')),
        );
        setState(() => _error = error);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.dataSaverOnly
        ? 'Économie de données'
        : 'Confidentialité';
    final values = _values;
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(leading: const BackButton(), title: Text(title)),
      body: values == null
          ? Center(
              child: _error == null
                  ? const CircularProgressIndicator()
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Tes réglages n’ont pas pu être chargés.'),
                        TextButton(
                          onPressed: _load,
                          child: const Text('Réessayer'),
                        ),
                      ],
                    ),
            )
          : ListView(
              padding: const EdgeInsets.all(AreneTokens.space16),
              children: [
                if (widget.dataSaverOnly) ...[
                  const AreneCard(
                    child: Text(
                      'Réduis l’usage des données mobiles : les vidéos ne se lancent pas seules et les images sont allégées. Le direct reste disponible en qualité réduite.',
                    ),
                  ),
                  const SizedBox(height: AreneTokens.space12),
                  _toggle(
                    title: 'Mode économie de données',
                    subtitle: 'Utiliser ce réglage sur tous tes appareils',
                    keyName: 'dataSaver',
                    value: values['dataSaver']!,
                  ),
                ] else ...[
                  const AreneCard(
                    child: Text(
                      'Choisis qui peut voir ton compte et interagir avec toi.',
                    ),
                  ),
                  const SizedBox(height: AreneTokens.space12),
                  _toggle(
                    title: 'Compte privé',
                    subtitle: 'Tu valides les personnes qui te suivent',
                    keyName: 'privateAccount',
                    value: values['privateAccount']!,
                  ),
                  _toggle(
                    title: 'Recevoir des défis',
                    subtitle: 'Autoriser les autres à te défier',
                    keyName: 'allowDuels',
                    value: values['allowDuels']!,
                  ),
                  _toggle(
                    title: 'Autoriser les commentaires',
                    subtitle: 'Les autres peuvent commenter tes publications',
                    keyName: 'allowComments',
                    value: values['allowComments']!,
                  ),
                  _toggle(
                    title: 'Apparaître au générique de saison',
                    subtitle: 'Oui par défaut, tu peux retirer ton nom',
                    keyName: 'showSeasonCredits',
                    value: values['showSeasonCredits']!,
                  ),
                  const SizedBox(height: AreneTokens.space12),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            const AccountPreferencesPage(dataSaverOnly: true),
                      ),
                    ),
                    child: const Text('Régler l’économie de données'),
                  ),
                ],
              ],
            ),
      bottomNavigationBar: _saving ? const LinearProgressIndicator() : null,
    );
  }

  Widget _toggle({
    required String title,
    required String subtitle,
    required String keyName,
    required bool value,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: AreneTokens.space8),
    child: AreneCard(
      padding: EdgeInsets.zero,
      child: Material(
        color: context.palette.card,
        child: SwitchListTile(
          title: Text(title),
          subtitle: Text(subtitle),
          value: value,
          onChanged: _saving ? null : (next) => _update(keyName, next),
        ),
      ),
    ),
  );
}
