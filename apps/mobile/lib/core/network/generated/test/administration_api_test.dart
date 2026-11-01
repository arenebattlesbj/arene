import 'package:test/test.dart';
import 'package:arene_api_client/arene_api_client.dart';

/// tests for AdministrationApi
void main() {
  final instance = AreneApiClient().getAdministrationApi();

  group(AdministrationApi, () {
    //Future creatorVerificationAdminControllerDecide(String id, Object body) async
    test('test creatorVerificationAdminControllerDecide', () async {
      // TODO
    });
  });
}
