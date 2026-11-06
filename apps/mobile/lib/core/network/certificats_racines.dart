import 'dart:io';

import 'package:flutter/services.dart';

/// Old Android (7.0 and below) does not know Let's Encrypt's root, which signs
/// the tunnel and most servers. Chrome ships its own roots, so the site opens
/// in the browser while the app fails. Trusting ISRG Root X1 in addition to the
/// system roots fixes every Dart HTTP client (API calls and network images).
Future<void> installerCertificatsRacines() async {
  try {
    final pem = await rootBundle.load('assets/certificats/isrg-root-x1.pem');
    final context = SecurityContext(withTrustedRoots: true);
    try {
      context.setTrustedCertificatesBytes(pem.buffer.asUint8List());
    } on TlsException {
      // Already known by the system (recent Android): nothing to add.
      return;
    }
    HttpOverrides.global = _CertificatsRacines(context);
  } on Object {
    // Never block the app start: recent devices work without it.
  }
}

class _CertificatsRacines extends HttpOverrides {
  _CertificatsRacines(this._context);

  final SecurityContext _context;

  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      super.createHttpClient(context ?? _context);
}
