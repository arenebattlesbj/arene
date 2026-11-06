import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/design/arene_palette.dart';
import '../../../core/design/arene_colors.dart';
import '../../../core/design/arene_images.dart';
import '../../../core/design/tokens.dart';
import '../../../core/format/nombres.dart';
import '../../../core/widgets/arene_card.dart';
import '../../../core/widgets/glow_image.dart';
import '../../../core/widgets/neon_button.dart';
import '../domain/gift_catalog.dart';
import '../domain/shop_gift.dart';
import '../domain/wallet.dart';
import '../../auth/auth_session_provider.dart';
import 'shop_providers.dart';

class WalletPage extends ConsumerWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(walletSnapshotProvider);
    final isVerifiedCreator =
        ref
            .watch(authSessionProvider)
            .user
            ?.roles
            .contains('createur_verifie') ==
        true;
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        title: const Text('Mon portefeuille'),
        leading: IconButton(
          tooltip: 'Retour',
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/profil'),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: wallet.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _LoadError(
          message: 'Une erreur est survenue. Réessaie.',
          onRetry: () => ref.invalidate(walletSnapshotProvider),
        ),
        data: (snapshot) => ListView(
          padding: const EdgeInsets.all(AreneTokens.space16),
          children: [
            _WalletBalanceCard(
              credits: snapshot.credits,
              limitReached:
                  snapshot.dailyRechargedFcfa >=
                  snapshot.dailyRechargeLimitFcfa,
              onRecharge: () => _openRecharge(context, ref),
            ),
            const SizedBox(height: AreneTokens.space16),
            _WalletLink(
              icon: Icons.receipt_long_outlined,
              label: 'Historique et reçus',
              onTap: () => _showHistory(context, snapshot.transactions),
            ),
            const SizedBox(height: AreneTokens.space8),
            _WalletLink(
              icon: Icons.storefront_outlined,
              label: 'Boutique des cadeaux',
              onTap: () => context.push('/boutique'),
            ),
            const SizedBox(height: AreneTokens.space8),
            if (isVerifiedCreator) ...[
              _WalletLink(
                icon: Icons.workspace_premium_outlined,
                label: 'Mes revenus de créateur',
                onTap: () => context.push('/revenus-createur'),
              ),
              const SizedBox(height: AreneTokens.space8),
              _WalletLink(
                icon: Icons.card_giftcard_outlined,
                label: 'Cadeaux reçus',
                onTap: () =>
                    _showReceivedGifts(context, snapshot.receivedGifts),
              ),
              const SizedBox(height: AreneTokens.space8),
            ],
            _WalletLink(
              icon: Icons.card_giftcard_outlined,
              label: 'Mes cadeaux',
              onTap: () => _showGifts(context, snapshot.giftsSent),
            ),
            const SizedBox(height: AreneTokens.space20),
            _DailyLimitCard(
              recharged: snapshot.dailyRechargedFcfa,
              limit: snapshot.dailyRechargeLimitFcfa,
              onEdit: () => _editDailyLimit(context, ref, snapshot),
            ),
            const SizedBox(height: AreneTokens.space12),
            Text(
              'Prix tout compris : 1 crédit = 1 FCFA',
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: context.palette.secondaryText),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openRecharge(BuildContext context, WidgetRef ref) async {
    final snapshot = await ref.read(walletSnapshotProvider.future);
    if (!context.mounted) return;
    if (snapshot.dailyRechargedFcfa >= snapshot.dailyRechargeLimitFcfa) {
      _showLimitReached(context);
      return;
    }
    final accepted = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: context.palette.card,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AreneTokens.space16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Packs de crédits',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AreneTokens.space8),
              Text(
                'Paiement sécurisé par Google Play',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: context.palette.secondaryText),
              ),
              const SizedBox(height: AreneTokens.space12),
              AreneCard(
                padding: const EdgeInsets.all(AreneTokens.space8),
                child: Material(
                  color: context.palette.card,
                  borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('1 000 crédits'),
                    subtitle: const Text('1 000 FCFA'),
                    trailing: Icon(
                      Icons.chevron_right,
                      color: context.palette.secondaryText,
                    ),
                    onTap: () => Navigator.pop(context, true),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (accepted != true || !context.mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.palette.card,
        title: const Text('Confirmer la recharge'),
        content: const Text(
          '1 000 crédits · 1 000 FCFA\n'
          'Google Play affiche le prix avant de confirmer l’achat.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      final repository = await ref.read(walletRepositoryProvider.future);
      await repository.rechargeCredits(
        packId: 'credits-1000',
        idempotencyKey: 'recharge-${DateTime.now().microsecondsSinceEpoch}',
      );
      ref.invalidate(walletSnapshotProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Recharge confirmée par Google Play.')),
        );
      }
    } on Exception catch (error, stackTrace) {
      debugPrint('Échec de la recharge : $error\n$stackTrace');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Une erreur est survenue. Réessaie.')),
        );
      }
    }
  }

  Future<void> _editDailyLimit(
    BuildContext context,
    WidgetRef ref,
    WalletSnapshot snapshot,
  ) async {
    final controller = TextEditingController(
      text: snapshot.dailyRechargeLimitFcfa.toString(),
    );
    final limit = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.palette.card,
        title: const Text('Ma limite de recharge'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Montant maximum par jour (FCFA)',
              ),
            ),
            const SizedBox(height: AreneTokens.space8),
            Text(
              'Tu peux seulement baisser la limite. Maximum actuel : '
              '${formatNumber(snapshot.dailyRechargeLimitFcfa)} FCFA.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              final parsed = int.tryParse(controller.text.trim());
              if (parsed != null &&
                  parsed >= 0 &&
                  parsed <= snapshot.dailyRechargeLimitFcfa) {
                Navigator.pop(context, parsed);
              }
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (limit == null || !context.mounted) return;
    try {
      final repository = await ref.read(walletRepositoryProvider.future);
      await repository.setDailyRechargeLimit(limitFcfa: limit);
      ref.invalidate(walletSnapshotProvider);
    } on Exception catch (error, stackTrace) {
      debugPrint('Échec de la modification de la limite : $error\n$stackTrace');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('La limite n’a pas pu être modifiée.')),
        );
      }
    }
  }

  void _showLimitReached(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Limite atteinte'),
        content: const Text(
          'Tu as atteint ta limite du jour. Elle se remet à zéro à minuit.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Compris'),
          ),
        ],
      ),
    );
  }

  void _showHistory(
    BuildContext context,
    List<WalletTransaction> transactions,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.palette.card,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AreneTokens.space16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Historique et reçus',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AreneTokens.space12),
              for (final transaction in transactions.take(8))
                _TransactionRow(
                  transaction: transaction,
                  onTap: () => _showReceipt(context, transaction),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showReceipt(BuildContext context, WalletTransaction transaction) {
    showDialog<void>(
      context: context,
      builder: (context) => WalletReceiptDialog(transaction: transaction),
    );
  }

  void _showGifts(BuildContext context, List<WalletTransaction> gifts) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.palette.card,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AreneTokens.space16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Mes cadeaux',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AreneTokens.space12),
              for (final gift in gifts.reversed.take(8))
                _TransactionRow(transaction: gift),
            ],
          ),
        ),
      ),
    );
  }

  void _showReceivedGifts(
    BuildContext context,
    List<WalletReceivedGift> gifts,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.palette.card,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AreneTokens.space16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Cadeaux reçus',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AreneTokens.space4),
              Text(
                'Leur valeur ne constitue pas un revenu retirable.',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: context.palette.secondaryText),
              ),
              const SizedBox(height: AreneTokens.space12),
              if (gifts.isEmpty)
                const Text('Aucun cadeau reçu pour le moment.')
              else
                for (final gift in gifts)
                  _ReceivedGiftRow(
                    gift: gift,
                    onTap: () => showDialog<void>(
                      context: context,
                      builder: (context) =>
                          WalletReceivedGiftReceiptDialog(gift: gift),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class ShopPage extends ConsumerWidget {
  const ShopPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(walletSnapshotProvider);
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        title: const Text('Boutique'),
        leading: IconButton(
          tooltip: 'Retour',
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/portefeuille'),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: wallet.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _LoadError(
          message: 'Une erreur est survenue. Réessaie.',
          onRetry: () => ref.invalidate(walletSnapshotProvider),
        ),
        data: (snapshot) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AreneTokens.space16,
                AreneTokens.space8,
                AreneTokens.space16,
                AreneTokens.space12,
              ),
              child: _ShopBalance(credits: snapshot.credits),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AreneTokens.space16,
                0,
                AreneTokens.space16,
                AreneTokens.space8,
              ),
              child: _DailyLimitSummary(
                recharged: snapshot.dailyRechargedFcfa,
                limit: snapshot.dailyRechargeLimitFcfa,
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: AreneTokens.space12,
                ),
                itemCount: giftCatalog.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: AreneTokens.space8,
                  mainAxisSpacing: AreneTokens.space8,
                  childAspectRatio: .67,
                ),
                itemBuilder: (context, index) {
                  final gift = giftCatalog[index];
                  return _GiftTile(
                    gift: gift,
                    onTap: () => _confirmGift(context, gift),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AreneTokens.space12,
                AreneTokens.space4,
                AreneTokens.space12,
                AreneTokens.space2,
              ),
              child: Text(
                'Prix tout compris : 1 crédit = 1 FCFA',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: context.palette.secondaryText),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AreneTokens.space12,
                0,
                AreneTokens.space12,
                AreneTokens.space8,
              ),
              child: Text(
                'Les cadeaux font vibrer l’arène, jamais gagner.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: context.palette.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmGift(BuildContext context, ShopGift gift) async {
    final purchased = await showShopGiftConfirmation(
      context,
      gift,
      idempotencyKey:
          'shop-${gift.id}-${DateTime.now().microsecondsSinceEpoch}',
    );
    if (purchased == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${gift.name} ajouté à tes cadeaux envoyés.')),
      );
    }
  }
}

