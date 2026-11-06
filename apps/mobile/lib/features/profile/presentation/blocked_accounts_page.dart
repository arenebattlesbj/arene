import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/arene_palette.dart';
import '../../../core/design/arene_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/moderation/moderation_repository.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/widgets/arene_card.dart';

class BlockedAccountsPage extends ConsumerStatefulWidget {
  const BlockedAccountsPage({super.key});

  @override
  ConsumerState<BlockedAccountsPage> createState() =>
      _BlockedAccountsPageState();
}

class _BlockedAccountsPageState extends ConsumerState<BlockedAccountsPage> {
  String? _busyId;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(blockedAccountsProvider);
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Comptes bloqués'),
      ),
      body: accounts.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Impossible de charger les comptes bloqués.'),
              TextButton(
                onPressed: () => ref.invalidate(blockedAccountsProvider),
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
        data: (items) => items.isEmpty
            ? const Center(child: Text('Tu n’as bloqué aucun compte.'))
            : ListView(
                padding: const EdgeInsets.all(AreneTokens.space16),
                children: [
                  if (_error case final message?)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AreneTokens.space8),
                      child: Text(
                        message,
                        style: const TextStyle(color: AreneColors.error),
                      ),
                    ),
                  for (final account in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AreneTokens.space8),
                      child: AreneCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                account.name,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            TextButton(
                              onPressed: _busyId == null
                                  ? () => _unblock(account)
                                  : null,
                              child: Text(
                                _busyId == account.userId ? '…' : 'Débloquer',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  Future<void> _unblock(BlockedAccount account) async {
    setState(() {
      _busyId = account.userId;
      _error = null;
    });
    try {
      await ref.read(moderationRepositoryProvider).unblock(account.userId);
      ref.invalidate(blockedAccountsProvider);
    } catch (error, stackTrace) {
      debugPrint('Échec du déblocage : $error\n$stackTrace');
      if (mounted) {
        setState(() => _error = switch (error) {
          ModerationRepositoryException(:final message) => message,
          _ => areneErrorMessage(error),
        });
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }
}
