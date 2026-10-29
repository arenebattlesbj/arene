import 'package:flutter/material.dart';

import 'arena/arena_screen.dart';
import 'theme.dart';

void main() {
  runApp(const AreneApp());
}

class AreneApp extends StatelessWidget {
  const AreneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'Arène', theme: areneTheme(), home: const HomeScreen());
  }
}

/// Accueil provisoire du test d'intégration : une seule entrée, vers l'arène.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('ARÈNE', style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              const Text("Test d'intégration : l'arène Unity dans l'application.",
                  style: TextStyle(color: AreneColors.muted)),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => ArenaScreen(openedAt: DateTime.now())),
                ),
                child: const Padding(padding: EdgeInsets.all(14), child: Text("Entrer dans l'arène")),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
