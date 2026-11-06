import 'package:image_picker/image_picker.dart';

/// What a picked file really is, for the upload request.
typedef TypeMedia = ({bool isVideo, String contentType});

/// Android galleries often hand files without an extension (« 1000012345 »),
/// so the name alone is not enough. Order: the type Android announces, then the
/// extension, then the file signature (same rule as the server's probe:
/// an ISO media « ftyp » box with the « qt » brand is MOV, otherwise MP4).
/// Returns null when the file is not a supported photo or video.
Future<TypeMedia?> detecterTypeMedia(XFile file) async {
  final announced = _fromMimeType(file.mimeType);
  if (announced != null) return announced;
  final byName = _fromExtension(file.name) ?? _fromExtension(file.path);
  if (byName != null) return byName;
  try {
    final header = await file
        .openRead(0, 16)
        .fold<List<int>>(<int>[], (bytes, chunk) => bytes..addAll(chunk));
    return typeMediaDepuisSignature(header);
  } on Object {
    return null;
  }
}

/// Exposed for tests: detects the type from the first bytes of a file.
TypeMedia? typeMediaDepuisSignature(List<int> header) {
  bool at(int offset, List<int> expected) {
    if (header.length < offset + expected.length) return false;
    for (var index = 0; index < expected.length; index++) {
      if (header[offset + index] != expected[index]) return false;
    }
    return true;
  }

  if (at(0, const [0xFF, 0xD8, 0xFF])) {
    return (isVideo: false, contentType: 'image/jpeg');
  }
  if (at(0, const [0x89, 0x50, 0x4E, 0x47])) {
    return (isVideo: false, contentType: 'image/png');
  }
  if (at(0, 'RIFF'.codeUnits) && at(8, 'WEBP'.codeUnits)) {
    return (isVideo: false, contentType: 'image/webp');
  }
  if (at(4, 'ftyp'.codeUnits)) {
    return at(8, 'qt  '.codeUnits)
        ? (isVideo: true, contentType: 'video/quicktime')
        : (isVideo: true, contentType: 'video/mp4');
  }
  return null;
}

TypeMedia? _fromMimeType(String? mimeType) => switch (mimeType?.toLowerCase()) {
  'image/jpeg' || 'image/jpg' => (isVideo: false, contentType: 'image/jpeg'),
  'image/png' => (isVideo: false, contentType: 'image/png'),
  'image/webp' => (isVideo: false, contentType: 'image/webp'),
  'video/mp4' => (isVideo: true, contentType: 'video/mp4'),
  'video/quicktime' => (isVideo: true, contentType: 'video/quicktime'),
  _ => null,
};

TypeMedia? _fromExtension(String name) {
  final dot = name.lastIndexOf('.');
  if (dot < 0 || dot == name.length - 1) return null;
  return switch (name.substring(dot + 1).toLowerCase()) {
    'jpg' || 'jpeg' => (isVideo: false, contentType: 'image/jpeg'),
    'png' => (isVideo: false, contentType: 'image/png'),
    'webp' => (isVideo: false, contentType: 'image/webp'),
    'mp4' || 'm4v' => (isVideo: true, contentType: 'video/mp4'),
    'mov' => (isVideo: true, contentType: 'video/quicktime'),
    _ => null,
  };
}
