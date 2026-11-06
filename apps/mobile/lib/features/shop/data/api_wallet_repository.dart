import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/network/arene_network_client.dart';
import '../domain/shop_gift.dart';
import '../domain/wallet.dart';

const _googlePlayProductId = String.fromEnvironment(
  'GOOGLE_PLAY_CREDITS_PRODUCT_ID',
  defaultValue: 'arene_credits_1000',
);

class ApiWalletRepository implements WalletRepository {
  ApiWalletRepository({
    required AreneNetworkClient client,
    InAppPurchase? store,
  }) : _store = store ?? InAppPurchase.instance {
    _client = client;
    _purchaseSubscription = _store.purchaseStream.listen(
      _onPurchases,
      onError: _onPurchaseStreamError,
    );
    unawaited(_restorePendingPurchases());
  }

  late final AreneNetworkClient _client;
  final InAppPurchase _store;
  final StreamController<void> _changes = StreamController<void>.broadcast();
  late final StreamSubscription<List<PurchaseDetails>> _purchaseSubscription;
  Completer<WalletTransaction>? _activeRecharge;
  String? _activeRechargeIdempotencyKey;
  final Map<String, Future<WalletTransaction>> _purchaseOperations = {};

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<WalletSnapshot> load() async {
    final response = await _request(
      () => _client.api.dio.get<dynamic>('/wallet'),
    );
    final data = _record(response.data);
    final inventory = _list(data['inventory'])
        .map(
          (item) => WalletInventoryItem(
            giftId: _string(item, 'giftId'),
            quantity: _integer(item, 'quantity'),
          ),
        )
        .toList(growable: false);
    final transactions = _list(data['transactions'])
        .map((row) => _walletTransaction(_record(row)))
        .toList(growable: false);
    final receivedGifts = _list(data['receivedGifts'])
        .map((row) {
          final item = _record(row);
          return WalletReceivedGift(
            receiptNumber: _string(item, 'receiptNumber'),
            giftId: _string(item, 'giftId'),
            description: _string(item, 'description'),
            amountFcfa: _integer(item, 'amountFcfa'),
            energyGain: _integer(item, 'energyGain'),
            createdAt: _date(item, 'createdAt'),
          );
        })
        .toList(growable: false);
    return WalletSnapshot(
      credits: _integer(data, 'credits'),
      dailyRechargedFcfa: _integer(data, 'dailyRechargedFcfa'),
      dailyRechargeLimitFcfa: _integer(data, 'dailyRechargeLimitFcfa'),
      inventory: inventory,
      transactions: transactions,
      receivedGifts: receivedGifts,
    );
  }

  @override
  Future<WalletTransaction> purchaseGift({
    required ShopGift gift,
    required String idempotencyKey,
  }) async {
    final response = await _request(
      () => _client.api.dio.post<dynamic>(
        '/wallet/gifts',
        data: {'giftId': gift.id, 'idempotencyKey': idempotencyKey},
        options: Options(headers: {'idempotency-key': idempotencyKey}),
      ),
    );
    final data = _record(response.data);
    final transaction = _walletTransaction(_record(data['transaction']));
    _changes.add(null);
    return transaction;
  }

  @override
  Future<WalletTransaction> rechargeCredits({
    required String packId,
    required String idempotencyKey,
  }) async {
    if (packId != 'credits-1000') {
      throw const ApiFailure('Ce pack de crédits n’existe pas.');
    }
    if (_activeRecharge != null) {
      throw const ApiFailure('Un achat Google Play est déjà en cours.');
    }
    if (!await _store.isAvailable()) {
      throw const ApiFailure('Google Play est momentanément indisponible.');
    }
    final products = await _store.queryProductDetails({_googlePlayProductId});
    if (products.error != null) {
      throw ApiFailure('Le pack Google Play n’a pas pu être chargé.');
    }
    final matches = products.productDetails
        .where((product) => product.id == _googlePlayProductId)
        .toList(growable: false);
    if (matches.length != 1) {
      throw const ApiFailure(
        'Le pack de crédits n’est pas disponible sur Google Play.',
      );
    }

    final completer = Completer<WalletTransaction>();
    _activeRecharge = completer;
    _activeRechargeIdempotencyKey = idempotencyKey;
    try {
      final started = await _store.buyConsumable(
        purchaseParam: PurchaseParam(productDetails: matches.single),
        autoConsume: false,
      );
      if (!started) {
        throw const ApiFailure('Google Play n’a pas démarré cet achat.');
      }
      return await completer.future;
    } finally {
      if (identical(_activeRecharge, completer)) {
        _activeRecharge = null;
        _activeRechargeIdempotencyKey = null;
      }
    }
  }

