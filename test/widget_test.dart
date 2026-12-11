import 'package:flutter_test/flutter_test.dart';
import 'package:ultimate_stream/main.dart';

void main() {
  testWidgets('affiche la page d’accueil Ultimate Stream', (tester) async {
    await tester.pumpWidget(const UltimateStreamApp());

    expect(find.text('ULTIMATE STREAM'), findsOneWidget);
    expect(find.text('Votre cinéma,\nà la maison.'), findsOneWidget);
    expect(find.text('Connecter votre serveur Plex'), findsOneWidget);
    expect(find.text('Films'), findsOneWidget);
    expect(find.text('Séries'), findsOneWidget);
  });
}
