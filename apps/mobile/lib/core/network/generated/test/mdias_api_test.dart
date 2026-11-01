import 'package:test/test.dart';
import 'package:arene_api_client/arene_api_client.dart';


/// tests for MdiasApi
void main() {
  final instance = AreneApiClient().getMdiasApi();

  group(MdiasApi, () {
    //Future<CompleteUploadResponse> mediaControllerComplete(String id) async
    test('test mediaControllerComplete', () async {
      // TODO
    });

    //Future<UploadUrlResponse> mediaControllerCreateUpload(String idempotencyKey, CreateMediaDto createMediaDto) async
    test('test mediaControllerCreateUpload', () async {
      // TODO
    });

    //Future<MediaStatusResponse> mediaControllerModerate(String id, ModerateMediaDto moderateMediaDto) async
    test('test mediaControllerModerate', () async {
      // TODO
    });

    //Future<ModerationPreviewResponse> mediaControllerModerationPreview(String id) async
    test('test mediaControllerModerationPreview', () async {
      // TODO
    });

    //Future<MediaStatusResponse> mediaControllerStatus(String id) async
    test('test mediaControllerStatus', () async {
      // TODO
    });

  });
}
