import 'shop_gift.dart';

const dailySpendingLimitFcfa = 5000;

enum WalletOperationKind { gift, recharge }

class WalletTransaction {
  const WalletTransaction({
    required this.receiptNumber,
    required this.createdAt,
    required this.kind,
    required this.description,
    required this.amountFcfa,
    required this.creditDelta,
    this.paymentMethod,
    this.giftId,
  });

  final String receiptNumber;
  final DateTime createdAt;
  final WalletOperationKind kind;
  final String description;
  final int amountFcfa;
  final int creditDelta;
  final String? paymentMethod;
  final String? giftId;
}

class WalletSnapshot {
  WalletSnapshot({
    required this.credits,
    required this.dailyRechargedFcfa,
    required this.dailyRechargeLimitFcfa,
    required List<WalletTransaction> transactions,
    List<WalletInventoryItem> inventory = const [],
    List<WalletReceivedGift> receivedGifts = const [],
  }) : transactions = List.unmodifiable(transactions),
       inventory = List.unmodifiable(inventory),
       receivedGifts = List.unmodifiable(receivedGifts);

  final int credits;
  final int dailyRechargedFcfa;
  final int dailyRechargeLimitFcfa;
  final List<WalletTransaction> transactions;
  final List<WalletInventoryItem> inventory;
  final List<WalletReceivedGift> receivedGifts;

  List<WalletTransaction> get giftsSent => List.unmodifiable(
    transactions.where(
      (transaction) => transaction.kind == WalletOperationKind.gift,
    ),
  );
}

class WalletInventoryItem {
  const WalletInventoryItem({required this.giftId, required this.quantity});

  final String giftId;
  final int quantity;
}

class WalletReceivedGift {
  const WalletReceivedGift({
    required this.receiptNumber,
    required this.giftId,
    required this.description,
    required this.amountFcfa,
    required this.energyGain,
    required this.createdAt,
  });

  final String receiptNumber;
  final String giftId;
  final String description;
  final int amountFcfa;
  final int energyGain;
  final DateTime createdAt;
}

class CreatorEarningsSnapshot {
  CreatorEarningsSnapshot({
    required this.balanceFcfa,
    required List<CreatorIncomeEntry> entries,
    required List<CreatorWithdrawal> withdrawals,
  }) : entries = List.unmodifiable(entries),
       withdrawals = List.unmodifiable(withdrawals);

  final int balanceFcfa;
  final List<CreatorIncomeEntry> entries;
  final List<CreatorWithdrawal> withdrawals;
}

class CreatorIncomeEntry {
  const CreatorIncomeEntry({
    required this.operation,
    required this.amountFcfa,
    required this.balanceDeltaFcfa,
    required this.description,
    required this.createdAt,
  });

  final String operation;
  final int amountFcfa;
  final int balanceDeltaFcfa;
  final String description;
  final DateTime createdAt;
}

class CreatorWithdrawal {
  const CreatorWithdrawal({
    required this.amountFcfa,
    required this.mobileNumber,
    required this.status,
    required this.createdAt,
  });

  final int amountFcfa;
  final String mobileNumber;
  final String status;
  final DateTime createdAt;
}

abstract interface class WalletRepository {
  Stream<void> get changes;

  Future<WalletSnapshot> load();

  Future<WalletTransaction> purchaseGift({
    required ShopGift gift,
    required String idempotencyKey,
  });

  Future<WalletTransaction> rechargeCredits({
    required String packId,
    required String idempotencyKey,
  });

  Future<int> setDailyRechargeLimit({required int limitFcfa});

  Future<CreatorEarningsSnapshot> loadCreatorEarnings();

  Future<void> requestWithdrawal({
    required int amountFcfa,
    required String mobileNumber,
    required String idempotencyKey,
  });
}
