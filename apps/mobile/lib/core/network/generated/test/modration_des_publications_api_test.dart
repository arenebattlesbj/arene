import 'package:test/test.dart';
import 'package:arene_api_client/arene_api_client.dart';


/// tests for ModrationDesPublicationsApi
void main() {
  final instance = AreneApiClient().getModrationDesPublicationsApi();

  group(ModrationDesPublicationsApi, () {
    //Future postsModerationControllerModerate(String kind, String id, ModerateContentDto moderateContentDto) async
    test('test postsModerationControllerModerate', () async {
      // TODO
    });

    //Future postsModerationControllerQueue(String kind, num limit) async
    test('test postsModerationControllerQueue', () async {
      // TODO
    });

  });
}
