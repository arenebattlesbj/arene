import 'dart:async';
import 'dart:io';

import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/features/notifications/presentation/moderation_rejection_page.dart';
import 'package:arene_mobile/features/posts/data/fake_post_repository.dart';
import 'package:arene_mobile/features/posts/data/post_repository.dart';
import 'package:arene_mobile/features/posts/presentation/post_pages.dart';
import 'package:arene_mobile/features/posts/presentation/post_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

import 'support/polices.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => chargerPolicesArene());

  testWidgets('publier, plusieurs et refus en deux thèmes', (tester) async {
    _setViewport(tester);
    for (final themeCase in <({ThemeData theme, String suffix})>[
      (theme: areneTheme(), suffix: ''),
      (theme: areneThemeClair(), suffix: '-clair'),
    ]) {
      await _pumpComposer(
        tester,
        repository: FakePostRepository(),
        theme: themeCase.theme,
        media: [_photo('publier-photo.png', 'publier.jpg')],
        description: '#mode #talent #duel',
      );
      await tester.pumpAndSettle();
      expect(find.text('Ajouter une position'), findsNothing);
      expect(find.textContaining('position'), findsNothing);
      expect(find.text('#mode'), findsOneWidget);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/publier${themeCase.suffix}.png'),
      );

      await _pumpComposer(
        tester,
        repository: FakePostRepository(),
        theme: themeCase.theme,
        media: [
          _photo('publier-photo.png', 'publier-1.jpg'),
          _photo('commentaires-media.png', 'publier-2.jpg'),
        ],
        description: 'Deux idées #mode',
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('post-composer-add-media')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('post-composer-remove-media-0')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('post-composer-remove-media-1')),
        findsOneWidget,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/publier-plusieurs${themeCase.suffix}.png'),
      );

      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: themeCase.theme,
          home: const ModerationRejectionPage(
            reason: 'Le texte ne respecte pas les règles de la communauté.',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Pourquoi ma publication a été refusée'),
        findsOneWidget,
      );
      expect(
        find.text('Le texte ne respecte pas les règles de la communauté.'),
        findsOneWidget,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/publication-refusee${themeCase.suffix}.png'),
      );
    }
  });

  testWidgets('les photos sélectionnées se retirent et la visibilité change', (
    tester,
  ) async {
    _setViewport(tester);
    await _pumpComposer(
      tester,
      repository: FakePostRepository(),
      media: [
        _photo('publier-photo.png', 'publier-1.jpg'),
        _photo('commentaires-media.png', 'publier-2.jpg'),
      ],
      description: '#mode #talent',
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('post-composer-remove-media-0')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('post-composer-media-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('post-composer-media-1')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('post-composer-visibility')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mes abonnés').last);
    await tester.pumpAndSettle();
    expect(find.text('Mes abonnés'), findsOneWidget);
  });

  testWidgets('affiche la progression réelle du téléversement', (tester) async {
    _setViewport(tester);
    final repository = _UploadProgressRepository();
    await _pumpComposer(
      tester,
      repository: repository,
      media: [_photo('publier-photo.png', 'publier.jpg')],
      description: 'Une photo #mode',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Publier'));
    await tester.pump();
    expect(find.text('Envoi du média 1/1'), findsOneWidget);
    expect(repository.onProgress, isNotNull);

    repository.onProgress!(25, 100);
    await tester.pump();
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      .25,
    );

    repository.uploadCompleter.complete(
      const UploadedMedia(id: 'media-1', status: 'ready'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Connexion interrompue.'), findsOneWidget);
  });

  testWidgets('explique qu’un média attend sa validation', (tester) async {
    _setViewport(tester);
    await _pumpComposer(
      tester,
      repository: _PendingModerationRepository(),
      media: [_photo('publier-photo.png', 'publier.jpg')],
      description: 'Une photo #mode',
    );

    await tester.tap(find.text('Publier'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Ton média attend sa validation. Tu pourras publier après son approbation.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('pending_moderation'), findsNothing);
  });
}

void _setViewport(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Future<void> _pumpComposer(
  WidgetTester tester, {
  required FakePostRepository repository,
  required List<XFile> media,
  String description = '',
  ThemeData? theme,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [postRepositoryProvider.overrideWith((ref) => repository)],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme ?? areneTheme(),
        home: PostComposerPage(
          initialMedia: media,
          initialDescription: description,
        ),
      ),
    ),
  );
  final pageContext = tester.element(find.byType(PostComposerPage));
  await tester.runAsync(() async {
    for (final file in media) {
      await precacheImage(MemoryImage(await file.readAsBytes()), pageContext);
    }
  });
  await tester.pumpAndSettle();
}

XFile _photo(String fixture, String name) => XFile.fromData(
  File('test/fixtures/$fixture').readAsBytesSync(),
  name: name,
  mimeType: 'image/png',
);

class _UploadProgressRepository extends FakePostRepository {
  final uploadCompleter = Completer<UploadedMedia>();
  MediaUploadProgress? onProgress;

  @override
  Future<UploadedMedia> uploadMedia(
    XFile file, {
    MediaUploadProgress? onProgress,
  }) {
    this.onProgress = onProgress;
    return uploadCompleter.future;
  }

  @override
  Future<UploadedMedia> refreshMedia(String mediaId) async {
    throw const PostRepositoryException('Connexion interrompue.');
  }
}

class _PendingModerationRepository extends FakePostRepository {
  @override
  Future<UploadedMedia> uploadMedia(
    XFile file, {
    MediaUploadProgress? onProgress,
  }) async => const UploadedMedia(id: 'media-pending', status: 'queued');

  @override
  Future<UploadedMedia> refreshMedia(String mediaId) async =>
      const UploadedMedia(id: 'media-pending', status: 'pending_moderation');
}
