import 'package:test/test.dart';
import 'package:arene_api_client/arene_api_client.dart';


/// tests for PortefeuilleApi
void main() {
  final instance = AreneApiClient().getPortefeuilleApi();

  group(PortefeuilleApi, () {
    //Future<WalletHistoryResponse> walletControllerHistory(num limit) async
    test('test walletControllerHistory', () async {
      // TODO
    });

    //Future<GiftPurchaseResponse> walletControllerPurchaseGift(GiftPurchaseDto giftPurchaseDto) async
    test('test walletControllerPurchaseGift', () async {
      // TODO
    });

    //Future<GooglePlayRechargeResponse> walletControllerRechargeWithGooglePlay(GooglePlayRechargeDto googlePlayRechargeDto) async
    test('test walletControllerRechargeWithGooglePlay', () async {
      // TODO
    });

    //Future<WalletControllerResponse> walletControllerSnapshot() async
    test('test walletControllerSnapshot', () async {
      // TODO
    });

  });
}
