import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design/arene_palette.dart';
import '../moderation/moderation_repository.dart';
import '../network/api_failure.dart';
import '../design/tokens.dart';

class ModerationActionsMenu extends ConsumerWidget {
  const ModerationActionsMenu({
    required this.targetType,
    required this.targetId,
    this.blockedUserId,
    this.blockedUserName,
    super.key,
  });

  final String targetType;
  final String targetId;
  final String? blockedUserId;
  final String? blockedUserName;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PopupMenuButton<String>(
    tooltip: 'Plus d’actions',
    icon: const Icon(Icons.more_vert),
    onSelected: (action) {
      if (action == 'report') _showReportSheet(context, ref);
      if (action == 'block' && blockedUserId != null) {
        _confirmBlock(context, ref, blockedUserId!, blockedUserName ?? 'ce compte');
      }
    },
    itemBuilder: (context) => [
      const PopupMenuItem(
        value: 'report',
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.flag_outlined),
          title: Text('Signaler'),
        ),
      ),
      if (blockedUserId != null)
        const PopupMenuItem(
          value: 'block',
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.block_outlined),
            title: Text('Bloquer'),
          ),
        ),
    ],
  );

  Future<void> _showReportSheet(BuildContext context, WidgetRef ref) async {
    final category = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: context.palette.card,
      builder: (context) => const _ReportReasonSheet(),
    );
    if (category == null || !context.mounted) return;
    try {
      await ref.read(moderationRepositoryProvider).report(
        targetType: targetType,
        targetId: targetId,
        category: category,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Merci, notre équipe va regarder.')),
        );
      }
    } catch (error, stackTrace) {
      debugPrint('Échec du signalement : $error\n$stackTrace');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_message(error))),
        );
      }
    }
  }

  Future<void> _confirmBlock(
    BuildContext context,
    WidgetRef ref,
    String userId,
    String name,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Bloquer $name ?'),
        content: const Text(
          'Cette personne ne pourra plus te suivre ni te défier. Tu ne verras plus ses contenus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Bloquer'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(moderationRepositoryProvider).block(userId);
      ref.invalidate(blockedAccountsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Compte bloqué.')),
        );
      }
    } catch (error, stackTrace) {
      debugPrint('Échec du blocage : $error\n$stackTrace');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_message(error))),
        );
      }
    }
  }
}

class _ReportReasonSheet extends StatefulWidget {
  const _ReportReasonSheet();

  @override
  State<_ReportReasonSheet> createState() => _ReportReasonSheetState();
}

class _ReportReasonSheetState extends State<_ReportReasonSheet> {
  String? _selected;

  static const _reasons = <(String, String)>[
    ('Contenu choquant', 'violence_danger'),
    ('Harcèlement', 'harassment'),
    ('Arnaque', 'spam_scam'),
    ('Se moque du physique', 'harassment'),
    ('Pays, ethnie ou religion', 'hate_discrimination'),
    ('Autre', 'other'),
  ];

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(AreneTokens.space16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Signaler', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AreneTokens.space8),
          RadioGroup<String>(
            groupValue: _selected,
            onChanged: (value) => setState(() => _selected = value),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (label, category) in _reasons)
                  RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    title: Text(label),
                    value: category,
                  ),
              ],
            ),
          ),
          FilledButton(
            onPressed: _selected == null
                ? null
                : () => Navigator.pop(context, _selected),
            child: const Text('Envoyer le signalement'),
          ),
        ],
      ),
    ),
  );
}

String _message(Object error) => switch (error) {
  ModerationRepositoryException(:final message) => message,
  _ => areneErrorMessage(error),
};
