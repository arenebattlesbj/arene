import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:arene_mobile/features/profile/presentation/profile_image_crop_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final crop in [
    (square: true, width: 512, height: 512),
    (square: false, width: 1280, height: 720),
  ]) {
    testWidgets(
      'recadre une ${crop.square ? 'photo carrée' : 'couverture large'}',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final source = await tester.runAsync(_testImage);
        expect(source, isNotNull);
        final selectedSource = source!;
        final result = Completer<XFile?>();
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () async {
                    result.complete(
                      await Navigator.of(context).push<XFile>(
                        MaterialPageRoute(
                          builder: (_) => ProfileImageCropPage(
                            source: selectedSource,
                            square: crop.square,
                          ),
                        ),
                      ),
                    );
                  },
                  child: const Text('Ouvrir'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Ouvrir'));
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(seconds: 1)),
        );
        await tester.pump(const Duration(seconds: 1));
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.text('Impossible d’ouvrir cette image.'), findsNothing);
        expect(
          find.text('Pince pour zoomer, glisse pour cadrer'),
          findsOneWidget,
        );

        await tester.tap(find.byIcon(Icons.check));
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pumpAndSettle();
        final cropped = await result.future.timeout(const Duration(seconds: 5));
        expect(cropped, isNotNull);
        expect(cropped!.mimeType, 'image/png');

        final codec = await tester.runAsync(
          () async => ui.instantiateImageCodec(
            Uint8List.fromList(await cropped.readAsBytes()),
          ),
        );
        expect(codec, isNotNull);
        final imageCodec = codec!;
        final frame = await tester.runAsync(() => imageCodec.getNextFrame());
        expect(frame, isNotNull);
        expect(frame!.image.width, crop.width);
        expect(frame.image.height, crop.height);
        frame.image.dispose();
        imageCodec.dispose();
      },
    );
  }
}

Future<XFile> _testImage() async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, 320, 180),
    Paint()..color = Colors.deepOrange,
  );
  final image = await recorder.endRecording().toImage(320, 180);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return XFile.fromData(
    bytes!.buffer.asUint8List(),
    name: 'source.png',
    mimeType: 'image/png',
  );
}
