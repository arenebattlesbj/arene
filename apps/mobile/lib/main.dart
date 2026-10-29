import 'package:flutter/material.dart';

import 'studio/studio_screen.dart';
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

/// Accueil provisoire des tests : une seule entrée, vers le Studio Arène.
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
              const Text('Test Studio Arène : tu filmes dans ta chambre, tu brilles dans l\'arène.',
                  style: TextStyle(color: AreneColors.muted)),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const StudioScreen())),
                child: const Padding(padding: EdgeInsets.all(14), child: Text('Ouvrir le Studio Arène')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