Future<bool?> showShopGiftConfirmation(
  BuildContext context,
  ShopGift gift, {
  required String idempotencyKey,
}) => showDialog<bool>(
  context: context,
  builder: (context) =>
      GiftPurchaseConfirmation(gift: gift, idempotencyKey: idempotencyKey),
);

class GiftPurchaseConfirmation extends ConsumerStatefulWidget {
  const GiftPurchaseConfirmation({
    super.key,
    required this.gift,
    required this.idempotencyKey,
  });

  final ShopGift gift;
  final String idempotencyKey;

  @override
  ConsumerState<GiftPurchaseConfirmation> createState() =>
      _GiftPurchaseConfirmationState();
}

class _GiftPurchaseConfirmationState
    extends ConsumerState<GiftPurchaseConfirmation> {
  var _purchasing = false;
  String? _errorMessage;

  @override
  Widget build(BuildContext context) {
    final wallet = ref.watch(walletSnapshotProvider);
    return AlertDialog(
      backgroundColor: context.palette.card,
      title: Text(widget.gift.name),
      content: wallet.when(
        loading: () => const SizedBox(
          height: 48,
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (error, stackTrace) => const Text(
          'Une erreur est survenue. Réessaie.',
          style: TextStyle(color: AreneColors.error),
        ),
        data: (snapshot) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.gift.priceFcfa == 0
                  ? 'Offrir ${widget.gift.offerLabel} : '
                        'gratuit, offert par le sponsor.'
                  : 'Offrir ${widget.gift.offerLabel} : '
                        '${formatNumber(widget.gift.priceFcfa)} FCFA. '
                        'Il te restera '
                        '${formatNumber(snapshot.credits - widget.gift.creditCost)} crédits.',
            ),
            const SizedBox(height: AreneTokens.space8),
            Text('+${widget.gift.energyGain} % d’énergie pour ton camp'),
            const SizedBox(height: AreneTokens.space8),
            Text(
              'Prix tout compris : 1 crédit = 1 FCFA',
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: context.palette.secondaryText),
            ),
            if (snapshot.credits < widget.gift.creditCost) ...[
              const SizedBox(height: AreneTokens.space8),
              Text(
                'Solde insuffisant pour ce cadeau.',
                style: const TextStyle(color: AreneColors.error),
              ),
            ],
            if (_errorMessage != null) ...[
              const SizedBox(height: AreneTokens.space8),
              Text(
                _errorMessage!,
                style: const TextStyle(color: AreneColors.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _purchasing ? null : () => Navigator.pop(context, false),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: _purchasing || !wallet.hasValue ? null : _confirmPurchase,
          child: _purchasing
              ? const SizedBox.square(
                  dimension: AreneTokens.iconSize,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Confirmer'),
        ),
      ],
    );
  }

  Future<void> _confirmPurchase() async {
    setState(() {
      _purchasing = true;
      _errorMessage = null;
    });
    try {
      final repository = await ref.read(walletRepositoryProvider.future);
      await repository.purchaseGift(
        gift: widget.gift,
        idempotencyKey: widget.idempotencyKey,
      );
      ref.invalidate(walletSnapshotProvider);
      if (mounted) Navigator.pop(context, true);
    } on Exception catch (error, stackTrace) {
      debugPrint('Échec de l’achat du cadeau : $error\n$stackTrace');
      if (mounted) {
        setState(() {
          _purchasing = false;
          _errorMessage = 'Une erreur est survenue. Réessaie.';
        });
      }
    }
  }
}

class _WalletBalanceCard extends StatelessWidget {
  const _WalletBalanceCard({
    required this.credits,
    required this.limitReached,
    required this.onRecharge,
  });

  final int credits;
  final bool limitReached;
  final VoidCallback onRecharge;

  @override
  Widget build(BuildContext context) => AreneCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Solde disponible', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: AreneTokens.space8),
        Row(
          children: [
            Image.asset(
              AreneImages.icones.pieceCredit,
              width: 48,
              height: 48,
              semanticLabel: 'Pièce de crédit',
            ),
            const SizedBox(width: AreneTokens.space8),
            Expanded(
              child: Text(
                '${formatNumber(credits)} crédits',
                style: Theme.of(context).textTheme.displaySmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: AreneTokens.space12),
        Text(
          'Équivalent indicatif : ${formatNumber(credits)} FCFA',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: context.palette.secondaryText),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AreneTokens.space12),
        NeonButton(
          label: 'Recharger',
          onPressed: limitReached ? null : onRecharge,
        ),
        if (limitReached) ...[
          const SizedBox(height: AreneTokens.space8),
          const Text(
            'Tu as atteint ta limite du jour. Elle se remet à zéro à minuit.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AreneColors.error),
          ),
        ],
        const SizedBox(height: AreneTokens.space8),
        Text(
          'Paiement sécurisé par Google Play',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: context.palette.secondaryText),
        ),
      ],
    ),
  );
}

