import 'package:test/test.dart';
import 'package:arene_api_client/arene_api_client.dart';


/// tests for DuelsQuotidiensApi
void main() {
  final instance = AreneApiClient().getDuelsQuotidiensApi();

  group(DuelsQuotidiensApi, () {
    //Future<Object> duelsControllerGet(String id) async
    test('test duelsControllerGet', () async {
      // TODO
    });

    //Future<DuelPageResponse> duelsControllerPage(num limit) async
    test('test duelsControllerPage', () async {
      // TODO
    });

    //Future<DuelsControllerPronostic201Response> duelsControllerPronostic(String id, PronosticDto pronosticDto) async
    test('test duelsControllerPronostic', () async {
      // TODO
    });

    //Future<VoteResponse> duelsControllerVote(String id, String idempotencyKey, VoteDto voteDto) async
    test('test duelsControllerVote', () async {
      // TODO
    });

  });
}
