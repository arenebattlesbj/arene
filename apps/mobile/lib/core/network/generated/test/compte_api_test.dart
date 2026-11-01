import 'package:test/test.dart';
import 'package:arene_api_client/arene_api_client.dart';

/// tests for CompteApi
void main() {
  final instance = AreneApiClient().getCompteApi();

  group(CompteApi, () {
    //Future meControllerMe() async
    test('test meControllerMe', () async {
      // TODO
    });
  });
}
