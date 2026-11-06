import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/features/challenges/data/challenge_repository.dart';
import 'package:arene_mobile/features/challenges/data/fake_challenge_repository.dart';
import 'package:arene_mobile/features/challenges/domain/challenge.dart';
import 'package:arene_mobile/features/challenges/presentation/challenge_providers.dart';
import 'package:arene_mobile/features/challenges/presentation/challenge_flow_pages.dart';
import 'package:arene_mobile/features/challenges/presentation/challenges_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final now = DateTime(2026, 10, 29, 21);

void main() {
  test('le temps restant est calculé depuis l’heure de fin', () {
    final challenge = FlashChallenge(
      title: 'Ta meilleure danse sur Gbê',
      category: 'Défi flash',
      endsAt: now.add(const Duration(minutes: 7)),
    );

    expect(challenge.remainingLabel(now), 'Défi flash · 7 min');
    expect(
      challenge.remainingLabel(now.add(const Duration(minutes: 5, seconds: 1))),
      'Défi flash · 2 min',
    );
    expect(
      challenge.remainingLabel(now.add(const Duration(minutes: 7))),
      'Défi terminé · vote en cours',
    );
  });

  testWidgets('une quête achevée affiche une coche verte', (tester) async {
    final repository = FakeChallengeRepository(
      clock: () => now,
      flashEndsAt: now.add(const Duration(minutes: 7)),
    );
    await _pumpPage(tester, repository);

    expect(find.text('Voter'), findsOneWidget);
    expect(find.text('Pronostiquer'), findsOneWidget);
    expect(find.text('Partager'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.text('+flair et 1 gel de série'), findsOneWidget);
  });

  testWidgets('le camp est enregistré seulement après confirmation', (
    tester,
  ) async {
    final repository = FakeChallengeRepository(
      clock: () => now,
      flashEndsAt: now.add(const Duration(minutes: 7)),
    );
    await _pumpPage(tester, repository);
    await tester.scrollUntilVisible(
      find.text('Team Zinli'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Team Zinli'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Team Zinli'));
    await tester.pumpAndSettle();

    expect(find.text('Rejoindre Team Zinli'), findsOneWidget);
    expect(await repository.fetchJoinedCamp(), isNull);
    expect(find.byIcon(Icons.music_note), findsOneWidget);
    expect(find.byIcon(Icons.star), findsOneWidget);

    await tester.tap(find.text('Rejoindre Team Zinli'));
    await tester.pumpAndSettle();

    expect(await repository.fetchJoinedCamp(), ChallengeCamp.zinli);
    expect(find.text('Ton camp'), findsOneWidget);
  });

  testWidgets(
    'les réponses serveur vides ne sont pas remplacées par des exemples',
    (tester) async {
      await _pumpPage(tester, _ServerChallengeRepository());

      expect(
        find.text('Aucun défi n’est ouvert actuellement.'),
        findsOneWidget,
      );
      expect(
        find.text('Aucune quête disponible actuellement.'),
        findsOneWidget,
      );
      expect(
        find.text('Aucun rendez-vous photo n’est ouvert actuellement.'),
        findsOneWidget,
      );
      expect(
        find.text('Aucun camp n’est disponible cette semaine.'),
        findsOneWidget,
      );
      expect(find.text('Ta meilleure danse sur Gbê'), findsNothing);
      expect(find.text('+flair et 1 gel de série'), findsNothing);
    },
  );

  testWidgets('la réponse au défi flash est confirmée après son envoi', (
    tester,
  ) async {
    final repository = FakeChallengeRepository(clock: () => now);
    await _pumpFlowPage(
      tester,
      repository,
      ChallengeSubmissionPage(
        challengeId: 'flash-demo',
        pickVideo: ({required source}) async =>
            XFile.fromData(Uint8List.fromList([1, 2, 3]), name: 'danse.mp4'),
      ),
    );

    expect(find.text('Filmer une vidéo'), findsOneWidget);
    await tester.tap(find.text('Filmer une vidéo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Envoyer ma réponse'), findsOneWidget);
    await tester.tap(find.text('Envoyer ma réponse'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Ta réponse est envoyée'), findsOneWidget);
  });

  testWidgets(
    'une réponse encore en préparation peut être reprise sans nouvel envoi',
    (tester) async {
      final repository = _PendingChallengeRepository();
      await _pumpFlowPage(
        tester,
        repository,
        ChallengeSubmissionPage(
          challengeId: 'flash-demo',
          pickVideo: ({required source}) async =>
              XFile.fromData(Uint8List.fromList([1, 2, 3]), name: 'danse.mp4'),
        ),
      );

      await tester.tap(find.text('Filmer une vidéo'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Envoyer ma réponse'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.textContaining('Ta réponse est encore en préparation'),
        findsOneWidget,
      );
      expect(find.text('Vérifier ma réponse'), findsOneWidget);
      expect(repository.uploadCount, 1);

      await tester.tap(find.text('Vérifier ma réponse'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Ta réponse est envoyée'), findsOneWidget);
      expect(repository.uploadCount, 1);
    },
  );

  testWidgets('après la fermeture, relever le défi mène au vote', (
    tester,
  ) async {
    await _pumpFlowPage(
      tester,
      FakeChallengeRepository(clock: () => now, challengePhase: 'voting'),
      const ChallengeSubmissionPage(challengeId: 'flash-demo'),
    );

    expect(find.text('Les réponses sont fermées.'), findsOneWidget);
    expect(find.text('Aller voter'), findsOneWidget);
    expect(find.text('Envoyer ma réponse'), findsNothing);
  });

  testWidgets('le titre du défi flash tient sur deux lignes', (tester) async {
    await _pumpPage(tester, FakeChallengeRepository(clock: () => now));

    final titleFinder = find.text('Ta meilleure danse sur Gbê');
    final title = tester.widget<Text>(titleFinder);
    final fontSize = title.style?.fontSize ?? 0;
    final lineHeight = title.style?.height ?? 1;
    expect(
      tester.getSize(titleFinder).height,
      greaterThan(fontSize * lineHeight * 1.5),
    );
  });

  testWidgets('le rendez-vous du dimanche annonce le vote à 18 h', (
    tester,
  ) async {
    await _pumpPage(tester, FakeChallengeRepository(clock: () => now));
    await tester.scrollUntilVisible(
      find.text('Rendez-vous du dimanche · 18 h'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Rendez-vous du dimanche · 18 h'), findsOneWidget);
    expect(find.text('Ton plus beau coucher de soleil'), findsOneWidget);
  });

  testWidgets('le vote est enregistré sans afficher les voix des réponses', (
    tester,
  ) async {
    await _pumpFlowPage(
      tester,
      FakeChallengeRepository(clock: () => now, challengePhase: 'voting'),
      const ChallengeVotePage(challengeId: 'flash-demo'),
    );

    expect(find.text('Aïcha'), findsOneWidget);
    expect(find.text('Koffi'), findsOneWidget);
    expect(find.text('Voter pour cette réponse'), findsNWidgets(2));
    expect(find.textContaining('voix'), findsNothing);
    await tester.tap(find.text('Voter pour cette réponse').first);
    await tester.pumpAndSettle();
    expect(
      find.text('Ton vote est enregistré. Merci d’avoir fait vibrer l’arène.'),
      findsOneWidget,
    );
    expect(find.text('Voter pour cette réponse'), findsNothing);
  });

  testWidgets('un échec de participation ne confirme pas le choix localement', (
    tester,
  ) async {
    await _pumpPage(
      tester,
      _ServerChallengeRepository(failJoin: true, campAvailable: true),
    );
    await tester.scrollUntilVisible(
      find.text('Camp A serveur'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Camp A serveur'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rejoindre Camp A serveur'));
    await tester.pumpAndSettle();

    expect(find.text('Tu as rejoint Camp A serveur'), findsNothing);
    expect(find.text('Une erreur est survenue. Réessaie.'), findsOneWidget);
  });
}

class _PendingChallengeRepository extends FakeChallengeRepository {
  var uploadCount = 0;
  var _submissionAttempts = 0;

  @override
  Future<String> uploadMedia(
    XFile file, {
    void Function(int sent, int total)? onProgress,
  }) async {
    uploadCount += 1;
    return super.uploadMedia(file, onProgress: onProgress);
  }

  @override
  Future<void> submitChallenge(
    ActiveChallenge challenge, {
    required List<String> mediaIds,
    String? body,
  }) async {
    _submissionAttempts += 1;
    if (_submissionAttempts == 1) {
      throw const ChallengeRepositoryException(
        'Ta réponse est encore en préparation. Réessaie dans un instant.',
        canResume: true,
      );
    }
  }
}

Future<void> _pumpFlowPage(
  WidgetTester tester,
  ChallengeRepository repository,
  Widget page,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [challengeRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: areneTheme(),
        home: page,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpPage(
  WidgetTester tester,
  ChallengeRepository repository,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [challengeRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: areneTheme(),
        home: ChallengesPage(clock: () => now),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _ServerChallengeRepository implements ChallengeRepository {
  _ServerChallengeRepository({
    this.failJoin = false,
    this.campAvailable = false,
  });

  final bool failJoin;
  final bool campAvailable;

  @override
  Future<DailyChallenges> fetchDailyChallenges() async => const DailyChallenges(
    quests: [],
    activeChallenges: [],
    isServerData: true,
  );

  @override
  Future<ChallengeWeeklyCamp?> fetchCurrentCamp() async => !campAvailable
      ? null
      : ChallengeWeeklyCamp(
          weekStart: '2026-10-26',
          nameA: 'Camp A serveur',
          nameB: 'Camp B serveur',
          membersA: 10,
          membersB: 12,
          selectedSide: null,
          startsAt: DateTime.utc(2026, 10, 26),
          endsAt: DateTime.utc(2026, 11, 2),
        );

  @override
  Future<ChallengeCamp?> fetchJoinedCamp() async => null;

  @override
  Future<void> joinCamp(ChallengeCamp camp) async {
    if (failJoin) {
      throw const ChallengeRepositoryException('refus du serveur.');
    }
  }

  @override
  Future<String> createShareLink() async => 'https://arene.test/defis';

  @override
  Future<bool> openShareLink(String token) async => true;

  @override
  Future<String> uploadMedia(
    XFile file, {
    void Function(int sent, int total)? onProgress,
  }) async => 'media';

  @override
  Future<void> submitChallenge(
    ActiveChallenge challenge, {
    required List<String> mediaIds,
    String? body,
  }) async {}

  @override
  Future<ChallengeEntries> fetchEntries(String challengeId) async =>
      const ChallengeEntries(items: [], votedSubmissionId: null);

  @override
  Future<bool> voteForEntry(String challengeId, String submissionId) async =>
      true;

  @override
  Future<List<ChallengeWinner>> fetchWinners(String challengeId) async =>
      const [];
}
