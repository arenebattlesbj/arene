import 'package:test/test.dart';
import 'package:arene_api_client/arene_api_client.dart';


/// tests for ModrationApi
void main() {
  final instance = AreneApiClient().getModrationApi();

  group(ModrationApi, () {
    //Future moderationControllerBlock(String userId) async
    test('test moderationControllerBlock', () async {
      // TODO
    });

    //Future moderationControllerDecide(String id, ModerationDecisionDto moderationDecisionDto) async
    test('test moderationControllerDecide', () async {
      // TODO
    });

    //Future<List<BlockResponse>> moderationControllerListBlocks() async
    test('test moderationControllerListBlocks', () async {
      // TODO
    });

    //Future moderationControllerReport(CreateReportDto createReportDto) async
    test('test moderationControllerReport', () async {
      // TODO
    });

    //Future moderationControllerReports(num limit) async
    test('test moderationControllerReports', () async {
      // TODO
    });

    //Future moderationControllerUnblock(String userId) async
    test('test moderationControllerUnblock', () async {
      // TODO
    });

  });
}
