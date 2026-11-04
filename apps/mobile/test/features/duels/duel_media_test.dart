import 'package:arene_mobile/features/duels/domain/duel.dart';
import 'package:arene_mobile/features/duels/presentation/duel_media.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
// Le faux lecteur utilise l’interface transitive de video_player.
// ignore: depend_on_referenced_packages
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

void main() {
  late VideoPlayerPlatform previousPlatform;
  late _FakeVideoPlayerPlatform platform;

  setUp(() {
    previousPlatform = VideoPlayerPlatform.instance;
    platform = _FakeVideoPlayerPlatform();
    VideoPlayerPlatform.instance = platform;
  });

  tearDown(() {
    VideoPlayerPlatform.instance = previousPlatform;
  });

  testWidgets('préserve l’affichage des images des candidats', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DuelMedia(
            initial: 'A',
            camp: DuelCamp.a,
            mediaType: DuelMediaType.image,
            imageUrl: 'https://media.arene.test/photo.jpg',
          ),
        ),
      ),
    );

    expect(find.byType(Image), findsOneWidget);
    expect(find.text('A'), findsNothing);
  });

  testWidgets('ne prépare pas la lecture vidéo avant le toucher', (
    tester,
  ) async {
    final group = DuelMediaPlaybackGroup();
    addTearDown(group.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DuelMedia(
            initial: 'A',
            camp: DuelCamp.a,
            mediaType: DuelMediaType.video,
            videoUrl: 'https://media.arene.test/video.mp4',
            candidateId: 'candidate-a',
            playbackGroup: group,
          ),
        ),
      ),
    );

    expect(find.text('Lire la vidéo'), findsOneWidget);
    expect(platform.createCount, 0);
    expect(group.isActive('candidate-a'), isFalse);
  });

  testWidgets(
    'démarre la vidéo au toucher et met en pause le candidat précédent',
    (tester) async {
      final group = DuelMediaPlaybackGroup();
      addTearDown(group.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                Expanded(
                  child: DuelMedia(
                    initial: 'A',
                    camp: DuelCamp.a,
                    mediaType: DuelMediaType.video,
                    videoUrl: 'https://media.arene.test/video-a.mp4',
                    candidateId: 'candidate-a',
                    playbackGroup: group,
                  ),
                ),
                Expanded(
                  child: DuelMedia(
                    initial: 'B',
                    camp: DuelCamp.b,
                    mediaType: DuelMediaType.video,
                    videoUrl: 'https://media.arene.test/video-b.mp4',
                    candidateId: 'candidate-b',
                    playbackGroup: group,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.text('Lire la vidéo').first);
      await tester.pumpAndSettle();
      expect(group.isActive('candidate-a'), isTrue);
      expect(platform.playingPlayers, {0});

      await tester.tap(find.text('Lire la vidéo').last);
      await tester.pumpAndSettle();
      expect(group.isActive('candidate-b'), isTrue);
      expect(platform.playingPlayers, {1});
    },
  );

  testWidgets('affiche une erreur explicite si le lecteur échoue', (
    tester,
  ) async {
    platform.failInitialization = true;
    final group = DuelMediaPlaybackGroup();
    addTearDown(group.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DuelMedia(
            initial: 'A',
            camp: DuelCamp.a,
            mediaType: DuelMediaType.video,
            videoUrl: 'https://media.arene.test/video.mp4',
            candidateId: 'candidate-a',
            playbackGroup: group,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Lire la vidéo'));
    await tester.pumpAndSettle();

    expect(find.text('Une erreur est survenue. Réessaie.'), findsOneWidget);
  });

  testWidgets('refuse une URL vidéo non HTTPS', (tester) async {
    final group = DuelMediaPlaybackGroup();
    addTearDown(group.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DuelMedia(
            initial: 'A',
            camp: DuelCamp.a,
            mediaType: DuelMediaType.video,
            videoUrl: 'http://media.arene.test/video.mp4',
            candidateId: 'candidate-a',
            playbackGroup: group,
          ),
        ),
      ),
    );

    expect(find.text('Une erreur est survenue. Réessaie.'), findsOneWidget);
    expect(platform.createCount, 0);
  });

  testWidgets('signale une URL vidéo absente', (tester) async {
    final group = DuelMediaPlaybackGroup();
    addTearDown(group.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DuelMedia(
            initial: 'A',
            camp: DuelCamp.a,
            mediaType: DuelMediaType.video,
            candidateId: 'candidate-a',
            playbackGroup: group,
          ),
        ),
      ),
    );

    expect(find.text('Une erreur est survenue. Réessaie.'), findsOneWidget);
    expect(platform.createCount, 0);
  });
}

class _FakeVideoPlayerPlatform extends VideoPlayerPlatform {
  var _nextPlayerId = 0;
  var createCount = 0;
  var failInitialization = false;
  final playingPlayers = <int>{};

  @override
  Future<void> init() async {}

  @override
  Future<int?> create(DataSource dataSource) async {
    createCount++;
    if (failInitialization) {
      throw PlatformException(code: 'test_failure');
    }
    return _nextPlayerId++;
  }

  @override
  Future<void> dispose(int playerId) async {
    playingPlayers.remove(playerId);
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => Stream.value(
    VideoEvent(
      eventType: VideoEventType.initialized,
      duration: const Duration(seconds: 8),
      size: const Size(640, 480),
    ),
  );

  @override
  Future<void> play(int playerId) async {
    playingPlayers.add(playerId);
  }

  @override
  Future<void> pause(int playerId) async {
    playingPlayers.remove(playerId);
  }

  @override
  Future<void> setLooping(int playerId, bool isLooping) async {}

  @override
  Future<void> setVolume(int playerId, double volume) async {}

  @override
  Future<void> seekTo(int playerId, Duration position) async {}

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}

  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;

  @override
  Widget buildView(int playerId) => const SizedBox.shrink();
}