class _ShopBalance extends StatelessWidget {
  const _ShopBalance({required this.credits});

  final int credits;

  @override
  Widget build(BuildContext context) => AreneCard(
    padding: const EdgeInsets.symmetric(
      vertical: AreneTokens.space8,
      horizontal: AreneTokens.space12,
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          AreneImages.icones.pieceCredit,
          width: 32,
          height: 32,
          semanticLabel: 'Pièce de crédit',
        ),
        const SizedBox(width: AreneTokens.space8),
        Text(
          '${formatNumber(credits)} crédits',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    ),
  );
}

class _DailyLimitCard extends StatelessWidget {
  const _DailyLimitCard({
    required this.recharged,
    required this.limit,
    required this.onEdit,
  });

  final int recharged;
  final int limit;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) => AreneCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Plafond des recharges du jour',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            TextButton(onPressed: onEdit, child: const Text('Ajuster')),
          ],
        ),
        const SizedBox(height: AreneTokens.space4),
        Text(
          '${formatNumber(recharged)} / '
          '${formatNumber(limit)} FCFA',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: AreneTokens.space8),
        LinearProgressIndicator(
          value: limit == 0 ? 1 : (recharged / limit).clamp(0, 1),
          color: AreneColors.action,
          backgroundColor: context.palette.cardRelief,
          minHeight: 6,
        ),
      ],
    ),
  );
}

