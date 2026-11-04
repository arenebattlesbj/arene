import 'package:flutter/material.dart';

import '../../../core/design/arene_palette.dart';

import '../../../core/design/tokens.dart';
import '../../../core/widgets/arene_card.dart';

class HelpPage extends StatefulWidget {
  const HelpPage({super.key});

  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> {
  final _searchController = TextEditingController();

  static const _topics = [
    _HelpTopic(
      icon: Icons.shield_outlined,
      title: 'Votes et compétitions',
      subtitle: 'Règles, résultats, problèmes de vote',
    ),
    _HelpTopic(
      icon: Icons.card_giftcard,
      title: 'Cadeaux et paiements',
      subtitle: 'Achats, remboursement, facturation',
    ),
    _HelpTopic(
      icon: Icons.report_gmailerrorred_outlined,
      title: 'Signaler un contenu',
      subtitle: 'Contenu inapproprié, harcèlement',
    ),
    _HelpTopic(
      icon: Icons.lock_outline,
      title: 'Compte et sécurité',
      subtitle: 'Mot de passe, vérification, blocage',
    ),
    _HelpTopic(
      icon: Icons.support_agent,
      title: 'Contacter l’assistance',
      subtitle: 'Nous te répondrons sous 24 h',
    ),
  ];

  static const _reportReasons = [
    'Harcèlement',
    'Contenu choquant',
    'Moquerie sur le physique',
    'Triche au vote',
    'Autre',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final topics = _topics.where(
      (topic) =>
          query.isEmpty ||
          topic.title.toLowerCase().contains(query) ||
          topic.subtitle.toLowerCase().contains(query),
    );

    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Centre d’aide'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AreneTokens.space16),
        children: [
          Text(
            'Nous sommes là pour vous aider',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: context.palette.secondaryText),
          ),
          const SizedBox(height: AreneTokens.space16),
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Rechercher une réponse…',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: AreneTokens.space12),
          for (final topic in topics)
            Padding(
              padding: const EdgeInsets.only(bottom: AreneTokens.space8),
              child: _HelpTopicRow(
                topic: topic,
                onTap: () {
                  if (topic.title == 'Signaler un contenu') {
                    _showReportDialog();
                  } else {
                    _showTopic(topic);
                  }
                },
              ),
            ),
          const SizedBox(height: AreneTokens.space8),
          FilledButton.icon(
            onPressed: _contactSupport,
            icon: const Icon(Icons.chat_bubble_outline),
            label: const Text('Nous contacter'),
          ),
        ],
      ),
    );
  }

  Future<void> _showReportDialog() async {
    String? selectedReason;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Signaler un contenu'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioGroup<String>(
                groupValue: selectedReason,
                onChanged: (value) =>
                    setDialogState(() => selectedReason = value),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final reason in _reportReasons)
                      RadioListTile<String>(
                        contentPadding: EdgeInsets.zero,
                        title: Text(reason),
                        value: reason,
                      ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: selectedReason == null
                  ? null
                  : () {
                      Navigator.pop(dialogContext);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Signalement non envoyé : cette fonction n’est pas encore disponible.',
                          ),
                        ),
                      );
                    },
              child: const Text('Envoyer'),
            ),
          ],
        ),
      ),
    );
  }

  void _showTopic(_HelpTopic topic) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(topic.title),
        content: Text(topic.subtitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _contactSupport() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Contact indisponible : aucun message n’a été envoyé.'),
      ),
    );
  }
}

class _HelpTopic {
  const _HelpTopic({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;
}

class _HelpTopicRow extends StatelessWidget {
  const _HelpTopicRow({required this.topic, required this.onTap});

  final _HelpTopic topic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AreneCard(
      padding: EdgeInsets.zero,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AreneTokens.space12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: context.palette.cardRelief,
                  child: Icon(topic.icon, color: context.palette.text),
                ),
                const SizedBox(width: AreneTokens.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        topic.title,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: AreneTokens.space4),
                      Text(
                        topic.subtitle,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: context.palette.secondaryText),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: context.palette.secondaryText),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
