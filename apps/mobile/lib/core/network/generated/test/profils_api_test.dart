import 'package:test/test.dart';
import 'package:arene_api_client/arene_api_client.dart';


/// tests for ProfilsApi
void main() {
  final instance = AreneApiClient().getProfilsApi();

  group(ProfilsApi, () {
    //Future<ProfileResponse> profilesControllerById(String id) async
    test('test profilesControllerById', () async {
      // TODO
    });

    //Future<ProfileResponse> profilesControllerFollow(String id) async
    test('test profilesControllerFollow', () async {
      // TODO
    });

    //Future<ProfileConnectionsPageResponse> profilesControllerFollowers(String id, num limit) async
    test('test profilesControllerFollowers', () async {
      // TODO
    });

    //Future<ProfileConnectionsPageResponse> profilesControllerFollowing(String id, num limit) async
    test('test profilesControllerFollowing', () async {
      // TODO
    });

    //Future<ProfileResponse> profilesControllerMe() async
    test('test profilesControllerMe', () async {
      // TODO
    });

    //Future<ProfileResponse> profilesControllerUnfollow(String id) async
    test('test profilesControllerUnfollow', () async {
      // TODO
    });

    //Future<ProfileResponse> profilesControllerUpdate(UpdateProfileDto updateProfileDto) async
    test('test profilesControllerUpdate', () async {
      // TODO
    });

  });
}
