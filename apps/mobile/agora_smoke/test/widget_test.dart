import 'package:arene_agora_smoke/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('affiche les champs de test et protège le certificat', (tester) async {
    await tester.pumpWidget(const AgoraSmokeApp());

    expect(find.text('Agora App ID'), findsOneWidget);
    expect(find.text('Jeton RTC temporaire'), findsOneWidget);
    expect(find.textContaining('Ne saisis jamais le certificat App'), findsOneWidget);
    expect(find.text('Rejoindre le canal'), findsOneWidget);
  });
}