class _DailyLimitSummary extends StatelessWidget {
  const _DailyLimitSummary({required this.recharged, required this.limit});

  final int recharged;
  final int limit;

  @override
  Widget build(BuildContext context) => AreneCard(
    padding: const EdgeInsets.symmetric(
      horizontal: AreneTokens.space12,
      vertical: AreneTokens.space8,
    ),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Plafond recharges',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
            Text(
              '${formatNumber(recharged)} / '
              '${formatNumber(limit)} FCFA',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
        const SizedBox(height: AreneTokens.space6),
        LinearProgressIndicator(
          value: limit == 0 ? 1 : (recharged / limit).clamp(0, 1),
          color: AreneColors.action,
          backgroundColor: context.palette.cardRelief,
          minHeight: 4,
        ),
      ],
    ),
  );
}

class _WalletLink extends StatelessWidget {
  const _WalletLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AreneCard(
    padding: const EdgeInsets.symmetric(
      horizontal: AreneTokens.space12,
      vertical: AreneTokens.space4,
    ),
    child: Material(
      color: context.palette.card,
      borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
      child: ListTile(
        leading: Icon(icon, color: context.palette.icon),
        title: Text(label),
        trailing: Icon(
          Icons.chevron_right,
          color: context.palette.secondaryText,
        ),
        onTap: onTap,
      ),
    ),
  );
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({required this.transaction, this.onTap});

