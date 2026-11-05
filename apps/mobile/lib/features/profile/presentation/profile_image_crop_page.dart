import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/design/arene_palette.dart';

class ProfileImageCropPage extends StatefulWidget {
  const ProfileImageCropPage({
    required this.source,
    required this.square,
    super.key,
  });

  final XFile source;
  final bool square;

  @override
  State<ProfileImageCropPage> createState() => _ProfileImageCropPageState();
}

class _ProfileImageCropPageState extends State<ProfileImageCropPage> {
  final _cropKey = GlobalKey();
  Uint8List? _bytes;
  ui.Image? _image;
  Object? _loadError;
  double _zoom = 1;
  Offset _offset = Offset.zero;
  double _startZoom = 1;
  Offset _startOffset = Offset.zero;
  Offset _startFocalPoint = Offset.zero;

  double get _aspectRatio => widget.square ? 1 : 16 / 9;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  Future<void> _loadImage() async {
    try {
      final bytes = await widget.source.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final image = (await codec.getNextFrame()).image;
      codec.dispose();
      if (!mounted) {
        image.dispose();
        return;
      }
      setState(() {
        _bytes = bytes;
        _image = image;
      });
    } catch (error) {
      if (mounted) setState(() => _loadError = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final image = _image;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: Row(
          children: [
            IconButton(
              tooltip: 'Retour',
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back),
            ),
            Expanded(
              child: Text(
                widget.square ? 'Recadrer la photo' : 'Recadrer la couverture',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              tooltip: 'Choisir',
              onPressed: image == null ? null : () => _saveCrop(image),
              icon: const Icon(Icons.check),
            ),
          ],
        ),
      ),
      body: Center(
        child: _loadError != null
            ? const Text('Impossible d’ouvrir cette image.')
            : image == null
            ? const CircularProgressIndicator()
            : LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final height = (constraints.maxHeight - 80)
                      .clamp(1.0, constraints.maxHeight)
                      .toDouble();
                  final cropWidth = width < height * _aspectRatio
                      ? width
                      : height * _aspectRatio;
                  final cropSize = Size(cropWidth, cropWidth / _aspectRatio);
                  final fitScale = _fitScale(image, cropSize);
                  final imageSize = Size(
                    image.width * fitScale * _zoom,
                    image.height * fitScale * _zoom,
                  );
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ClipRect(
                        child: SizedBox.fromSize(
                          key: _cropKey,
                          size: cropSize,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onScaleStart: (details) {
                              _startZoom = _zoom;
                              _startOffset = _offset;
                              _startFocalPoint = details.localFocalPoint;
                            },
                            onScaleUpdate: (details) {
                              final nextZoom = (_startZoom * details.scale)
                                  .clamp(1.0, 4.0)
                                  .toDouble();
                              final center = Offset(
                                cropSize.width / 2,
                                cropSize.height / 2,
                              );
                              final imagePoint =
                                  (_startFocalPoint - center - _startOffset) /
                                  _startZoom;
                              final nextOffset =
                                  details.localFocalPoint -
                                  center -
                                  imagePoint * nextZoom;
                              final nextImageSize =
                                  imageSize * (nextZoom / _zoom);
                              setState(() {
                                _zoom = nextZoom;
                                _offset = _clampOffset(
                                  nextOffset,
                                  nextImageSize,
                                  cropSize,
                                );
                              });
                            },
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ColoredBox(
                                  color: context.palette.background,
                                  child: Stack(
                                    children: [
                                      Positioned(
                                        left:
                                            (cropSize.width - imageSize.width) /
                                                2 +
                                            _offset.dx,
                                        top:
                                            (cropSize.height -
                                                    imageSize.height) /
                                                2 +
                                            _offset.dy,
                                        width: imageSize.width,
                                        height: imageSize.height,
                                        child: Image.memory(
                                          _bytes!,
                                          fit: BoxFit.fill,
                                          gaplessPlayback: true,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IgnorePointer(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: context.palette.text,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text('Pince pour zoomer, glisse pour cadrer'),
                    ],
                  );
                },
              ),
      ),
    );
  }

  double _fitScale(ui.Image image, Size cropSize) => [
    cropSize.width / image.width,
    cropSize.height / image.height,
  ].reduce((a, b) => a > b ? a : b);

  Offset _clampOffset(Offset offset, Size imageSize, Size cropSize) => Offset(
    offset.dx
        .clamp(
          (cropSize.width - imageSize.width) / 2,
          (imageSize.width - cropSize.width) / 2,
        )
        .toDouble(),
    offset.dy
        .clamp(
          (cropSize.height - imageSize.height) / 2,
          (imageSize.height - cropSize.height) / 2,
        )
        .toDouble(),
  );

  Future<void> _saveCrop(ui.Image image) async {
    try {
      final cropBox = _cropKey.currentContext?.findRenderObject() as RenderBox?;
      if (cropBox == null) {
        throw StateError('La zone de recadrage est indisponible.');
      }
      final cropWidth = _aspectRatio == 1 ? 512 : 1280;
      final cropHeight = (cropWidth / _aspectRatio).round();
      final fitScale = _fitScale(
        image,
        Size(cropWidth.toDouble(), cropHeight.toDouble()),
      );
      final displaySize = Size(
        image.width * fitScale * _zoom,
        image.height * fitScale * _zoom,
      );
      final offset = _offset * (cropWidth / cropBox.size.width);
      final left = (cropWidth - displaySize.width) / 2 + offset.dx;
      final top = (cropHeight - displaySize.height) / 2 + offset.dy;
      final sourceRect = Rect.fromLTWH(
        -left / (fitScale * _zoom),
        -top / (fitScale * _zoom),
        cropWidth / (fitScale * _zoom),
        cropHeight / (fitScale * _zoom),
      );
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawImageRect(
        image,
        sourceRect,
        Rect.fromLTWH(0, 0, cropWidth.toDouble(), cropHeight.toDouble()),
        Paint()..filterQuality = FilterQuality.high,
      );
      final croppedImage = await recorder.endRecording().toImage(
        cropWidth,
        cropHeight,
      );
      final cropped = await croppedImage.toByteData(
        format: ui.ImageByteFormat.png,
      );
      croppedImage.dispose();
      if (cropped == null) {
        throw StateError('Impossible de préparer l’image recadrée.');
      }
      if (mounted) {
        Navigator.of(context).pop(
          XFile.fromData(
            cropped.buffer.asUint8List(),
            name: widget.square ? 'avatar.png' : 'couverture.png',
            mimeType: 'image/png',
          ),
        );
      }
    } catch (error, stackTrace) {
      debugPrint('Échec du recadrage de la photo : $error\n$stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible de recadrer cette image.')),
        );
      }
    }
  }
}
