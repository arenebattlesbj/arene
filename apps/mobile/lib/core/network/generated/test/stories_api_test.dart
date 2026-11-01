import 'package:test/test.dart';
import 'package:arene_api_client/arene_api_client.dart';


/// tests for StoriesApi
void main() {
  final instance = AreneApiClient().getStoriesApi();

  group(StoriesApi, () {
    //Future<StoryResponse> storiesControllerCreate(String idempotencyKey, CreateStoryDto createStoryDto) async
    test('test storiesControllerCreate', () async {
      // TODO
    });

    //Future<StoryResponse> storiesControllerGet(String id) async
    test('test storiesControllerGet', () async {
      // TODO
    });

    //Future<StoryPageResponse> storiesControllerList(num limit) async
    test('test storiesControllerList', () async {
      // TODO
    });

    //Future storiesControllerReact(String id, StoryReactionDto storyReactionDto) async
    test('test storiesControllerReact', () async {
      // TODO
    });

    //Future storiesControllerView(String id) async
    test('test storiesControllerView', () async {
      // TODO
    });

    //Future storiesControllerWithdraw(String id) async
    test('test storiesControllerWithdraw', () async {
      // TODO
    });

    //Future storiesControllerWithdrawComment(String id) async
    test('test storiesControllerWithdrawComment', () async {
      // TODO
    });

  });
}
