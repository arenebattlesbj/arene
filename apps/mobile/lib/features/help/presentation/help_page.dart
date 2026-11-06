import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/arene_palette.dart';

import '../../../core/design/tokens.dart';
import '../../../core/network/arene_network_client_provider.dart';
import '../../../core/widgets/arene_card.dart';

class HelpPage extends ConsumerStatefulWidget {
  const HelpPage({super.key});

  @override
  ConsumerState<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends ConsumerState<HelpPage> {
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _messages = const [];
  bool _loadingMessages = true;

  static const _topics = [
    _HelpTopic(
      icon: Icons.shield_outlined,
      title: 'Comment voter ?',
      subtitle: 'Un vote gratuit, une voix pour ton favori',
      answer: 'Choisis ton favori pendant la période de vote. Le vote est gratuit et ton choix reste secret jusqu’au verdict.',
    ),
    _HelpTopic(
      icon: Icons.schedule,
      title: 'Comment marche le verdict de 21 h ?',
      subtitle: 'Le résultat officiel des duels du jour',
      answer: 'Les votes restent cachés jusqu’à l’Heure du Verdict, à 21 h. La tendance ne s’affiche qu’après ton propre vote.',
    ),
    _HelpTopic(
      icon: Icons.auto_awesome_outlined,
      title: 'À quoi sert le flair ?',
      subtitle: 'Une réputation gagnée grâce aux bons pronostics',
      answer: 'Le flair récompense les pronostics justes. Il ne s’achète pas et aucun argent n’est misé.',
    ),
    _HelpTopic(
      icon: Icons.card_giftcard,
      title: 'Les cadeaux changent-ils le résultat ?',
      subtitle: 'Non, le résultat dépend uniquement des votes',
      answer: 'Les cadeaux sont séparés du score officiel. Ils ne donnent pas de voix et ne changent jamais le résultat.',
    ),
    _HelpTopic(
      icon: Icons.account_balance_wallet_outlined,
      title: 'Comment recharger ?',
      subtitle: 'Dans l’application avec Google Play',
      answer: 'Dans l’application, la recharge passe uniquement par Google Play. Le site de recharge Arène est une option séparée.',
    ),
    _HelpTopic(
      icon: Icons.mic_external_on_outlined,
      title: 'Comment devenir créateur ?',
      subtitle: 'Publie tes créations et demande une vérification',
      answer: 'Publie tes créations dans Arène. Tu peux demander la vérification depuis ton profil, sans envoyer de pièce d’identité dans l’application.',
    ),
    _HelpTopic(
      icon: Icons.report_gmailerrorred_outlined,
      title: 'Signaler ou bloquer un compte',
      subtitle: 'Utilise le menu de la publication ou du profil',
      answer: 'Ouvre le menu ⋮ d’une publication ou d’un profil, puis choisis « Signaler » ou « Bloquer ». Notre équipe examine les signalements.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    try {
      final client = await ref.read(areneNetworkClientProvider.future);
      final response = await client.dio.get<List<dynamic>>('/support/messages');
      final items = response.data ?? const [];
      if (mounted) {
        setState(() {
          _messages = items.whereType<Map<String, dynamic>>().toList(
            growable: false,
          );
          _loadingMessages = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingMessages = false);
    }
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
                onTap: () => _showTopic(topic),
              ),
            ),
          if (_loadingMessages || _messages.isNotEmpty) ...[
            const SizedBox(height: AreneTokens.space16),
            Text('Tes messages', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: AreneTokens.space8),
            if (_loadingMessages)
              const Center(child: CircularProgressIndicator())
            else
              for (final message in _messages)
                Padding(
                  padding: const EdgeInsets.only(bottom: AreneTokens.space8),
                  child: AreneCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          message['subject'] as String? ?? 'Demande d’aide',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: AreneTokens.space4),
                        Text(message['body'] as String? ?? ''),
                        if (message['staffReply'] == true) ...[
                          const Divider(),
                          const Text('Réponse de l’équipe'),
                        ],
                      ],
                    ),
                  ),
                ),
          ],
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

  void _showTopic(_HelpTopic topic) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(topic.title),
        content: Text(topic.answer),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Future<void> _contactSupport() async {
    final subject = TextEditingController();
    final message = TextEditingController();
    final messenger = ScaffoldMessenger.of(context);
    var sending = false;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Contacter l’équipe'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const ValueKey('support_subject'),
                controller: subject,
                maxLength: 120,
                onChanged: (_) => setDialogState(() {}),
                decoration: const InputDecoration(labelText: 'Sujet'),
              ),
              TextField(
                key: const ValueKey('support_message'),
                controller: message,
                minLines: 3,
                maxLines: 6,
                maxLength: 4000,
                onChanged: (_) => setDialogState(() {}),
                decoration: const InputDecoration(labelText: 'Ton message'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: sending ? null : () => Navigator.pop(dialogContext),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed:
                  sending ||
                      subject.text.trim().isEmpty ||
                      message.text.trim().isEmpty
                  ? null
                  : () async {
                      setDialogState(() => sending = true);
                      try {
                        final client = await ref.read(
                          areneNetworkClientProvider.future,
                        );
                        await client.dio.post<void>(
                          '/support/messages',
                          data: {
                            'subject': subject.text.trim(),
                            'message': message.text.trim(),
                          },
                        );
                        if (dialogContext.mounted) Navigator.pop(dialogContext);
                        await _loadMessages();
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text('Merci, on te répond sous 48 h.'),
                          ),
                        );
                      } catch (_) {
                        setDialogState(() => sending = false);
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Ton message n’a pas pu être envoyé. Réessaie.',
                            ),
                          ),
                        );
                      }
                    },
              child: Text(sending ? 'Envoi…' : 'Envoyer'),
            ),
          ],
        ),
      ),
    );
    subject.dispose();
    message.dispose();
  }
}

class _HelpTopic {
  const _HelpTopic({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.answer,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String answer;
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
