import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultimate_stream/main.dart';

void main() {
  test('analyse correctement une playlist M3U', () {
    final channels = parseM3uPlaylist('''#EXTM3U\n#EXTINF:-1 tvg-logo="https://img.example/logo.png" group-title="Actualités",Info TV\nhttps://stream.example/live.m3u8\n#EXTINF:-1 group-title="Sport",Sport TV\nhttps://stream.example/sport.ts\n#EXTINF:-1,URL locale interdite\nfile:///etc/passwd\n''');
    expect(channels, hasLength(2));
    expect(channels.first['title'], 'Info TV');
    expect(channels.first['group'], 'Actualités');
    expect(channels.first['logo'], 'https://img.example/logo.png');
    expect(channels.last['url'], 'https://stream.example/sport.ts');
  });

  testWidgets('affiche l’accueil Ultimate Stream au style cinéma', (tester) async {
    await tester.pumpWidget(const UltimateStreamApp());

    expect(find.text('ULTIMATE STREAM'), findsNWidgets(2));
    expect(find.text('Tout votre divertissement.\nAu même endroit.'), findsOneWidget);
    expect(find.text('Explorer'), findsOneWidget);
    expect(find.text('Votre univers, en un seul endroit'), findsOneWidget);
    expect(find.byTooltip('Rechercher'), findsOneWidget);
  });

  testWidgets('ouvre les sections Films et Séries', (tester) async {
    await tester.pumpWidget(const UltimateStreamApp());

    await tester.tap(find.byIcon(Icons.movie_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Les films des add-ons activés apparaîtront ici.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.live_tv_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Les séries et leurs épisodes apparaîtront ici après activation d’un add-on.'), findsOneWidget);
  });

  testWidgets('ouvre une recherche dans le catalogue des add-ons', (tester) async {
    await tester.pumpWidget(const UltimateStreamApp());

    await tester.tap(find.byTooltip('Rechercher'));
    await tester.pumpAndSettle();

    expect(find.text('Rechercher'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(
      find.text('Aucun catalogue disponible. Activez un add-on compatible.'),
      findsOneWidget,
    );
  });

  testWidgets('ouvre la section Nouveautés', (tester) async {
    await tester.pumpWidget(const UltimateStreamApp());

    await tester.tap(find.byIcon(Icons.new_releases_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Nouveautés'), findsNWidgets(2));
    expect(find.text('Les nouveautés des add-ons activés apparaîtront ici.'), findsOneWidget);
  });
}
