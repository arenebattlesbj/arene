import 'package:test/test.dart';
import 'package:arene_api_client/arene_api_client.dart';


/// tests for GloireEtFlairApi
void main() {
  final instance = AreneApiClient().getGloireEtFlairApi();

  group(GloireEtFlairApi, () {
    //Future<GloryProfileResponse> gloryControllerProfile() async
    test('test gloryControllerProfile', () async {
      // TODO
    });

    //Future<JuryInvitationResultResponse> gloryControllerRespondToJuryInvitation(String invitationId, JuryResponseDto juryResponseDto) async
    test('test gloryControllerRespondToJuryInvitation', () async {
      // TODO
    });

    //Future gloryControllerSelectTitle(SelectTitleDto selectTitleDto) async
    test('test gloryControllerSelectTitle', () async {
      // TODO
    });

    //Future<TitleCatalogResponse> gloryControllerTitles() async
    test('test gloryControllerTitles', () async {
      // TODO
    });

  });
}
