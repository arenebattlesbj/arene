import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:arene_mobile/core/network/arene_network_client.dart';
import 'package:arene_mobile/core/network/token_store.dart';
import 'package:arene_mobile/features/posts/data/api_post_repository.dart';
import 'package:arene_mobile/features/posts/data/post_repository.dart';
import 'package:arene_mobile/features/posts/domain/post.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryTokenStore implements TokenStore {
  @override
  Future<String?> readAccessToken() async => null;

  @override
  Future<String?> readRefreshToken() async => null;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {}

  @override
  Future<void> clear() async {}
}

class _TestAdapter implements HttpClientAdapter {
  _TestAdapter(this.respond);

  final Future<ResponseBody> Function(RequestOptions options) respond;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => respond(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(int status, Object body) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

AreneNetworkClient _client(HttpClientAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.arene.test'))
    ..httpClientAdapter = adapter;
  final refreshDio = Dio(BaseOptions(baseUrl: 'https://api.arene.test'));
  return AreneNetworkClient(
    baseUrl: 'https://api.arene.test',
    tokenStore: _MemoryTokenStore(),
    deviceKey: 'device-key-test',
    dio: dio,
    refreshDio: refreshDio,
  );
}

Map<String, Object?> _postJson({
  bool liked = false,
  bool saved = false,
  bool isMine = false,
  bool ownerFollowed = false,
  bool ownerVerified = true,
  String kind = 'normal',
  int? width = 1024,
  int? height = 1536,
}) => {
  'id': 'post-1',
  'ownerId': 'creator-1',
  'ownerName': 'Nova',
  'ownerAvatarUrl': null,
  'isMine': isMine,
  'ownerFollowed': ownerFollowed,
  'ownerVerified': ownerVerified,
  'body': 'Une publication',
  'kind': kind,
  'status': 'published',
  'visibility': 'public',
  'media': [
    {
      'mediaId': 'media-1',
      'mediaType': 'image',
      'width': width,
      'height': height,
      'variants': {'image': 'https://media.arene.test/photo'},
    },
  ],
  'likeCount': 3,
  'commentCount': 1,
  'liked': liked,
  'saved': saved,
  'createdAt': '2026-10-30T10:00:00.000Z',
};

Map<String, Object?> _storyJson({bool isMine = false}) => {
  'id': 'story-1',
  'ownerId': 'creator-1',
  'ownerName': 'Nova',
  'ownerAvatarUrl': null,
  'isMine': isMine,
  'status': 'published',
  'visibility': 'public',
  'media': [
    {
      'mediaId': 'story-media-1',
      'mediaType': 'image',
      'variants': {'image': 'https://media.arene.test/story'},
    },
  ],
  'viewed': false,
  'createdAt': '2026-10-30T10:00:00.000Z',
  'expiresAt': '2026-10-31T10:00:00.000Z',
};

Map<String, Object?> _commentJson({
  required String id,
  String? parentId,
  int replyCount = 0,
  int likeCount = 0,
  bool likedByMe = false,
  bool likedByPostAuthor = false,
  bool pinned = false,
}) => {
  'id': id,
  'postId': 'post-1',
  'parentId': parentId,
  'userId': 'creator-2',
  'authorName': 'Aïcha',
  'isMine': false,
  'body': 'Très belle photo.',
  'status': 'published',
  'createdAt': '2026-10-30T10:00:00.000Z',
  'replyCount': replyCount,
  'likeCount': likeCount,
  'likedByMe': likedByMe,
  'likedByPostAuthor': likedByPostAuthor,
  'pinned': pinned,
};

void main() {
  test('charge les publications et leurs médias depuis le serveur', () async {
    final repository = ApiPostRepository(
      Future.value(
        _client(
          _TestAdapter(
            (_) async => _jsonResponse(200, {
              'items': [_postJson()],
              'nextCursor': null,
            }),
          ),
        ),
      ),
    );

    await repository.loadPosts();

    expect(repository.posts, hasLength(1));
    expect(repository.posts.single.description, 'Une publication');
    expect(
      repository.posts.single.mediaAssets.single.imageUrl,
      'https://media.arene.test/photo',
    );
    expect(repository.posts.single.mediaAssets.single.width, 1024);
    expect(repository.posts.single.mediaAssets.single.height, 1536);
    expect(repository.posts.single.mediaAssets.single.displayAspectRatio, .8);
  });

  test(
    'borne les formats média au ratio portrait et paysage autorisé',
    () async {
      Future<Post> loadPost(int width, int height) async {
        final repository = ApiPostRepository(
          Future.value(
            _client(
              _TestAdapter(
                (_) async => _jsonResponse(200, {
                  'items': [_postJson(width: width, height: height)],
                  'nextCursor': null,
                }),
              ),
            ),
          ),
        );
        await repository.loadPosts();
        return repository.posts.single;
      }

      final portrait = await loadPost(1024, 1536);
      final landscape = await loadPost(1920, 1080);

      expect(portrait.mediaAssets.single.displayAspectRatio, .8);
      expect(
        landscape.mediaAssets.single.displayAspectRatio,
        closeTo(16 / 9, .001),
      );
    },
  );

  test('confirme le J’aime uniquement après la réponse serveur', () async {
    final requests = <RequestOptions>[];
    final repository = ApiPostRepository(
      Future.value(
        _client(
          _TestAdapter((request) async {
            requests.add(request);
            return _jsonResponse(
              200,
              request.path == '/posts'
                  ? {
                      'items': [_postJson()],
                      'nextCursor': null,
                    }
                  : {'postId': 'post-1', 'liked': true, 'likeCount': 4},
            );
          }),
        ),
      ),
    );
    await repository.loadPosts();

    expect(await repository.toggleLike('post-1'), isTrue);

    expect(requests.map((request) => request.path), [
      '/posts',
      '/posts/post-1/like',
    ]);
    expect(repository.findPost('post-1')?.likeCount, 4);
    expect(repository.findPost('post-1')?.isLiked, isTrue);
  });

  test(
    'affiche le profil public et l’état isMine sur les publications',
    () async {
      final repository = ApiPostRepository(
        Future.value(
          _client(
            _TestAdapter(
              (_) async => _jsonResponse(200, {
                'items': [_postJson(isMine: true)],
              }),
            ),
          ),
        ),
      );

      await repository.loadPosts();

      expect(repository.posts.single.creatorName, 'Nova');
      expect(repository.posts.single.isMine, isTrue);
      expect(repository.posts.single.creatorVerified, isTrue);
      expect(repository.posts.single.isFollowing, isFalse);
    },
  );

  test(
    'suit immédiatement tous les posts du créateur puis confirme le serveur',
    () async {
      final response = Completer<ResponseBody>();
      final secondPost = _postJson()..['id'] = 'post-2';
      final repository = ApiPostRepository(
        Future.value(
          _client(
            _TestAdapter((request) async {
              if (request.path == '/posts') {
                return _jsonResponse(200, {
                  'items': [_postJson(), secondPost],
                  'nextCursor': null,
                });
              }
              return response.future;
            }),
          ),
        ),
      );
      await repository.loadPosts();

      final following = repository.toggleFollow('post-1');
      expect(repository.findPost('post-1')?.isFollowing, isTrue);
      expect(repository.findPost('post-2')?.isFollowing, isTrue);
      response.complete(
        _jsonResponse(200, {'id': 'creator-1', 'isFollowing': true}),
      );

      expect(await following, isTrue);
      expect(repository.findPost('post-2')?.isFollowing, isTrue);
    },
  );

  test('annule le suivi optimiste quand le serveur refuse', () async {
    final repository = ApiPostRepository(
      Future.value(
        _client(
          _TestAdapter((request) async {
            if (request.path == '/posts') {
              return _jsonResponse(200, {
                'items': [_postJson()],
              });
            }
            return _jsonResponse(503, {'message': 'En panne'});
          }),
        ),
      ),
    );
    await repository.loadPosts();

    final following = repository.toggleFollow('post-1');
    expect(repository.findPost('post-1')?.isFollowing, isTrue);
    await expectLater(following, throwsA(isA<PostRepositoryException>()));
    expect(repository.findPost('post-1')?.isFollowing, isFalse);
  });

  test('annule le J’aime optimiste quand le serveur refuse', () async {
    final repository = ApiPostRepository(
      Future.value(
        _client(
          _TestAdapter((request) async {
            if (request.path == '/posts') {
              return _jsonResponse(200, {
                'items': [_postJson()],
              });
            }
            return _jsonResponse(503, {'message': 'En panne'});
          }),
        ),
      ),
    );
    await repository.loadPosts();

    final liking = repository.toggleLike('post-1');
    expect(repository.findPost('post-1')?.isLiked, isTrue);
    expect(repository.findPost('post-1')?.likeCount, 4);
    await expectLater(liking, throwsA(isA<PostRepositoryException>()));
    expect(repository.findPost('post-1')?.isLiked, isFalse);
    expect(repository.findPost('post-1')?.likeCount, 3);
  });

  test('affiche le vrai auteur du commentaire depuis le serveur', () async {
    final repository = ApiPostRepository(
      Future.value(
        _client(
          _TestAdapter(
            (_) async => _jsonResponse(200, {
              'items': [
                {
                  'id': 'comment-1',
                  'postId': 'post-1',
                  'userId': 'creator-2',
                  'authorName': 'Aïcha',
                  'isMine': false,
                  'body': 'Très belle photo.',
                  'status': 'published',
                  'createdAt': '2026-10-30T10:00:00.000Z',
                },
              ],
              'nextCursor': null,
            }),
          ),
        ),
      ),
    );

    await repository.loadComments('post-1');

    expect(repository.commentsFor('post-1').single.author, 'Aïcha');
    expect(repository.commentsFor('post-1').single.initial, 'A');
    expect(repository.commentsFor('post-1').single.isMine, isFalse);
  });

  test(
    'charge les pages de commentaires et de réponses depuis le serveur',
    () async {
      final requests = <RequestOptions>[];
      final repository = ApiPostRepository(
        Future.value(
          _client(
            _TestAdapter((request) async {
              requests.add(request);
              if (request.path == '/posts/post-1/comments') {
                return _jsonResponse(
                  200,
                  request.queryParameters['cursor'] == null
                      ? {
                          'items': [
                            _commentJson(
                              id: 'comment-1',
                              replyCount: 2,
                              likeCount: 4,
                              likedByPostAuthor: true,
                              pinned: true,
                            ),
                          ],
                          'nextCursor': 'comments-2',
                        }
                      : {
                          'items': [_commentJson(id: 'comment-2')],
                          'nextCursor': null,
                        },
                );
              }
              return _jsonResponse(
                200,
                request.queryParameters['cursor'] == null
                    ? {
                        'items': [
                          _commentJson(id: 'reply-1', parentId: 'comment-1'),
                        ],
                        'nextCursor': 'replies-2',
                      }
                    : {
                        'items': [
                          _commentJson(id: 'reply-2', parentId: 'comment-1'),
                        ],
                        'nextCursor': null,
                      },
              );
            }),
          ),
        ),
      );

      await repository.loadComments('post-1');
      final first = repository.commentsFor('post-1').single;
      expect(first.replyCount, 2);
      expect(first.likeCount, 4);
      expect(first.likedByPostAuthor, isTrue);
      expect(first.pinned, isTrue);
      expect(repository.hasMoreComments('post-1'), isTrue);

      await repository.loadMoreComments('post-1');
      expect(repository.commentsFor('post-1'), hasLength(2));
      expect(requests[1].queryParameters['cursor'], 'comments-2');

      await repository.loadReplies('post-1', 'comment-1');
      expect(repository.repliesFor('post-1', 'comment-1'), hasLength(1));
      expect(repository.hasMoreReplies('post-1', 'comment-1'), isTrue);
      await repository.loadMoreReplies('post-1', 'comment-1');
      expect(repository.repliesFor('post-1', 'comment-1'), hasLength(2));
      expect(requests.last.queryParameters['cursor'], 'replies-2');
    },
  );

  test(
    'un échec du J’aime restaure immédiatement les valeurs initiales',
    () async {
      final repository = ApiPostRepository(
        Future.value(
          _client(
            _TestAdapter((request) async {
              if (request.path == '/posts') {
                return _jsonResponse(200, {
                  'items': [_postJson()],
                  'nextCursor': null,
                });
              }
              if (request.path == '/posts/post-1/comments') {
                return _jsonResponse(200, {
                  'items': [_commentJson(id: 'comment-1', likeCount: 3)],
                  'nextCursor': null,
                });
              }
              return _jsonResponse(500, {'message': 'Erreur serveur'});
            }),
          ),
        ),
      );
      await repository.loadPosts();
      await repository.loadComments('post-1');

      await expectLater(
        repository.toggleCommentLike('post-1', 'comment-1'),
        throwsA(isA<PostRepositoryException>()),
      );

      final comment = repository.commentsFor('post-1').single;
      expect(comment.likedByMe, isFalse);
      expect(comment.likeCount, 3);
    },
  );

  test(
    'conserve le commentaire filtré de son auteur après relecture',
    () async {
      var isMine = true;
      final repository = ApiPostRepository(
        Future.value(
          _client(
            _TestAdapter(
              (_) async => _jsonResponse(200, {
                'items': [
                  {
                    'id': 'comment-pending',
                    'postId': 'post-1',
                    'userId': 'viewer-1',
                    'authorName': 'Aïcha',
                    'isMine': isMine,
                    'body': 'Commentaire filtré.',
                    'status': 'pending_moderation',
                    'createdAt': '2026-10-30T10:00:00.000Z',
                  },
                ],
                'nextCursor': null,
              }),
            ),
          ),
        ),
      );

      await repository.loadComments('post-1');

      expect(
        repository.commentsFor('post-1').single.status,
        'pending_moderation',
      );
      expect(repository.commentsFor('post-1').single.isMine, isTrue);

      isMine = false;
      await expectLater(
        repository.loadComments('post-1'),
        throwsA(isA<PostRepositoryException>()),
      );
    },
  );

  test(
    'ajoute en tête un commentaire en attente sans changer le compteur public',
    () async {
      final repository = ApiPostRepository(
        Future.value(
          _client(
            _TestAdapter((request) async {
              if (request.path == '/posts') {
                return _jsonResponse(200, {
                  'items': [_postJson()],
                  'nextCursor': null,
                });
              }
              return _jsonResponse(201, {
                'id': 'comment-new',
                'postId': 'post-1',
                'userId': 'viewer-1',
                'authorName': 'Aïcha',
                'isMine': true,
                'body': 'Très belle photo.',
                'status': 'pending_moderation',
                'createdAt': '2026-10-30T12:00:00.000Z',
              });
            }),
          ),
        ),
      );
      await repository.loadPosts();

      await repository.addComment('post-1', 'Très belle photo.');

      expect(repository.commentsFor('post-1').first.author, 'Aïcha');
      expect(
        repository.commentsFor('post-1').first.status,
        'pending_moderation',
      );
      expect(repository.findPost('post-1')?.commentCount, 1);
    },
  );

  test('charge les stories suivies avec le nom public et le bon drapeau propriétaire', () async {
    final repository = ApiPostRepository(
      Future.value(
        _client(
          _TestAdapter((request) async {
            expect(request.uri.queryParameters['followingOnly'], 'true');
            return _jsonResponse(200, {
              'items': [_storyJson(isMine: true)],
            });
          }),
        ),
      ),
    );

    await repository.loadStories(followingOnly: true);

    expect(repository.stories.single.creatorName, 'Nova');
    expect(repository.stories.single.isMine, isTrue);
  });

  test('préserve une liste vide renvoyée par le serveur', () async {
    final repository = ApiPostRepository(
      Future.value(
        _client(_TestAdapter((_) async => _jsonResponse(200, {'items': []}))),
      ),
    );

    await repository.loadPosts();

    expect(repository.posts, isEmpty);
  });

  test(
    'signale une erreur réseau au lieu de renvoyer un faux succès',
    () async {
      final repository = ApiPostRepository(
        Future.value(
          _client(
            _TestAdapter(
              (_) async => _jsonResponse(503, {'message': 'En panne'}),
            ),
          ),
        ),
      );

      await expectLater(
        repository.loadPosts(),
        throwsA(isA<PostRepositoryException>()),
      );
    },
  );

  test('refuse une publication vide sans appeler le serveur', () async {
    var requests = 0;
    final repository = ApiPostRepository(
      Future.value(
        _client(
          _TestAdapter((_) async {
            requests++;
            return _jsonResponse(200, {});
          }),
        ),
      ),
    );

    await expectLater(
      repository.publish(
        description: ' ',
        visibility: PostVisibility.everyone,
        mediaIds: const [],
      ),
      throwsA(isA<PostRepositoryException>()),
    );
    expect(requests, 0);
  });

  test('publie une mise à jour de photo avec son type', () async {
    RequestOptions? request;
    final repository = ApiPostRepository(
      Future.value(
        _client(
          _TestAdapter((options) async {
            request = options;
            return _jsonResponse(201, _postJson(kind: 'avatar_update'));
          }),
        ),
      ),
    );

    final post = await repository.publish(
      description: 'Nouvelle photo',
      visibility: PostVisibility.everyone,
      mediaIds: const ['media-1'],
      kind: PostKind.avatarUpdate,
    );

    expect(request?.path, '/posts');
    expect((request?.data as Map<String, Object?>)['kind'], 'avatar_update');
    expect(post.kind, PostKind.avatarUpdate);
  });

  test('envoie un signalement vers la modération', () async {
    RequestOptions? request;
    final repository = ApiPostRepository(
      Future.value(
        _client(
          _TestAdapter((options) async {
            request = options;
            return _jsonResponse(201, {'accepted': true});
          }),
        ),
      ),
    );

    await repository.reportContent(
      targetType: 'post',
      targetId: 'post-1',
      category: 'other',
    );

    expect(request?.path, '/moderation/reports');
    expect(request?.data, {
      'targetType': 'post',
      'targetId': 'post-1',
      'category': 'other',
    });
  });
}
