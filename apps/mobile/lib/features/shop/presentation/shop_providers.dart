import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/fake_wallet_repository.dart';
import '../domain/wallet.dart';

final walletRepositoryProvider = Provider<WalletRepository>(
  (ref) => FakeWalletRepository(),
);

final walletSnapshotProvider = FutureProvider<WalletSnapshot>(
  (ref) => ref.watch(walletRepositoryProvider).load(),
);
