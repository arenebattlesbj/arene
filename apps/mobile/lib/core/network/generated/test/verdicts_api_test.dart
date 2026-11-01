import 'package:test/test.dart';
import 'package:arene_api_client/arene_api_client.dart';


/// tests for VerdictsApi
void main() {
  final instance = AreneApiClient().getVerdictsApi();

  group(VerdictsApi, () {
    //Future<VerdictControllerGetBySource200Response> verdictControllerGet(String id) async
    test('test verdictControllerGet', () async {
      // TODO
    });

    //Future<VerdictControllerGetBySource200Response> verdictControllerGetBySource(String sourceType, String sourceId) async
    test('test verdictControllerGetBySource', () async {
      // TODO
    });

    //Future<BattleTruthResponse> verdictControllerTriggerBattleTruth(String battleId) async
    test('test verdictControllerTriggerBattleTruth', () async {
      // TODO
    });

  });
}