  @override
  Future<int> setDailyRechargeLimit({required int limitFcfa}) async {
    final response = await _request(
      () => _client.api.dio.patch<dynamic>(
        '/wallet/daily-limit',
        data: {'limitFcfa': limitFcfa},
      ),
    );
    final limit = _integer(_record(response.data), 'dailyRechargeLimitFcfa');
    _changes.add(null);
    return limit;
  }

  @override
  Future<CreatorEarningsSnapshot> loadCreatorEarnings() async {
    final response = await _request(
      () => _client.api.dio.get<dynamic>('/wallet/creator-earnings'),
    );
    final data = _record(response.data);
    return CreatorEarningsSnapshot(
      balanceFcfa: _integer(data, 'balanceFcfa'),
      entries: _list(data['entries'])
          .map((row) {
            final item = _record(row);
            return CreatorIncomeEntry(
              operation: _string(item, 'operation'),
              amountFcfa: _integer(item, 'amountFcfa'),
              balanceDeltaFcfa: _integer(item, 'balanceDeltaFcfa'),
              description: _string(item, 'description'),
              createdAt: _date(item, 'createdAt'),
            );
          })
          .toList(growable: false),
      withdrawals: _list(data['withdrawals'])
          .map((row) {
            final item = _record(row);
            return CreatorWithdrawal(
              amountFcfa: _integer(item, 'amountFcfa'),
              mobileNumber: _string(item, 'mobileNumber'),
              status: _string(item, 'status'),
              createdAt: _date(item, 'createdAt'),
            );
          })
          .toList(growable: false),
    );
  }

