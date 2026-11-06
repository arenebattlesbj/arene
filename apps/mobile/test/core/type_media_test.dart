import 'dart:typed_data';

import 'package:arene_mobile/core/media/type_media.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

List<int> _box(String brand) => [
  0,
  0,
  0,
  0x18,
  ...'ftyp'.codeUnits,
  ...brand.codeUnits,
];

void main() {
  test('reconnaît une vidéo Android sans extension par sa signature', () async {
    final file = XFile.fromData(
      Uint8List.fromList([..._box('isom'), 0, 0, 0, 0]),
      name: '1000012345',
    );
    expect(await detecterTypeMedia(file), (
      isVideo: true,
      contentType: 'video/mp4',
    ));
  });

  test('distingue MOV de MP4 comme le serveur', () {
    expect(typeMediaDepuisSignature(_box('qt  ')), (
      isVideo: true,
      contentType: 'video/quicktime',
    ));
    expect(typeMediaDepuisSignature(_box('mp42')), (
      isVideo: true,
      contentType: 'video/mp4',
    ));
  });

  test('reconnaît les photos et refuse un fichier inconnu', () {
    expect(typeMediaDepuisSignature([0xFF, 0xD8, 0xFF, 0xE0]), (
      isVideo: false,
      contentType: 'image/jpeg',
    ));
    expect(typeMediaDepuisSignature([0x89, 0x50, 0x4E, 0x47, 0x0D]), (
      isVideo: false,
      contentType: 'image/png',
    ));
    expect(
      typeMediaDepuisSignature([
        ...'RIFF'.codeUnits,
        0,
        0,
        0,
        0,
        ...'WEBP'.codeUnits,
      ]),
      (isVideo: false, contentType: 'image/webp'),
    );
    expect(typeMediaDepuisSignature('bonjour'.codeUnits), isNull);
  });

  test('préfère le type annoncé par Android, puis l’extension', () async {
    expect(
      await detecterTypeMedia(
        XFile.fromData(Uint8List(4), name: 'x', mimeType: 'video/mp4'),
      ),
      (isVideo: true, contentType: 'video/mp4'),
    );
    expect(
      await detecterTypeMedia(XFile('/storage/emulated/0/DCIM/clip.MOV')),
      (isVideo: true, contentType: 'video/quicktime'),
    );
  });
}
