import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/arene_network_client_provider.dart';
import '../data/api_wallet_repository.dart';
import '../domain/wallet.dart';

final walletRepositoryProvider = FutureProvider<WalletRepository>((ref) async {
  final client = await ref.watch(areneNetworkClientProvider.future);
  final repository = ApiWalletRepository(client: client);
  ref.onDispose(() => unawaited(repository.dispose()));
  return repository;
});

final walletSnapshotProvider = FutureProvider<WalletSnapshot>((ref) async {
  final repository = await ref.watch(walletRepositoryProvider.future);
  final subscription = repository.changes.listen((_) => ref.invalidateSelf());
  ref.onDispose(() => unawaited(subscription.cancel()));
  return repository.load();
});

final creatorEarningsProvider = FutureProvider<CreatorEarningsSnapshot>((
  ref,
) async {
  final repository = await ref.watch(walletRepositoryProvider.future);
  return repository.loadCreatorEarnings();
});