  final WalletTransaction transaction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    dense: true,
    contentPadding: EdgeInsets.zero,
    title: Text(transaction.description),
    subtitle: Text(
      '${_dateLabel(transaction.createdAt)} · Reçu ${transaction.receiptNumber}',
    ),
    onTap: onTap,
    trailing: Text(
      transaction.amountFcfa == 0
          ? 'Gratuit'
          : '${formatNumber(transaction.amountFcfa)} FCFA',
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: transaction.kind == WalletOperationKind.recharge
            ? AreneColors.success
            : AreneColors.gold,
      ),
    ),
  );
}

class WalletReceiptDialog extends StatelessWidget {
  const WalletReceiptDialog({super.key, required this.transaction});

  final WalletTransaction transaction;

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: context.palette.card,
    title: Text('Reçu ${transaction.receiptNumber}'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(transaction.description),
        const SizedBox(height: AreneTokens.space8),
        Text('Date : ${_dateLabel(transaction.createdAt)}'),
        Text('Montant : ${formatNumber(transaction.amountFcfa)} FCFA'),
        Text('Moyen : ${_paymentMethodLabel(transaction.paymentMethod)}'),
        const SizedBox(height: AreneTokens.space8),
        const Text('État : enregistré'),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Fermer'),
      ),
      FilledButton.icon(
        onPressed: () {
          SharePlus.instance.share(
            ShareParams(
              text: [
                'Reçu Arène ${transaction.receiptNumber}',
                transaction.description,
                '${formatNumber(transaction.amountFcfa)} FCFA',
                'Le ${_dateLabel(transaction.createdAt)}',
                'Moyen : ${_paymentMethodLabel(transaction.paymentMethod)}',
              ].join('\n'),
            ),
          );
        },
        icon: const Icon(Icons.share_outlined),
        label: const Text('Partager'),
      ),
    ],
  );
}

class WalletReceivedGiftReceiptDialog extends StatelessWidget {
  const WalletReceivedGiftReceiptDialog({super.key, required this.gift});

