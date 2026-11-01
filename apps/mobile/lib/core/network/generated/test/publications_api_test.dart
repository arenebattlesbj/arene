import 'package:test/test.dart';
import 'package:arene_api_client/arene_api_client.dart';


/// tests for PublicationsApi
void main() {
  final instance = AreneApiClient().getPublicationsApi();

  group(PublicationsApi, () {
    //Future<CommentResponse> postsControllerAddComment(String id, String idempotencyKey, CreateCommentDto createCommentDto) async
    test('test postsControllerAddComment', () async {
      // TODO
    });

    //Future<CommentPageResponse> postsControllerComments(String id, num limit) async
    test('test postsControllerComments', () async {
      // TODO
    });

    //Future<PostResponse> postsControllerCreate(String idempotencyKey, CreatePostDto createPostDto) async
    test('test postsControllerCreate', () async {
      // TODO
    });

    //Future<ContentPageResponse> postsControllerFeed(num limit) async
    test('test postsControllerFeed', () async {
      // TODO
    });

    //Future<PostResponse> postsControllerGet(String id) async
    test('test postsControllerGet', () async {
      // TODO
    });

    //Future<LikeResponse> postsControllerLike(String id) async
    test('test postsControllerLike', () async {
      // TODO
    });

    //Future<SaveResponse> postsControllerSave(String id) async
    test('test postsControllerSave', () async {
      // TODO
    });

    //Future<ContentPageResponse> postsControllerSaved(num limit) async
    test('test postsControllerSaved', () async {
      // TODO
    });

    //Future<LikeResponse> postsControllerUnlike(String id) async
    test('test postsControllerUnlike', () async {
      // TODO
    });

    //Future<SaveResponse> postsControllerUnsave(String id) async
    test('test postsControllerUnsave', () async {
      // TODO
    });

    //Future postsControllerWithdraw(String id) async
    test('test postsControllerWithdraw', () async {
      // TODO
    });

  });
}
