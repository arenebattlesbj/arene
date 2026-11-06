import 'dart:async';

import '../domain/shop_gift.dart';
import '../domain/wallet.dart';

class FakeWalletRepository implements WalletRepository {
  FakeWalletRepository()
    : _today = _dateOnly(_now),
      _transactions = [
        WalletTransaction(
          receiptNumber: 'AR-0001',
          createdAt: _now,
          kind: WalletOperationKind.recharge,
          description: 'Recharge de crédits · Google Play',
          amountFcfa: 500,
          creditDelta: 500,
        ),
      ];

  static const rechargePackCredits = 1000;
  static const rechargePackPriceFcfa = 1000;
  static final _now = DateTime(2026, 11, 6);

  int _credits = 4250;
  int _dailyRechargedFcfa = 500;
  int _dailyLimitFcfa = dailySpendingLimitFcfa;
  int _creatorBalanceFcfa = 6000;
  final StreamController<void> _changes = StreamController<void>.broadcast();
  DateTime _today;
  final List<WalletTransaction> _transactions;
  final Map<
    String,
    ({
      WalletOperationKind kind,
      String productId,
      WalletTransaction transaction,
    })
  >
  _operations = {};

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<WalletSnapshot> load() async {
    _rollOverDay(_now);
    return _snapshot();
  }

  @override
  Future<WalletTransaction> purchaseGift({
    required ShopGift gift,
    required String idempotencyKey,
  }) async {
    _rollOverDay(_now);
    final existing = _operations[idempotencyKey];
    if (existing != null) {
      if (existing.kind != WalletOperationKind.gift ||
          existing.productId != gift.id) {
        throw StateError('Cette clé de paiement est déjà utilisée.');
      }
      return existing.transaction;
    }

    if (_credits < gift.creditCost) {
      throw StateError('Solde insuffisant pour ce cadeau.');
    }

    final transaction = _newTransaction(
      kind: WalletOperationKind.gift,
      productId: gift.id,
      description: gift.name,
      amountFcfa: gift.priceFcfa,
      creditDelta: -gift.creditCost,
      giftId: gift.id,
    );
    _credits += transaction.creditDelta;
    _appendOperation(idempotencyKey, gift.id, transaction);
    _changes.add(null);
    return transaction;
  }

  @override
  Future<WalletTransaction> rechargeCredits({
    required String packId,
    required String idempotencyKey,
  }) async {
    _rollOverDay(_now);
    if (packId != 'credits-1000') {
      throw ArgumentError('Ce pack de crédits n’existe pas.');
    }
    const credits = rechargePackCredits;
    const priceFcfa = rechargePackPriceFcfa;
    final productId = 'recharge-$credits-$priceFcfa';
    final existing = _operations[idempotencyKey];
    if (existing != null) {
      if (existing.kind != WalletOperationKind.recharge ||
          existing.productId != productId) {
        throw StateError('Cette clé de paiement est déjà utilisée.');
      }
      return existing.transaction;
    }

    _checkDailyRechargeLimit(priceFcfa);
    final transaction = _newTransaction(
      kind: WalletOperationKind.recharge,
      productId: productId,
      description: 'Recharge de $credits crédits · Google Play',
      amountFcfa: priceFcfa,
      creditDelta: credits,
    );
    _credits += credits;
    _dailyRechargedFcfa += priceFcfa;
    _appendOperation(idempotencyKey, productId, transaction);
    _changes.add(null);
    return transaction;
  }

  WalletSnapshot _snapshot() => WalletSnapshot(
    credits: _credits,
    dailyRechargedFcfa: _dailyRechargedFcfa,
    dailyRechargeLimitFcfa: _dailyLimitFcfa,
    transactions: _transactions,
  );

  WalletTransaction _newTransaction({
    required WalletOperationKind kind,
    required String productId,
    required String description,
    required int amountFcfa,
    required int creditDelta,
    String? giftId,
  }) {
    final number = _transactions.length + 1;
    final transaction = WalletTransaction(
      receiptNumber: 'AR-${number.toString().padLeft(4, '0')}',
      createdAt: _now,
      kind: kind,
      description: description,
      amountFcfa: amountFcfa,
      creditDelta: creditDelta,
      giftId: giftId,
    );
    _transactions.add(transaction);
    return transaction;
  }

  void _appendOperation(
    String key,
    String productId,
    WalletTransaction transaction,
  ) {
    _operations[key] = (
      kind: transaction.kind,
      productId: productId,
      transaction: transaction,
    );
  }

  void _checkDailyRechargeLimit(int amountFcfa) {
    if (_dailyRechargedFcfa + amountFcfa > _dailyLimitFcfa) {
      throw StateError(
        'Tu as atteint ta limite du jour. Elle se remet à zéro à minuit.',
      );
    }
  }

  @override
  Future<int> setDailyRechargeLimit({required int limitFcfa}) async {
    if (limitFcfa < 0 || limitFcfa > _dailyLimitFcfa) {
      throw StateError('La limite ne peut qu’être abaissée.');
    }
    _dailyLimitFcfa = limitFcfa;
    _changes.add(null);
    return _dailyLimitFcfa;
  }

  @override
  Future<CreatorEarningsSnapshot> loadCreatorEarnings() async =>
      CreatorEarningsSnapshot(
        balanceFcfa: _creatorBalanceFcfa,
        entries: [
          CreatorIncomeEntry(
            operation: 'battle_cachet',
            amountFcfa: 6000,
            balanceDeltaFcfa: 6000,
            description: 'Cachet de bataille',
            createdAt: _now,
          ),
        ],
        withdrawals: const [],
      );

  @override
  Future<void> requestWithdrawal({
    required int amountFcfa,
    required String mobileNumber,
    required String idempotencyKey,
  }) async {
    if (amountFcfa < 1000 || amountFcfa > _creatorBalanceFcfa) {
      throw StateError('Le solde retirable est insuffisant.');
    }
    _creatorBalanceFcfa -= amountFcfa;
    _changes.add(null);
  }

  void _rollOverDay(DateTime now) {
    final currentDay = _dateOnly(now);
    if (currentDay == _today) return;
    _today = currentDay;
    _dailyRechargedFcfa = 0;
  }

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);
}