  final WalletReceivedGift gift;

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: context.palette.card,
    title: Text('Cadeau reçu · ${gift.receiptNumber}'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(gift.description),
        const SizedBox(height: AreneTokens.space8),
        Text('Date : ${_dateLabel(gift.createdAt)}'),
        Text('Valeur indicative : ${formatNumber(gift.amountFcfa)} FCFA'),
        Text('Énergie ajoutée : ${gift.energyGain} %'),
        const SizedBox(height: AreneTokens.space8),
        const Text('Cette valeur ne constitue pas un revenu retirable.'),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Fermer'),
      ),
      FilledButton.icon(
        onPressed: () {
          SharePlus.instance.share(
            ShareParams(
              text: [
                'Cadeau reçu sur Arène · ${gift.receiptNumber}',
                gift.description,
                '${formatNumber(gift.amountFcfa)} FCFA · '
                    '${_dateLabel(gift.createdAt)}',
              ].join('\n'),
            ),
          );
        },
        icon: const Icon(Icons.share_outlined),
        label: const Text('Partager'),
      ),
    ],
  );
}

class _ReceivedGiftRow extends StatelessWidget {
  const _ReceivedGiftRow({required this.gift, required this.onTap});

  final WalletReceivedGift gift;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    dense: true,
    contentPadding: EdgeInsets.zero,
    title: Text(gift.description),
    subtitle: Text(
      '${_dateLabel(gift.createdAt)} · Reçu ${gift.receiptNumber}',
    ),
    trailing: Text(
      '${formatNumber(gift.amountFcfa)} FCFA',
      style: Theme.of(context).textTheme.labelMedium,
    ),
    onTap: onTap,
  );
}

class _GiftTile extends StatelessWidget {
  const _GiftTile({required this.gift, required this.onTap});

  final ShopGift gift;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final glowColor = switch (gift.glowColor) {
      GiftGlowColor.orange => AreneColors.action,
      GiftGlowColor.blue => AreneColors.campB,
      GiftGlowColor.gold => AreneColors.gold,
    };
    final radius = BorderRadius.circular(AreneTokens.radiusCard);
    final animations = gift.lightsUpArena
        ? const {GlowImageAnimation.respire, GlowImageAnimation.reflet}
        : const <GlowImageAnimation>{};

    return Container(
      padding: const EdgeInsets.all(AreneTokens.space4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [context.palette.cardRelief, context.palette.card],
        ),
        border: Border.all(
          color: glowColor.withValues(alpha: gift.lightsUpArena ? .85 : .55),
        ),
        borderRadius: radius,
        boxShadow: gift.lightsUpArena
            ? [
                BoxShadow(
                  color: AreneColors.gold.withValues(alpha: .24),
                  blurRadius: 12,
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GlowImage(
                image: gift.image,
                size: 72,
                glowColor: glowColor,
                semanticLabel: gift.name,
                intensite: .9,
                animations: animations,
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  gift.shopLabel,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: AreneTokens.space2),
              Text(
                gift.priceFcfa == 0
                    ? 'Gratuit'
                    : '${formatNumber(gift.priceFcfa)} FCFA',
                maxLines: 1,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: context.palette.goldText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AreneTokens.space16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AreneColors.error),
          ),
          TextButton(onPressed: onRetry, child: const Text('Réessayer')),
        ],
      ),
    ),
  );
}

class CreatorEarningsPage extends ConsumerStatefulWidget {
  const CreatorEarningsPage({super.key});

  @override
  ConsumerState<CreatorEarningsPage> createState() =>
      _CreatorEarningsPageState();
}

class _CreatorEarningsPageState extends ConsumerState<CreatorEarningsPage> {
  var _requesting = false;

