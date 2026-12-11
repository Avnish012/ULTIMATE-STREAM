import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultimate_stream/main.dart';

void main() {
  testWidgets('affiche l’accueil Ultimate Stream au style cinéma', (tester) async {
    await tester.view.setPhysicalSize(const Size(900, 900));
    await tester.view.setDevicePixelRatio(1);
    await tester.pumpWidget(const UltimateStreamApp());

    expect(find.text('ULTIMATE STREAM'), findsOneWidget);
    expect(find.text('Votre cinéma.\nVos règles.'), findsOneWidget);
    expect(find.text('Explorer Ultimate Stream'), findsOneWidget);
    expect(find.text('Votre serveur Plex'), findsOneWidget);
    expect(find.byTooltip('Rechercher'), findsOneWidget);
    expect(find.text('Connecter votre serveur Plex'), findsNothing);
  });

  testWidgets('ouvre les sections Films et Séries', (tester) async {
    await tester.view.setPhysicalSize(const Size(390, 844));
    await tester.view.setDevicePixelRatio(1);
    await tester.pumpWidget(const UltimateStreamApp());

    await tester.tap(find.byIcon(Icons.movie_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Les films de votre serveur Plex apparaîtront ici lorsque le catalogue sera relié à l’application.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.live_tv_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Les séries et leurs épisodes apparaîtront ici après la connexion du catalogue.'), findsOneWidget);
  });
}
