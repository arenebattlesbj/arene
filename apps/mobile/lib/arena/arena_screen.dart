import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_embed_unity/flutter_embed_unity.dart';

import '../contracts/events.g.dart';
import '../theme.dart';

/// Objet et méthode de la passerelle côté Unity (apps/arena/Assets/Arena/Scripts/FlutterBridge.cs).
const _bridgeObject = 'FlutterBridge';
const _bridgeMethod = 'OnArenaEvent';

/// Envoie à l'arène un événement du contrat, tel que le serveur l'a émis.
/// Dans l'application finale, Flutter transmettra le JSON reçu du serveur sans le modifier.
void sendArenaEvent(Map<String, Object?> event) {
  ArenaEvent.fromJson(event); // refuse un événement hors contrat avant de l'envoyer
  sendToUnity(_bridgeObject, _bridgeMethod, jsonEncode(event));
}

/// Écran de bataille : l'arène Unity en plein écran, l'interface Flutter par-dessus.
/// Pour le test du sprint 1, il mesure le temps d'ouverture et affiche les images par seconde.
class ArenaScreen extends StatefulWidget {
  const ArenaScreen({super.key, required this.openedAt});

  /// Moment où le spectateur a demandé l'arène, pour mesurer le temps d'ouverture.
  final DateTime openedAt;

  @override
  State<ArenaScreen> createState() => _ArenaScreenState();
}

class _ArenaScreenState extends State<ArenaScreen> {
  Duration? _readyAfter;
  String _perf = 'Mesure en cours…';
  int _giftCount = 0;

  void _onMessageFromUnity(String data) {
    final message = jsonDecode(data) as Map<String, dynamic>;
    setState(() {
      switch (message['type']) {
        case 'ARENA_READY':
          _readyAfter = DateTime.now().difference(widget.openedAt);
        case 'ARENA_PERF':
          final fps = (message['fps'] as num).toStringAsFixed(0);
          _perf = '$fps i/s · pire image ${message['worstMs']} ms · ${message['tier']}';
      }
    });
  }

  void _sendLion(Side side) {
    _giftCount++;
    sendArenaEvent({
      'type': 'GIFT_CONFIRMED',
      'battleId': 'test-integration',
      'seq': _giftCount,
      'at': DateTime.now().toUtc().toIso8601String(),
      'giftId': 'test-$_giftCount',
      'side': side.value,
      'donorName': 'Koffi',
      'itemCode': 'LION_ROYAL',
      'giftTier': 'LEGENDARY',
      'energyGain': 3000,
    });
  }

  @override
  Widget build(BuildContext context) {
    final ready = _readyAfter;
    return Scaffold(
      body: Stack(
        children: [
          EmbedUnity(onMessageFromUnity: _onMessageFromUnity),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      IconButton.filledTonal(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back),
                        tooltip: 'Retour',
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _Chip(
                          ready == null
                              ? "Ouverture de l'arène…"
                              : 'Arène prête en ${(ready.inMilliseconds / 1000).toStringAsFixed(1)} s\n$_perf',
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(child: _LionButton(side: Side.a, onPressed: () => _sendLion(Side.a))),
                      const SizedBox(width: 8),
                      Expanded(child: _LionButton(side: Side.b, onPressed: () => _sendLion(Side.b))),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AreneColors.night.withValues(alpha: 0.8),
        border: Border.all(color: AreneColors.line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(padding: const EdgeInsets.all(10), child: Text(text, style: const TextStyle(fontSize: 13))),
    );
  }
}

/// Bouton ivoire, neutre entre les camps : le camp se lit à la pastille de couleur et au nom.
class _LionButton extends StatelessWidget {
  const _LionButton({required this.side, required this.onPressed});

  final Side side;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final (name, color) = side == Side.a ? ('Sèna', AreneColors.campA) : ('Bio', AreneColors.campB);
    return FilledButton(
      onPressed: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Text('Lion royal pour $name'),
          ],
        ),
      ),
    );
  }
}
