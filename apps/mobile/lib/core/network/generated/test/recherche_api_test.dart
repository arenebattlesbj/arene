import 'package:test/test.dart';
import 'package:arene_api_client/arene_api_client.dart';


/// tests for RechercheApi
void main() {
  final instance = AreneApiClient().getRechercheApi();

  group(RechercheApi, () {
    //Future<SearchControllerPage200Response> searchControllerPage(String q, { num limit, String cursor, String type }) async
    test('test searchControllerPage', () async {
      // TODO
    });

  });
}
