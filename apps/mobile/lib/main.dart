import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/network/certificats_racines.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await installerCertificatsRacines();
  await Firebase.initializeApp();
  runApp(const ProviderScope(child: AreneApp()));
}