  @override
  Future<void> requestWithdrawal({
    required int amountFcfa,
    required String mobileNumber,
    required String idempotencyKey,
  }) async {
    await _request(
      () => _client.api.dio.post<dynamic>(
        '/wallet/withdrawals',
        data: {
          'amountFcfa': amountFcfa,
          'mobileNumber': mobileNumber,
          'idempotencyKey': idempotencyKey,
        },
        options: Options(headers: {'idempotency-key': idempotencyKey}),
      ),
    );
    _changes.add(null);
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.productID != _googlePlayProductId) continue;
      if (purchase.status == PurchaseStatus.error ||
          purchase.status == PurchaseStatus.canceled) {
        final active = _activeRecharge;
        if (active != null && !active.isCompleted) {
          active.completeError(
            ApiFailure(
              purchase.error?.message ??
                  'L’achat Google Play a été interrompu.',
            ),
          );
        }
        continue;
      }
      if (purchase.status != PurchaseStatus.purchased &&
          purchase.status != PurchaseStatus.restored) {
        continue;
      }
      try {
        final transaction = await _processPurchase(
          purchase,
          idempotencyKey: purchase.status == PurchaseStatus.purchased
              ? _activeRechargeIdempotencyKey
              : null,
        );
        final active = _activeRecharge;
        if (purchase.status == PurchaseStatus.purchased &&
            active != null &&
            !active.isCompleted) {
          active.complete(transaction);
        }
        _changes.add(null);
        if (purchase.pendingCompletePurchase) {
          await _store.completePurchase(purchase);
        }
      } on Exception catch (error, stackTrace) {
        debugPrint(
          'Échec de la vérification d’un achat Google Play : $error\n$stackTrace',
        );
        final active = _activeRecharge;
        if (purchase.status == PurchaseStatus.purchased &&
            active != null &&
            !active.isCompleted) {
          active.completeError(error, stackTrace);
        }
      }
    }
  }

  Future<WalletTransaction> _processPurchase(
    PurchaseDetails purchase, {
    String? idempotencyKey,
  }) {
    final token = purchase.verificationData.serverVerificationData;
    if (token.isEmpty || token.length > 4096) {
      throw const ApiFailure('Le reçu Google Play est invalide.');
    }
    final existing = _purchaseOperations[token];
    if (existing != null) return existing;

    final operation = _verifyPurchase(
      purchase,
      token,
      idempotencyKey: idempotencyKey,
    );
    _purchaseOperations[token] = operation;
    return operation.whenComplete(() => _purchaseOperations.remove(token));
  }

  Future<WalletTransaction> _verifyPurchase(
    PurchaseDetails purchase,
    String purchaseToken, {
    String? idempotencyKey,
  }) async {
    final requestKey = idempotencyKey ?? _newIdempotencyKey(purchase);
    final response = await _request(
      () => _client.api.dio.post<dynamic>(
        '/wallet/recharges/google-play',
        data: {
          'packId': 'credits-1000',
          'purchaseToken': purchaseToken,
          'idempotencyKey': requestKey,
        },
        options: Options(headers: {'idempotency-key': requestKey}),
      ),
    );
    final data = _record(response.data);
    return _walletTransaction(_record(data['transaction']));
  }

  String _newIdempotencyKey(PurchaseDetails purchase) {
    final orderId = purchase.purchaseID;
    if (orderId != null && orderId.length >= 8 && orderId.length <= 128) {
      return orderId;
    }
    final suffix = Random.secure().nextInt(1 << 32).toRadixString(16);
    return 'google-play-${DateTime.now().microsecondsSinceEpoch}-$suffix';
  }

  Future<void> _restorePendingPurchases() async {
    try {
      await _store.restorePurchases();
    } on Exception catch (error, stackTrace) {
      debugPrint(
        'La reprise des achats Google Play a échoué : $error\n$stackTrace',
      );
    }
  }

  void _onPurchaseStreamError(Object error, StackTrace stackTrace) {
    debugPrint('Le flux Google Play a échoué : $error\n$stackTrace');
    final active = _activeRecharge;
    if (active != null && !active.isCompleted) {
      active.completeError(
        ApiFailure('Google Play n’a pas confirmé l’achat.'),
        stackTrace,
      );
    }
  }

  Future<Response<dynamic>> _request(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }

  Future<void> dispose() async {
    await _purchaseSubscription.cancel();
    await _changes.close();
  }
}

WalletTransaction _walletTransaction(Map<String, dynamic> data) {
  final operation = _string(data, 'operation');
  return WalletTransaction(
    receiptNumber: _string(data, 'receiptNumber'),
    createdAt: _date(data, 'createdAt'),
    kind: operation == 'recharge'
        ? WalletOperationKind.recharge
        : WalletOperationKind.gift,
    description: _string(data, 'description'),
    amountFcfa: _integer(data, 'amountFcfa'),
    creditDelta: _integer(data, 'creditDelta'),
    paymentMethod: data['paymentMethod'] is String
        ? data['paymentMethod'] as String
        : null,
    giftId: data['giftId'] is String ? data['giftId'] as String : null,
  );
}

Map<String, dynamic> _record(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  throw const ApiFailure(
    'Le serveur a renvoyé une réponse portefeuille invalide.',
  );
}

List<dynamic> _list(dynamic value) {
  if (value is List<dynamic>) return value;
  throw const ApiFailure(
    'Le serveur a renvoyé une liste portefeuille invalide.',
  );
}

String _string(Map<String, dynamic> data, String key) {
  final value = data[key];
  if (value is String) return value;
  throw const ApiFailure(
    'Le serveur a renvoyé une réponse portefeuille invalide.',
  );
}

int _integer(Map<String, dynamic> data, String key) {
  final value = data[key];
  if (value is int) return value;
  throw const ApiFailure(
    'Le serveur a renvoyé une réponse portefeuille invalide.',
  );
}

DateTime _date(Map<String, dynamic> data, String key) {
  final value = data[key];
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed;
  }
  throw const ApiFailure(
    'Le serveur a renvoyé une date portefeuille invalide.',
  );
}
