import 'package:test/test.dart';
import 'package:arene_api_client/arene_api_client.dart';


/// tests for DfisEntreCrateursApi
void main() {
  final instance = AreneApiClient().getDfisEntreCrateursApi();

  group(DfisEntreCrateursApi, () {
    //Future creatorChallengesControllerCreate(String targetId, String idempotencyKey, CreateCreatorChallengeDto createCreatorChallengeDto) async
    test('test creatorChallengesControllerCreate', () async {
      // TODO
    });

    //Future creatorChallengesControllerMine() async
    test('test creatorChallengesControllerMine', () async {
      // TODO
    });

    //Future creatorChallengesControllerRespond(String id, RespondCreatorChallengeDto respondCreatorChallengeDto) async
    test('test creatorChallengesControllerRespond', () async {
      // TODO
    });

  });
}
