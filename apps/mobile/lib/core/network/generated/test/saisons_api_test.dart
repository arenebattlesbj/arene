import 'package:test/test.dart';
import 'package:arene_api_client/arene_api_client.dart';


/// tests for SaisonsApi
void main() {
  final instance = AreneApiClient().getSaisonsApi();

  group(SaisonsApi, () {
    //Future seasonsControllerCredits(String id, num limit) async
    test('test seasonsControllerCredits', () async {
      // TODO
    });

    //Future seasonsControllerGet(String id) async
    test('test seasonsControllerGet', () async {
      // TODO
    });

    //Future seasonsControllerMatches(String id, num limit) async
    test('test seasonsControllerMatches', () async {
      // TODO
    });

    //Future seasonsControllerTribes(String id) async
    test('test seasonsControllerTribes', () async {
      // TODO
    });

  });
}
