import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/design/arene_theme.dart';
import '../features/auth/auth_session_provider.dart';
import 'router.dart';

class AreneApp extends ConsumerStatefulWidget {
  const AreneApp({super.key, this.router});

  final GoRouter? router;

  @override
  ConsumerState<AreneApp> createState() => _AreneAppState();
}

class _AreneAppState extends ConsumerState<AreneApp> {
  late final GoRouter _router = widget.router ?? createAreneRouter();
  late final bool _ownsRouter = widget.router == null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(ref.read(authSessionProvider.notifier).restore());
    });
  }

  @override
  void dispose() {
    if (_ownsRouter) _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Arène',
      debugShowCheckedModeBanner: false,
      theme: areneTheme(),
      routerConfig: _router,
    );
  }
}
