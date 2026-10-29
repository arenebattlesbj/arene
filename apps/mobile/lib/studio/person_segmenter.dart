import 'dart:async';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_selfie_segmentation/google_mlkit_selfie_segmentation.dart';

/// Ce que le détourage dit d'une image : le masque de la personne et les mesures du coach studio.
class PersonFrame {
  PersonFrame({
    required this.mask,
    required this.coverage,
    required this.centerX,
    required this.top,
    required this.brightness,
  });

  /// Blanc ; l'opacité de chaque pixel est la confiance qu'il appartient à la personne.
  final ui.Image mask;

  /// Part de l'image occupée par la personne, de 0 à 1.
  final double coverage;

  /// Centre horizontal de la personne, de 0 à 1 (image redressée, sans effet miroir).
  final double centerX;

  /// Haut de la tête, de 0 (bord haut) à 1.
  final double top;

  /// Luminosité moyenne de l'image, de 0 à 255.
  final double brightness;
}

/// Détoure la personne filmée avec ML Kit, une image à la fois (les images reçues pendant un calcul
/// sont ignorées : on garde toujours la plus récente).
class PersonSegmenter {
  final _segmenter = SelfieSegmenter(mode: SegmenterMode.stream, enableRawSizeMask: true);
  bool _busy = false;

  static const _orientations = {
    DeviceOrientation.portraitUp: 0,
    DeviceOrientation.landscapeLeft: 90,
    DeviceOrientation.portraitDown: 180,
    DeviceOrientation.landscapeRight: 270,
  };

  Future<PersonFrame?> process(CameraImage image, CameraDescription camera, DeviceOrientation orientation) async {
    if (_busy) return null;
    _busy = true;
    try {
      final input = _toInputImage(image, camera, orientation);
      if (input == null) return null;
      final mask = await _segmenter.processImage(input);
      if (mask == null) return null;
      return await _analyse(mask, _brightness(image));
    } finally {
      _busy = false;
    }
  }

  Future<void> close() => _segmenter.close();

  InputImage? _toInputImage(CameraImage image, CameraDescription camera, DeviceOrientation orientation) {
    final compensation = _orientations[orientation] ?? 0;
    final degrees = camera.lensDirection == CameraLensDirection.front
        ? (camera.sensorOrientation + compensation) % 360
        : (camera.sensorOrientation - compensation + 360) % 360;
    final rotation = InputImageRotationValue.fromRawValue(degrees);
    final format = InputImageFormatValue.fromRawValue(image.format.raw as int);
    if (rotation == null || format != InputImageFormat.nv21 || image.planes.length != 1) return null;
    final plane = image.planes.first;
    return InputImage.fromBytes(
      bytes: plane.bytes,
      metadata: InputImageMetadata(
        size: ui.Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format!,
        bytesPerRow: plane.bytesPerRow,
      ),
    );
  }

  /// Moyenne de la luminance (plan Y du NV21), un pixel sur 64.
  double _brightness(CameraImage image) {
    final bytes = image.planes.first.bytes;
    final count = image.width * image.height;
    var sum = 0, n = 0;
    for (var i = 0; i < count && i < bytes.length; i += 64) {
      sum += bytes[i];
      n++;
    }
    return n == 0 ? 0 : sum / n;
  }

  Future<PersonFrame> _analyse(SegmentationMask mask, double brightness) {
    final w = mask.width, h = mask.height, conf = mask.confidences;
    final pixels = Uint8List(w * h * 4);
    var inside = 0, sumX = 0.0, top = h;
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final i = y * w + x;
        final c = conf[i];
        // Bords adoucis : en dessous de 0,25 transparent, au-dessus de 0,75 opaque.
        final a = ((c - .25) / .5).clamp(0.0, 1.0);
        final p = i * 4;
        pixels[p] = 255;
        pixels[p + 1] = 255;
        pixels[p + 2] = 255;
        pixels[p + 3] = (a * 255).round();
        if (c > .5) {
          inside++;
          sumX += x;
          if (y < top) top = y;
        }
      }
    }
    final completer = Completer<PersonFrame>();
    ui.decodeImageFromPixels(pixels, w, h, ui.PixelFormat.rgba8888, (image) {
      completer.complete(PersonFrame(
        mask: image,
        coverage: inside / (w * h),
        centerX: inside == 0 ? .5 : sumX / inside / w,
        top: top / h,
        brightness: brightness,
      ));
    });
    return completer.future;
  }
}
