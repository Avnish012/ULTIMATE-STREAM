import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultimate_stream/main.dart';

void main() {
  testWidgets('affiche l’accueil Ultimate Stream au style cinéma', (tester) async {
    await tester.pumpWidget(const UltimateStreamApp());

    expect(find.text('ULTIMATE STREAM'), findsNWidgets(2));
    expect(find.text('Tout votre divertissement.\nAu même endroit.'), findsOneWidget);
    expect(find.text('Explorer'), findsOneWidget);
    expect(find.text('Votre serveur Plex'), findsOneWidget);
    expect(find.byTooltip('Rechercher'), findsOneWidget);
    expect(find.text('Connecter votre serveur Plex'), findsNothing);
  });

  testWidgets('ouvre les sections Films et Séries', (tester) async {
    await tester.pumpWidget(const UltimateStreamApp());

    await tester.tap(find.byIcon(Icons.movie_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Les films de votre serveur Plex apparaîtront ici lorsque le catalogue sera relié à l’application.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.live_tv_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Les séries et leurs épisodes apparaîtront ici après la connexion du catalogue.'), findsOneWidget);
  });

  testWidgets('ouvre une recherche dans le catalogue Plex', (tester) async {
    await tester.pumpWidget(const UltimateStreamApp());

    await tester.tap(find.byTooltip('Rechercher'));
    await tester.pumpAndSettle();

    expect(find.text('Rechercher'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(
      find.text('Aucun catalogue disponible. Vérifiez la connexion Plex.'),
      findsOneWidget,
    );
  });

  testWidgets('ouvre la section Nouveautés', (tester) async {
    await tester.pumpWidget(const UltimateStreamApp());

    await tester.tap(find.byIcon(Icons.new_releases_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Nouveautés'), findsNWidgets(2));
    expect(find.text('Les nouveautés de vos bibliothèques Plex apparaîtront ici après la connexion du catalogue.'), findsOneWidget);
  });
}