  @override
  Widget build(BuildContext context) {
    final earnings = ref.watch(creatorEarningsProvider);
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        title: const Text('Mes revenus'),
        leading: IconButton(
          tooltip: 'Retour',
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: earnings.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _LoadError(
          message: 'Impossible de charger tes revenus. Réessaie.',
          onRetry: () => ref.invalidate(creatorEarningsProvider),
        ),
        data: (snapshot) => ListView(
          padding: const EdgeInsets.all(AreneTokens.space16),
          children: [
            AreneCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Solde retirable',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AreneTokens.space8),
                  Text(
                    '${formatNumber(snapshot.balanceFcfa)} FCFA',
                    style: Theme.of(context).textTheme.displaySmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: AreneTokens.space8),
                  Text(
                    'Cachets de bataille et prix de saison.',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: context.palette.secondaryText),
                  ),
                  const SizedBox(height: AreneTokens.space12),
                  NeonButton(
                    label: _requesting
                        ? 'Demande en cours…'
                        : 'Demander un retrait',
                    onPressed: _requesting || snapshot.balanceFcfa < 1000
                        ? null
                        : () => _requestWithdrawal(snapshot.balanceFcfa),
                  ),
                  const SizedBox(height: AreneTokens.space8),
                  Text(
                    'Minimum : 1 000 FCFA · versement Mobile Money validé par la régie.',
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: context.palette.secondaryText),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AreneTokens.space16),
            Text('Historique', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AreneTokens.space8),
            if (snapshot.entries.isEmpty)
              const AreneCard(
                child: Text('Aucun revenu enregistré pour le moment.'),
              )
            else
              for (final entry in snapshot.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: AreneTokens.space8),
                  child: AreneCard(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(entry.description),
                      subtitle: Text(_dateLabel(entry.createdAt)),
                      trailing: Text(
                        '${formatNumber(entry.amountFcfa)} FCFA',
                        style: Theme.of(context).textTheme.labelLarge
                            ?.copyWith(color: context.palette.text),
                      ),
                    ),
                  ),
                ),
            if (snapshot.withdrawals.isNotEmpty) ...[
              const SizedBox(height: AreneTokens.space12),
              Text(
                'Demandes de retrait',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              for (final withdrawal in snapshot.withdrawals)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('${formatNumber(withdrawal.amountFcfa)} FCFA'),
                  subtitle: Text(
                    '${withdrawal.mobileNumber} · ${_withdrawalStatus(withdrawal.status)}',
                  ),
                  trailing: Text(_dateLabel(withdrawal.createdAt)),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _requestWithdrawal(int balanceFcfa) async {
    final amountController = TextEditingController(
      text: balanceFcfa.toString(),
    );
    final phoneController = TextEditingController();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.palette.card,
        title: const Text('Demander un retrait'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Montant en FCFA'),
            ),
            const SizedBox(height: AreneTokens.space8),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Numéro Mobile Money',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Envoyer la demande'),
          ),
        ],
      ),
    );
    final amount = int.tryParse(amountController.text.trim());
    final mobileNumber = phoneController.text.trim();
    amountController.dispose();
    phoneController.dispose();
    if (accepted != true || amount == null || !mounted) return;

    setState(() => _requesting = true);
    try {
      final repository = await ref.read(walletRepositoryProvider.future);
      await repository.requestWithdrawal(
        amountFcfa: amount,
        mobileNumber: mobileNumber,
        idempotencyKey: 'withdrawal-${DateTime.now().microsecondsSinceEpoch}',
      );
      ref.invalidate(creatorEarningsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Demande envoyée à la régie.')),
        );
      }
    } on Exception catch (error, stackTrace) {
      debugPrint('Échec de la demande de retrait : $error\n$stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('La demande n’a pas abouti. Réessaie.')),
        );
      }
    } finally {
      if (mounted) setState(() => _requesting = false);
    }
  }
}

String _dateLabel(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')}/${date.year}';

String _paymentMethodLabel(String? method) => switch (method) {
  'google_play' => 'Google Play',
  // D-009: the app never reveals the web recharge, even on a receipt.
  'fedapay' => 'Recharge',
  // D-041: never show a raw technical code.
  _ => 'Crédits Arène',
};

String _withdrawalStatus(String status) => switch (status) {
  'requested' => 'En attente',
  'validated' => 'Validé · paiement à venir',
  'paid' => 'Payé',
  'rejected' => 'Refusé',
  _ => status,
};
