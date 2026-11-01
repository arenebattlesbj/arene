import 'package:test/test.dart';
import 'package:arene_api_client/arene_api_client.dart';


/// tests for FilPourToiApi
void main() {
  final instance = AreneApiClient().getFilPourToiApi();

  group(FilPourToiApi, () {
    //Future<FeedPageResponse> feedControllerPage(num limit) async
    test('test feedControllerPage', () async {
      // TODO
    });

  });
}
