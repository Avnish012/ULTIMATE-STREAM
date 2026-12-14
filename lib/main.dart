import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:material_ui/material_ui.dart' hide Column;
import 'package:flutter/widgets.dart' show Column;
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

const _apiBaseUrl = String.fromEnvironment('ULTIMATE_STREAM_API_URL');
const _apiKey = String.fromEnvironment('ULTIMATE_STREAM_API_KEY');

const _background = Color(0xFF080808);
const _surface = Color(0xFF171717);
const _muted = Color(0xFFAAAAAA);
const _red = Color(0xFFE50914);
final ValueNotifier<int> _playerControlsHideDelaySeconds = ValueNotifier<int>(4);
final ValueNotifier<String> _appLanguageCode = ValueNotifier<String>('fr');

String _t(String key) {
  const values = <String, Map<String, String>>{
    'fr': {
      'search': 'Rechercher', 'back': 'Retour', 'audio': 'Audio', 'subtitles': 'Sous-titres', 'speed': 'Vitesse de lecture', 'normal': 'Normale', 'reload': 'Recharger', 'loading_stream': 'Connexion au flux…', 'playback_unavailable': 'Lecture indisponible', 'retry': 'Réessayer', 'reconnecting': 'Reconnexion au flux…',
      'home': 'Accueil', 'films': 'Films', 'series': 'Séries', 'sports': 'Sports', 'new': 'Nouveautés', 'my_list': 'Ma liste',
      'profiles': 'Profils', 'profiles_help': 'Créer, sélectionner ou renommer un profil sur cet appareil',
      'iptv': 'Playlists IPTV', 'iptv_help': 'Importer et parcourir vos fichiers M3U / M3U8',
      'history': 'Historique de lecture', 'history_help': 'Reprendre vos films et séries',
      'addons': 'Paramètres et Add-ons', 'addons_help': 'Gérer les extensions du catalogue',
      'settings': 'Paramètres', 'settings_help': 'Régler le comportement du lecteur',
      'app_settings': 'Paramètres de l’application', 'video_player': 'Lecteur vidéo',
      'hide_delay_help': 'Délai avant le masquage automatique des commandes pendant la lecture.',
      'hide_after': 'Masquer les commandes après', 'close': 'Fermer',
      'search_channel': 'Rechercher une chaîne…', 'import_playlist': 'Importer une playlist',
      'no_playlist': 'Aucune playlist importée', 'no_playlist_help': 'Importez un fichier .m3u ou .m3u8 depuis votre appareil. Les chaînes seront conservées localement.',
      'history_empty': 'Votre historique est vide', 'history_empty_help': 'Les films et séries regardés apparaîtront ici.',
      'language': 'Langue de l’application', 'french': 'Français', 'english': 'English', 'creole': 'Kreol Morisien',
    },
    'en': {
      'search': 'Search', 'back': 'Back', 'audio': 'Audio', 'subtitles': 'Subtitles', 'speed': 'Playback speed', 'normal': 'Normal', 'reload': 'Reload', 'loading_stream': 'Connecting to stream…', 'playback_unavailable': 'Playback unavailable', 'retry': 'Retry', 'reconnecting': 'Reconnecting to stream…',
      'home': 'Home', 'films': 'Movies', 'series': 'Series', 'sports': 'Sports', 'new': 'New releases', 'my_list': 'My list',
      'profiles': 'Profiles', 'profiles_help': 'Create, select or rename a profile on this device',
      'iptv': 'IPTV playlists', 'iptv_help': 'Import and browse M3U / M3U8 files',
      'history': 'Watch history', 'history_help': 'Continue watching your movies and series',
      'addons': 'Settings & Add-ons', 'addons_help': 'Manage catalogue extensions',
      'settings': 'Settings', 'settings_help': 'Adjust player behaviour',
      'app_settings': 'App settings', 'video_player': 'Video player',
      'hide_delay_help': 'Time before player controls hide automatically during playback.',
      'hide_after': 'Hide controls after', 'close': 'Close',
      'search_channel': 'Search channels…', 'import_playlist': 'Import a playlist',
      'no_playlist': 'No playlist imported', 'no_playlist_help': 'Import an .m3u or .m3u8 file from your device. Channels are saved locally.',
      'history_empty': 'Your watch history is empty', 'history_empty_help': 'Movies and series you watch will appear here.',
      'language': 'App language', 'french': 'Français', 'english': 'English', 'creole': 'Mauritian Creole',
    },
    'mfe': {
      'search': 'Rodé', 'back': 'Retour', 'audio': 'Audio', 'subtitles': 'Soutit', 'speed': 'Vitess lektir', 'normal': 'Normal', 'reload': 'Rekarge', 'loading_stream': 'Pe konekte ar flux…', 'playback_unavailable': 'Lektir pa disponib', 'retry': 'Esey ankor', 'reconnecting': 'Pe rekonekte ar flux…',
      'home': 'Lakaz', 'films': 'Fil', 'series': 'Seri', 'sports': 'Sport', 'new': 'Nouvo', 'my_list': 'Mo lalis',
      'profiles': 'Profil', 'profiles_help': 'Kre enn profil, swazir li ouswa sanz so nom lor sa laparey-la',
      'iptv': 'Playlists IPTV', 'iptv_help': 'Enport ek get to bann fichier M3U / M3U8',
      'history': 'Listwar lektir', 'history_help': 'Kontign get to film ek seri',
      'addons': 'Paramet ek Add-ons', 'addons_help': 'Zere bann ekstansion katalog',
      'settings': 'Paramet', 'settings_help': 'Regl manier ki player fonksione',
      'app_settings': 'Paramet aplikasyon', 'video_player': 'Player video',
      'hide_delay_help': 'Komie letan avan ki bann kontrol player kasiet pandan lektir.',
      'hide_after': 'Kasiet bann kontrol apre', 'close': 'Ferme',
      'search_channel': 'Rod enn senn…', 'import_playlist': 'Enport enn playlist',
      'no_playlist': 'Pena playlist ki finn enporte', 'no_playlist_help': 'Enport enn fichier .m3u ouswa .m3u8 depi to laparey. Bann senn pou garde lor laparey-la.',
      'history_empty': 'To listwar lektir vid', 'history_empty_help': 'Bann film ek seri ki to get pou aparet isi.',
      'language': 'Langaz aplikasyon', 'french': 'Franse', 'english': 'Angle', 'creole': 'Kreol Morisien',
    },
  };
  return values[_appLanguageCode.value]?[key] ?? values['fr']![key] ?? key;
}


List<Map<String, String>> parseM3uPlaylist(String content) {
  final channels = <Map<String, String>>[];
  String title = '';
  String group = '';
  String logo = '';
  for (final rawLine in content.replaceAll('\r', '').split('\n')) {
    final line = rawLine.trim();
    if (line.isEmpty) continue;
    if (line.startsWith('#EXTINF:', 0)) {
      final comma = line.indexOf(',');
      title = comma >= 0 && comma < line.length - 1 ? line.substring(comma + 1).trim() : '';
      group = RegExp(r'group-title="([^"]*)"', caseSensitive: false).firstMatch(line)?.group(1) ?? '';
      logo = RegExp(r'tvg-logo="([^"]*)"', caseSensitive: false).firstMatch(line)?.group(1) ?? '';
      continue;
    }
    if (line.startsWith('#')) continue;
    final uri = Uri.tryParse(line);
    const schemes = {'http', 'https', 'rtmp', 'rtmps', 'rtsp', 'udp', 'rtp', 'srt', 'rist'};
    if (uri == null || !uri.hasAuthority || uri.host.isEmpty || !schemes.contains(uri.scheme.toLowerCase())) {
      title = ''; group = ''; logo = '';
      continue;
    }
    channels.add({
      'title': title.isEmpty ? uri.host : title,
      'group': group,
      'logo': logo.startsWith('https://') ? logo : '',
      'url': uri.toString(),
    });
    title = ''; group = ''; logo = '';
    if (channels.length >= 5000) break;
  }
  return channels;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
  MediaKit.ensureInitialized();
  try {
    final prefs = await SharedPreferences.getInstance();
    final language = prefs.getString('app_language_code') ?? 'fr';
    if (['fr', 'en', 'mfe'].contains(language)) _appLanguageCode.value = language;
  } catch (_) {}
  runApp(const UltimateStreamApp());
}

class UltimateStreamApp extends StatelessWidget {
  const UltimateStreamApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _red,
      brightness: Brightness.dark,
      surface: _surface,
    );
    return ValueListenableBuilder<String>(
      valueListenable: _appLanguageCode,
      builder: (context, language, _) {
    return MaterialApp(
      title: 'Ultimate Stream',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _background,
        focusColor: Colors.white24,
        hoverColor: Colors.white10,
        colorScheme: scheme,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: _background,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFF101010),
          indicatorColor: _red.withValues(alpha: 0.18),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            return TextStyle(
              color: states.contains(WidgetState.selected)
                  ? Colors.white
                  : _muted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            );
          }),
        ),
      ),
      home: FocusTraversalGroup(
        policy: ReadingOrderTraversalPolicy(),
        child: const HomeShell(),
      ),
    );
      },
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int selectedIndex = 0;
  int _profileRefreshKey = 0;

  List<NavigationDestination> get destinations => [
    NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home_rounded), label: _t('home')),
    NavigationDestination(icon: const Icon(Icons.movie_outlined), selectedIcon: const Icon(Icons.movie_rounded), label: _t('films')),
    NavigationDestination(icon: const Icon(Icons.live_tv_outlined), selectedIcon: const Icon(Icons.live_tv_rounded), label: _t('series')),
    NavigationDestination(icon: const Icon(Icons.sports_soccer_outlined), selectedIcon: const Icon(Icons.sports_soccer_rounded), label: _t('sports')),
    NavigationDestination(icon: const Icon(Icons.new_releases_outlined), selectedIcon: const Icon(Icons.new_releases_rounded), label: _t('new')),
    NavigationDestination(icon: const Icon(Icons.bookmark_border_rounded), selectedIcon: const Icon(Icons.bookmark_rounded), label: _t('my_list')),
  ];

  void _select(int index) => setState(() => selectedIndex = index);

  Future<void> _openSearch() async {
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (_) => _SearchDialog(
        onOpenDetails: (item) {
          Navigator.of(context).pop();
          _openDetailsPage(context, item);
        },
      ),
    );
  }

  void _showProfile() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _surface,
      builder: (sheetContext) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(_t('profiles')),
            subtitle: Text(_t('profiles_help')),
            onTap: () {
              Navigator.pop(sheetContext);
              showDialog<void>(context: context, builder: (_) => const _ProfileManagerDialog()).then((_) {
                if (mounted) setState(() => _profileRefreshKey++);
              });
            },
          ),
          ListTile(
            leading: const Icon(Icons.playlist_play_rounded),
            title: Text(_t('iptv')),
            subtitle: Text(_t('iptv_help')),
            onTap: () {
              Navigator.pop(sheetContext);
              Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const IptvPlaylistPage()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.history_rounded),
            title: Text(_t('history')),
            subtitle: Text(_t('history_help')),
            onTap: () {
              Navigator.pop(sheetContext);
              Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const WatchHistoryPage()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.extension_outlined),
            title: Text(_t('addons')),
            subtitle: Text(_t('addons_help')),
            onTap: () {
              Navigator.pop(sheetContext);
              showDialog<void>(context: context, builder: (_) => const _AddonsSettingsDialog());
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: Text(_t('settings')),
            subtitle: Text(_t('settings_help')),
            onTap: () {
              Navigator.pop(sheetContext);
              showDialog<void>(context: context, builder: (_) => const _AppSettingsDialog());
            },
          ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 850;
        final page = _buildPage(constraints.maxWidth);

        return Scaffold(
          body: Column(
            children: [
              _TopBar(
                showNavigation: isWide,
                selectedIndex: selectedIndex,
                onSelect: _select,
                onSearch: _openSearch,
                onProfile: _showProfile,
              ),
              Expanded(child: page),
            ],
          ),
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: _select,
                  destinations: destinations,
                ),
        );
      },
    );
  }

  Widget _buildPage(double width) {
    switch (selectedIndex) {
      case 1:
        return SourceCatalogPage(
          key: ValueKey('films-$_profileRefreshKey'),
          title: _t('films'),
          type: 'movie',
          emptyMessage:
              'Les films des add-ons activés apparaîtront ici.',
        );
      case 2:
        return SourceCatalogPage(
          key: ValueKey('series-$_profileRefreshKey'),
          title: _t('series'),
          type: 'show',
          emptyMessage:
              'Les séries et leurs épisodes apparaîtront ici après activation d’un add-on.',
        );
      case 3:
        return SportsPage(key: ValueKey('sports-$_profileRefreshKey'));
      case 4:
        return SourceCatalogPage(
          key: ValueKey('new-$_profileRefreshKey'),
          title: _t('new'),
          type: 'all',
          emptyMessage:
              'Les nouveautés des add-ons activés apparaîtront ici.',
        );
      case 5:
        return LibraryPage(
          key: ValueKey('library-$_profileRefreshKey'),
          title: 'Ma liste',
          subtitle: 'Gardez vos favoris à portée de main.',
          icon: Icons.bookmark_border_rounded,
          message:
              'Votre liste personnelle sera disponible lorsque les profils et les données du catalogue seront connectés.',
        );
      default:
        return HomePage(
          width: width,
          onExploreFilms: () => _select(1),
          onExploreSeries: () => _select(2),
          onOpenList: () => _select(5),
        );
    }
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.showNavigation,
    required this.selectedIndex,
    required this.onSelect,
    required this.onSearch,
    required this.onProfile,
  });

  final bool showNavigation;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onSearch;
  final VoidCallback onProfile;

  List<String> get labels => [_t('home'), _t('films'), _t('series'), _t('sports'), _t('new'), _t('my_list')];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      color: _background,
      child: Row(
        children: [
          const BrandMark(),
          if (showNavigation) ...[
            const SizedBox(width: 34),
            for (var i = 0; i < labels.length; i++)
              Padding(
                padding: const EdgeInsets.only(right: 22),
                child: TextButton(
                  onPressed: () => onSelect(i),
                  style: TextButton.styleFrom(
                    foregroundColor: selectedIndex == i ? Colors.white : _muted,
                  ),
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      fontWeight: selectedIndex == i
                          ? FontWeight.w800
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ),
          ],
          const Spacer(),
          IconButton(
            onPressed: onSearch,
            tooltip: _t('search'),
            icon: const Icon(Icons.search_rounded),
          ),
          IconButton(
            onPressed: onProfile,
            tooltip: 'Profil',
            icon: const CircleAvatar(
              radius: 15,
              backgroundColor: Color(0xFF343434),
              child: Icon(Icons.person, size: 19, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.width, required this.onExploreFilms, required this.onExploreSeries, required this.onOpenList});
  final double width;
  final VoidCallback onExploreFilms;
  final VoidCallback onExploreSeries;
  final VoidCallback onOpenList;
  @override State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Map<String, dynamic>>> _movies;
  late Future<List<Map<String, dynamic>>> _shows;
  @override void initState() { super.initState(); _movies = _load('movie'); _shows = _load('show'); _seasonal = _loadSeasonal(); }
  late Future<Map<String, dynamic>> _seasonal;
  Future<Map<String, dynamic>> _loadSeasonal() async {
    if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) return {};
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
      final request = await client.getUrl(Uri.parse('$base/api/app/seasonal-catalog'));
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set('X-Installation-Id', await _getInstallationId());
      request.headers.set('X-Profile-Key', await _getActiveProfileKey());
      final response = await request.close().timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return {};
      final decoded = jsonDecode(await response.transform(utf8.decoder).join());
      return decoded is Map ? Map<String, dynamic>.from(decoded) : {};
    } catch (_) {
      return {};
    } finally {
      client.close(force: true);
    }
  }

  Future<List<Map<String, dynamic>>> _load(String type) async {
    if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) return [];
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
    try {
      final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
      final items = <Map<String, dynamic>>[];
      final unifiedRequest = await client.getUrl(Uri.parse('$base/api/app/unified-catalog?type=$type'));
      unifiedRequest.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      unifiedRequest.headers.set(HttpHeaders.acceptHeader, 'application/json');
      unifiedRequest.headers.set('X-Installation-Id', await _getInstallationId());
      unifiedRequest.headers.set('X-Profile-Key', await _getActiveProfileKey());
      final unifiedResponse = await unifiedRequest.close().timeout(const Duration(seconds: 25));
      if (unifiedResponse.statusCode == 200) {
        final decoded = jsonDecode(await unifiedResponse.transform(utf8.decoder).join());
        final raw = decoded is Map ? decoded['items'] : null;
        if (raw is List) {
          items.addAll(raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)));
        }
      }
      return items;
    } catch (_) {
      return [];
    } finally {
      client.close(force: true);
    }
  }
  String? _image(Map<String, dynamic> item) {
    final poster = (item['posterUrl'] ?? '').toString();
    return poster.isEmpty ? null : poster;
  }
  String? _backdrop(Map<String, dynamic> item) {
    final backdrop = (item['backdropUrl'] ?? '').toString();
    return backdrop.isEmpty ? null : backdrop;
  }
  void _details(Map<String, dynamic> item) {
    _openDetailsPage(context, item);
  }
  @override Widget build(BuildContext context) {
    final horizontal = widget.width < 600 ? 16.0 : 34.0;
    return FutureBuilder<List<List<Map<String, dynamic>>>>(future: Future.wait([_movies, _shows]), builder: (context, snapshot) {
      final movies = snapshot.data != null && snapshot.data!.isNotEmpty ? snapshot.data![0] : <Map<String, dynamic>>[];
      final shows = snapshot.data != null && snapshot.data!.length > 1 ? snapshot.data![1] : <Map<String, dynamic>>[];
      final featured = movies.isNotEmpty ? movies.first : (shows.isNotEmpty ? shows.first : null);
      return SingleChildScrollView(key: const PageStorageKey<String>('home-scroll'), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (featured != null) _StreamingHero(item: featured, imageUrl: _backdrop(featured) ?? _image(featured), onDetails: () => _details(featured), onExplore: widget.onExploreFilms)
        else const _WelcomeHero(),
        const SizedBox(height: 26),
        if (snapshot.connectionState == ConnectionState.waiting && movies.isEmpty && shows.isEmpty) const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator(color: _red))),
        if (movies.isNotEmpty) _PosterRail(title: 'Films à découvrir', items: movies, imageFor: _image, onTap: _details),
        if (shows.isNotEmpty) _PosterRail(title: 'Séries à découvrir', items: shows, imageFor: _image, onTap: _details),
        FutureBuilder<Map<String, dynamic>>(future: _seasonal, builder: (context, seasonalSnapshot) {
          final data = seasonalSnapshot.data;
          final raw = data?['items'];
          final items = raw is List ? raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList() : <Map<String, dynamic>>[];
          final season = data?['season']?.toString();
          final title = season == 'christmas' ? 'Spécial Noël 🎄' : season == 'halloween' ? 'Spécial Halloween 🎃' : season == 'valentines' ? 'Spécial Saint-Valentin ❤️' : '';
          if (items.isEmpty || title.isEmpty) return const SizedBox.shrink();
          return _PosterRail(title: title, items: items, imageFor: _image, onTap: _details);
        }),
        if (movies.isEmpty && shows.isEmpty) Padding(padding: EdgeInsets.symmetric(horizontal: horizontal), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Votre univers, en un seul endroit', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
          SizedBox(height: 10), Text('Le catalogue TMDB est indisponible. Vérifiez la configuration de l’API TMDB.', style: TextStyle(color: _muted, height: 1.5)),
          SizedBox(height: 16),
        ])),
        const SizedBox(height: 28),
        Padding(padding: EdgeInsets.symmetric(horizontal: horizontal), child: const Text('Explorer', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800))),
        const SizedBox(height: 14),
        SizedBox(height: 166, child: ListView(padding: EdgeInsets.symmetric(horizontal: horizontal), scrollDirection: Axis.horizontal, children: [
          _ExploreCard(title: 'Films', subtitle: 'Votre cinéma personnel', icon: Icons.movie_creation_outlined, colors: const [Color(0xFF4A1014), Color(0xFF1B1011)], onTap: widget.onExploreFilms),
          _ExploreCard(title: 'Séries', subtitle: 'Saisons et épisodes', icon: Icons.live_tv_outlined, colors: const [Color(0xFF202B3D), Color(0xFF11151D)], onTap: widget.onExploreSeries),
          _ExploreCard(title: 'Ma liste', subtitle: 'Vos favoris', icon: Icons.bookmark_border_rounded, colors: const [Color(0xFF393020), Color(0xFF17130F)], onTap: widget.onOpenList),
        ])), const SizedBox(height: 36),
      ]));
    });
  }
}



Future<String> _getInstallationId() async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString('ultimate_stream_installation_id');
  if (saved != null && RegExp(r'^[a-f0-9-]{36}$', caseSensitive: false).hasMatch(saved)) return saved;
  final file = File('${Directory.systemTemp.path}/ultimate_stream_installation_id');
  try {
    final existing = (await file.readAsString()).trim();
    if (RegExp(r'^[a-f0-9-]{36}$', caseSensitive: false).hasMatch(existing)) {
      await prefs.setString('ultimate_stream_installation_id', existing);
      return existing;
    }
  } catch (_) {}
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes.map((value) => value.toRadixString(16).padLeft(2, '0')).join();
  final id = '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20, 32)}';
  await prefs.setString('ultimate_stream_installation_id', id);
  try { await file.writeAsString(id, flush: true); } catch (_) {}
  return id;
}

Future<String> _getActiveProfileKey() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('active_profile_key') ?? 'default';
}

Future<Map<String, dynamic>> _profileRequest(
  String method, {
  String? profileKey,
  Map<String, dynamic>? data,
}) async {
  if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) throw Exception('Configuration de l’API Ultimate Stream absente.');
  final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
  final suffix = profileKey == null ? '' : '/${Uri.encodeComponent(profileKey)}';
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.openUrl(method, Uri.parse('$base/api/app/profiles$suffix'));
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set('X-Installation-Id', await _getInstallationId());
    request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    if (data != null) { request.headers.contentType = ContentType.json; request.write(jsonEncode(data)); }
    final response = await request.close().timeout(const Duration(seconds: 20));
    final decoded = jsonDecode(await response.transform(utf8.decoder).join());
    if (response.statusCode < 200 || response.statusCode >= 300) throw Exception(decoded is Map ? decoded['error'] ?? 'Gestion des profils impossible.' : 'Gestion des profils impossible.');
    return decoded is Map ? Map<String, dynamic>.from(decoded) : <String, dynamic>{};
  } finally { client.close(force: true); }
}
Future<Map<String, dynamic>> _favoriteRequest(String method, {Map<String, dynamic>? data, String? itemId, String? type}) async {
  if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) throw Exception('Configuration de l’API Ultimate Stream absente.');
  final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
  final uri = Uri.parse('$base/api/app/favorites').replace(queryParameters: method == 'DELETE' ? {'itemId': itemId ?? '', 'type': type ?? ''} : null);
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.openUrl(method, uri);
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    if (data != null) { request.headers.contentType = ContentType.json; request.write(jsonEncode(data)); }
    final response = await request.close().timeout(const Duration(seconds: 20));
    final decoded = jsonDecode(await response.transform(utf8.decoder).join());
    if (response.statusCode < 200 || response.statusCode >= 300) throw Exception(decoded is Map ? decoded['error'] ?? 'Erreur des favoris.' : 'Erreur des favoris.');
    if (decoded is! Map) return <String, dynamic>{};
    return Map<String, dynamic>.from(decoded);
  } finally { client.close(force: true); }
}

Future<Map<String, dynamic>> _watchStateRequest(
  String method, {
  Map<String, dynamic>? data,
  String? itemId,
  String? type,
}) async {
  if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) throw Exception('Configuration de l’API Ultimate Stream absente.');
  final base = _apiBaseUrl.replaceFirst(RegExp(r'/+
  final response = await _favoriteRequest('GET');
  final raw = response['items'];
  return raw is List ? raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList() : <Map<String, dynamic>>[];
}

Future<Map<String, dynamic>> _fetchAppJson(String path) async {
  if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) {
    throw Exception("L’API Ultimate Stream n’est pas configurée.");
  }
  final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.getUrl(Uri.parse('$base$path'));
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    final response = await request.close().timeout(const Duration(seconds: 20));
    final body = await response.transform(utf8.decoder).join();
    final decoded = jsonDecode(body);
    if (response.statusCode != 200) {
      throw Exception(decoded is Map ? decoded['error'] ?? 'Erreur de service.' : 'Erreur de service.');
    }
    if (decoded is! Map) throw Exception('Réponse du service invalide.');
    return Map<String, dynamic>.from(decoded);
  } finally {
    client.close(force: true);
  }
}


class _AddonsSettingsDialog extends StatefulWidget {
  const _AddonsSettingsDialog();
  @override
  State<_AddonsSettingsDialog> createState() => _AddonsSettingsDialogState();
}

class _AddonsSettingsDialogState extends State<_AddonsSettingsDialog> {
  late Future<Map<String, dynamic>> _future = _fetchAppJson('/api/app/sources');
  final Set<String> _busy = {};

  Future<void> _toggle(String sourceId, bool enabled) async {
    setState(() => _busy.add(sourceId));
    try {
      final result = await _postAppJson('/api/app/sources/preferences', {
        'sourceId': sourceId, 'enabled': enabled,
      });
      if (result['enabled'] == enabled) {
        setState(() => _future = _fetchAppJson('/api/app/sources'));
      }
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _busy.remove(sourceId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _surface,
      title: const Text('Paramètres · Add-ons'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 460,
            child: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator(color: _red)));
            }
            if (snapshot.hasError) return Text('Impossible de charger les add-ons : ${snapshot.error}');
            final raw = snapshot.data?['sources'];
            final sources = raw is List ? raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : <Map<String, dynamic>>[];
            if (sources.isEmpty) {
              return const Text('Aucun add-on installé pour le moment. Les extensions autorisées seront ajoutées depuis le panneau d’administration, puis apparaîtront ici.');
            }
            return SizedBox(
              height: 360,
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: sources.length,
                separatorBuilder: (_, __) => const Divider(color: Colors.white12),
                itemBuilder: (context, index) {
                  final source = sources[index];
                  final id = (source['sourceId'] ?? '').toString();
                  final enabled = source['enabled'] == true;
                  return SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text((source['name'] ?? id).toString()),
                    subtitle: Text('Version ${source['version'] ?? '—'} · ${source['status'] ?? 'installé'}'),
                    value: enabled,
                    activeThumbColor: _red,
                    onChanged: _busy.contains(id) ? null : (value) => _toggle(id, value),
                  );
                },
              ),
            );
            },
          ),
          ),
          const SizedBox(height: 12),
          const Text('This product uses the TMDB API but is not endorsed or certified by TMDB.', style: TextStyle(color: _muted, fontSize: 11)),
        ],
      ),
      actions: [
        TextButton(onPressed: () => setState(() => _future = _fetchAppJson('/api/app/sources')), child: const Text('Actualiser')),
        FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer')),
      ],
    );
  }
}

Future<Map<String, dynamic>> _postAppJson(String path, Map<String, dynamic> data) async {
  if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) throw Exception('Configuration de l’API absente.');
  final base = _apiBaseUrl.endsWith('/') ? _apiBaseUrl.substring(0, _apiBaseUrl.length - 1) : _apiBaseUrl;
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.postUrl(Uri.parse('$base$path'));
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.contentType = ContentType.json;
    request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    request.write(jsonEncode(data));
    final response = await request.close().timeout(const Duration(seconds: 20));
    final decoded = jsonDecode(await response.transform(utf8.decoder).join());
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(decoded is Map ? decoded['error'] ?? 'Enregistrement impossible.' : 'Enregistrement impossible.');
    }
    return decoded is Map ? Map<String, dynamic>.from(decoded) : <String, dynamic>{};
  } finally { client.close(force: true); }
}

void _openDetailsPage(BuildContext context, Map<String, dynamic> item) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _UnifiedDetailsSheet(item: item)));
}

class _UnifiedDetailsSheet extends StatefulWidget {
  const _UnifiedDetailsSheet({required this.item});
  final Map<String, dynamic> item;
  @override
  State<_UnifiedDetailsSheet> createState() => _UnifiedDetailsSheetState();
}

class _UnifiedDetailsSheetState extends State<_UnifiedDetailsSheet> {
  late Future<Map<String, dynamic>> _future;
  bool _starting = false;
  bool _savingFavorite = false;
  final Map<int, Future<List<Map<String, dynamic>>>> _episodeFutures = {};

  Future<void> _saveToList(Map<String, dynamic> details) async {
    if (_savingFavorite) return;
    final rawId = details['tmdbId'] ?? widget.item['tmdbId'] ?? details['id'] ?? widget.item['id'];
    final itemId = rawId is num ? rawId.toInt().toString() : int.tryParse(rawId?.toString() ?? '')?.toString();
    final type = (widget.item['mediaType'] ?? details['mediaType']) == 'movie' || widget.item['type'] == 'movie' ? 'movie' : 'show';
    if (itemId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Identifiant du titre indisponible : impossible de l’ajouter à Ma liste.')));
      return;
    }
    setState(() => _savingFavorite = true);
    try {
      await _favoriteRequest('POST', data: {
        'itemId': itemId,
        'type': type,
        'title': (details['title'] ?? widget.item['title'] ?? 'Sans titre').toString(),
        'summary': (details['overview'] ?? details['summary'] ?? widget.item['summary'] ?? '').toString(),
        'year': (details['year'] ?? widget.item['year'] ?? '').toString(),
        'posterUrl': (details['posterUrl'] ?? widget.item['posterUrl'] ?? '').toString(),
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ajouté à Ma liste.')));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ajout impossible : $error')));
    } finally {
      if (mounted) setState(() => _savingFavorite = false);
    }
  }
  @override
  void initState() {
    super.initState();
    final id = widget.item['tmdbId'];
    final type = widget.item['mediaType'] == 'movie' ? 'movie' : 'tv';
    _future = id is num
        ? _fetchAppJson('/api/app/metadata/details?id=$id&type=$type')
        : Future.value(widget.item);
  }

  Future<List<Map<String, dynamic>>> _loadSeasonEpisodes(int seasonNumber) async {
    final id = widget.item['tmdbId'];
    if (id is! num) return [];
    final data = await _fetchAppJson('/api/app/metadata/season?id=$id&season=$seasonNumber');
    final raw = data['episodes'];
    return raw is List ? raw.whereType<Map>().map((episode) => Map<String, dynamic>.from(episode)).toList() : <Map<String, dynamic>>[];
  }

  Future<void> _play({int? seasonNumber, int? episodeNumber, String? episodeTitle}) async {
    setState(() => _starting = true);
    try {
      final tmdbId = widget.item['tmdbId'];
      if (tmdbId is! num) throw Exception('Identifiant TMDB indisponible pour ce titre.');
      final mediaType = widget.item['mediaType'] == 'movie' ? 'movie' : 'series';
      final episodeQuery = seasonNumber != null && episodeNumber != null
          ? '&season=$seasonNumber&episode=$episodeNumber'
          : '';
      final data = await _fetchAppJson('/api/app/source-playback-options?tmdbId=${tmdbId.toInt()}&type=$mediaType$episodeQuery');
      final raw = data['options'];
      final options = raw is List
          ? raw.whereType<Map>().map((entry) => Map<String, dynamic>.from(entry)).toList()
          : <Map<String, dynamic>>[];
      if (!mounted) return;
      if (options.isEmpty) {
        throw Exception('Aucun flux autorisé trouvé dans les add-ons activés.');
      }
      Map<String, dynamic>? selected;
      if (options.length == 1) {
        selected = options.first;
      } else {
        selected = await showDialog<Map<String, dynamic>>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: _surface,
            title: const Text('Choisir une source vidéo'),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final option in options)
                    ListTile(
                      leading: const Icon(Icons.play_circle_outline, color: _red),
                      title: Text((option['sourceName'] ?? 'Add-on').toString()),
                      subtitle: Text([
                        (option['quality'] ?? '').toString(),
                        (option['language'] ?? '').toString(),
                        (option['format'] ?? '').toString().toUpperCase(),
                      ].where((value) => value.isNotEmpty).join(' · ').isEmpty
                          ? 'Flux vidéo disponible'
                          : [
                              (option['quality'] ?? '').toString(),
                              (option['language'] ?? '').toString(),
                              (option['format'] ?? '').toString().toUpperCase(),
                            ].where((value) => value.isNotEmpty).join(' · ')),
                      onTap: () => Navigator.pop(dialogContext, option),
                    ),
                ],
              ),
            ),
          ),
        );
      }
      if (selected == null || !mounted) return;
      Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(
        builder: (_) => _DirectSourcePlayerPage(
          url: (selected!['url'] ?? '').toString(),
          title: (episodeTitle ?? widget.item['title'] ?? 'Lecture').toString(),
          historyItemId: tmdbId.toInt().toString(),
          historyType: mediaType == 'movie' ? 'movie' : 'show',
          historySummary: (widget.item['summary'] ?? '').toString(),
          historyYear: (widget.item['year'] ?? '').toString(),
          historyPosterUrl: (widget.item['posterUrl'] ?? '').toString(),
        ),
      ));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lecture indisponible : $error')));
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final backdrop = (item['backdropUrl'] ?? item['posterUrl'] ?? '').toString();
    final isSeries = item['mediaType'] != 'movie' && item['type'] == 'show';
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snapshot) {
            final details = snapshot.data ?? item;
            final title = (details['title'] ?? item['title'] ?? '').toString();
            final overview = (details['overview'] ?? details['summary'] ?? item['summary'] ?? 'Aucun résumé disponible.').toString();
            final cast = details['cast'] is List ? details['cast'] as List : const [];
            final seasons = details['seasons'] is List ? details['seasons'] as List : const [];
            final width = MediaQuery.of(context).size.width;
            final wide = width >= 850;
            final heroHeight = wide ? 570.0 : 510.0;
            return ListView(
              padding: EdgeInsets.zero,
              children: [
                SizedBox(
                  height: heroHeight,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (backdrop.isNotEmpty)
                        CachedNetworkImage(
                          imageUrl: backdrop,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          errorWidget: (_, __, ___) => const ColoredBox(color: _surface),
                        )
                      else
                        const ColoredBox(color: _surface),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: .58),
                              Colors.black.withValues(alpha: .12),
                              _background.withValues(alpha: .92),
                              _background,
                            ],
                            stops: const [0, .30, .78, 1],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        left: 12,
                        right: 12,
                        child: Row(
                          children: [
                            Material(
                              color: Colors.black.withValues(alpha: .48),
                              shape: const CircleBorder(),
                              child: IconButton(
                                tooltip: _t('back'),
                                onPressed: () => Navigator.of(context).maybePop(),
                                icon: const Icon(Icons.arrow_back_rounded),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text('ULTIMATE STREAM', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.8, fontSize: 13)),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1180),
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(wide ? 42 : 22, 20, wide ? 42 : 22, 28),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.circular(4)),
                                    child: Text(isSeries ? 'SÉRIE' : 'FILM', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    title,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: wide ? 48 : 34, height: 1.04, fontWeight: FontWeight.w900, letterSpacing: -.6, shadows: const [Shadow(color: Colors.black87, blurRadius: 18)]),
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 9,
                                    runSpacing: 8,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      if ((details['year'] ?? item['year'] ?? '').toString().isNotEmpty)
                                        _detailMeta(Icons.calendar_today_outlined, (details['year'] ?? item['year']).toString()),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  ConstrainedBox(
                                    constraints: BoxConstraints(maxWidth: wide ? 680 : 560),
                                    child: Text(overview, maxLines: wide ? 4 : 3, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white.withValues(alpha: .92), fontSize: wide ? 15 : 14, height: 1.55)),
                                  ),
                                  const SizedBox(height: 22),
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 10,
                                    children: [
                                      FilledButton.icon(
                                        style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 15), textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                                        onPressed: _starting ? null : _play,
                                        icon: _starting ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.play_arrow_rounded, size: 25),
                                        label: Text(_starting ? 'Recherche d’une source…' : 'Lecture'),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: _savingFavorite ? null : () => _saveToList(details),
                                        icon: _savingFavorite
                                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                                            : const Icon(Icons.bookmark_add_outlined),
                                        label: Text(_savingFavorite ? 'Ajout…' : 'Ma liste'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.white,
                                          side: const BorderSide(color: Colors.white54),
                                          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (snapshot.connectionState == ConnectionState.waiting) ...[
                                    const SizedBox(height: 16),
                                    const LinearProgressIndicator(color: _red),
                                  ],
                                  if (snapshot.hasError)
                                    Padding(padding: const EdgeInsets.only(top: 10), child: Text('Certaines informations ne sont pas disponibles pour le moment.', style: TextStyle(color: Colors.white.withValues(alpha: .7), fontSize: 12))),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(wide ? 42 : 20, 8, wide ? 42 : 20, 42),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (cast.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            const Text('Distribution', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 9,
                              runSpacing: 9,
                              children: [
                                for (final person in cast.take(12))
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                                    decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white.withValues(alpha: .06))),
                                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                                      Text((person['name'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
                                      if ((person['character'] ?? '').toString().isNotEmpty)
                                        Text((person['character'] ?? '').toString(), style: const TextStyle(color: _muted, fontSize: 12)),
                                    ]),
                                  ),
                              ],
                            ),
                          ],
                          if (seasons.isNotEmpty) ...[
                            const SizedBox(height: 30),
                            const Text('Épisodes et saisons', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 10),
                            for (final season in seasons)
                              Builder(builder: (context) {
                                final seasonNumber = (season['seasonNumber'] as num?)?.toInt() ?? 0;
                                final future = _episodeFutures[seasonNumber];
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(10)),
                                  child: ExpansionTile(
                                    shape: const RoundedRectangleBorder(),
                                    collapsedShape: const RoundedRectangleBorder(),
                                    title: Text((season['name'] ?? 'Saison').toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
                                    subtitle: Text('${season['episodeCount'] ?? 0} épisodes', style: const TextStyle(color: _muted)),
                                    onExpansionChanged: (expanded) {
                                      if (expanded && !_episodeFutures.containsKey(seasonNumber)) {
                                        setState(() => _episodeFutures[seasonNumber] = _loadSeasonEpisodes(seasonNumber));
                                      }
                                    },
                                    children: [
                                      if (future == null)
                                        const ListTile(title: Text('Ouvrez cette saison pour charger les épisodes.'))
                                      else
                                        FutureBuilder<List<Map<String, dynamic>>>(
                                          future: future,
                                          builder: (context, episodeSnapshot) {
                                            if (episodeSnapshot.connectionState != ConnectionState.done) return const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator(color: _red)));
                                            final episodes = episodeSnapshot.data ?? [];
                                            if (episodes.isEmpty) return const ListTile(title: Text('Aucun épisode disponible.'));
                                            return Column(children: [
                                              for (final episode in episodes)
                                                ListTile(
                                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                                                  leading: ClipRRect(
                                                    borderRadius: BorderRadius.circular(6),
                                                    child: episode['stillUrl'] == null
                                                        ? Container(width: 104, height: 60, color: _background, child: const Icon(Icons.play_circle_outline))
                                                        : CachedNetworkImage(imageUrl: episode['stillUrl'].toString(), width: 104, height: 60, fit: BoxFit.cover),
                                                  ),
                                                  title: Text('${episode['episodeNumber'] ?? ''}. ${episode['title'] ?? 'Épisode'}', style: const TextStyle(fontWeight: FontWeight.w700)),
                                                  subtitle: Text((episode['overview'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted)),
                                                  trailing: IconButton(icon: const Icon(Icons.play_circle_fill_rounded, color: _red, size: 30), onPressed: () => _play(seasonNumber: seasonNumber, episodeNumber: (episode['episodeNumber'] as num?)?.toInt(), episodeTitle: (episode['title'] ?? 'Épisode').toString())),
                                                ),
                                            ]);
                                          },
                                        ),
                                    ],
                                  ),
                                );
                              }),
                          ],
                          if (cast.isEmpty && seasons.isEmpty)
                            const Text('Les informations complémentaires ne sont pas disponibles.', style: TextStyle(color: _muted)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _detailMeta(IconData icon, String label) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 15, color: Colors.white70),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
    ]);
  }

}

class _DirectSourcePlayerPage extends StatefulWidget {
  const _DirectSourcePlayerPage({required this.url, required this.title, this.historyItemId, this.historyType, this.historySummary = '', this.historyYear = '', this.historyPosterUrl = ''});
  final String url;
  final String title;
  final String? historyItemId;
  final String? historyType;
  final String historySummary;
  final String historyYear;
  final String historyPosterUrl;

  @override
  State<_DirectSourcePlayerPage> createState() => _DirectSourcePlayerPageState();
}

class _DirectSourcePlayerPageState extends State<_DirectSourcePlayerPage> {
  late final Player _player = Player(
    configuration: const PlayerConfiguration(
      bufferSize: 64 * 1024 * 1024,
      protocolWhitelist: [
        'http', 'https', 'tcp', 'tls', 'crypto',
        'rtmp', 'rtmps', 'rtsp', 'udp', 'rtp', 'srt', 'rist',
      ],
    ),
  );
  late final VideoController _controller = VideoController(_player);
  String? _error;
  bool _opening = true;
  bool _controlsVisible = true;
  double _speed = 1.0;
  int _attempt = 0;
  Timer? _hideControlsTimer;
  bool _isSeekingPlayback = false;
  Duration _pendingSeekPosition = Duration.zero;
  Timer? _historySaveTimer;
  bool _historySaveInProgress = false;

  @override
  void initState() {
    super.initState();
    _enterFullscreen();
    _openSource();
  }

  Future<void> _enterFullscreen() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  Future<void> _restoreSystemUi() async {
    _hideControlsTimer?.cancel();
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  String _streamTypeLabel() {
    final uri = Uri.tryParse(widget.url);
    final path = (uri?.path ?? '').toLowerCase();
    final extension = path.contains('.') ? path.split('.').last : '';
    const labels = <String, String>{
      'm3u8': 'HLS / M3U8', 'm3u': 'Playlist M3U', 'ts': 'MPEG-TS',
      'mpd': 'MPEG-DASH', 'mp4': 'MP4', 'm4v': 'M4V',
      'mkv': 'Matroska', 'mov': 'QuickTime', 'webm': 'WebM',
      'flv': 'FLV', 'avi': 'AVI', 'mp3': 'Audio MP3',
      'aac': 'Audio AAC', 'm4a': 'Audio M4A', 'ogg': 'Audio OGG',
      'opus': 'Audio Opus',
    };
    if (labels.containsKey(extension)) return labels[extension]!;
    switch (uri?.scheme.toLowerCase()) {
      case 'rtmp':
      case 'rtmps': return 'RTMP';
      case 'rtsp': return 'RTSP';
      case 'udp':
      case 'rtp': return 'Transport UDP/RTP';
      case 'srt': return 'SRT';
      case 'rist': return 'RIST';
      default: return 'Flux réseau automatique';
    }
  }

  bool _isSupportedNetworkUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null || !uri.hasAuthority || uri.host.isEmpty) return false;
    return const {
      'http', 'https', 'rtmp', 'rtmps', 'rtsp', 'udp', 'rtp', 'srt', 'rist',
    }.contains(uri.scheme.toLowerCase());
  }

  Future<void> _openSource() async {
    if (!_isSupportedNetworkUrl(widget.url)) {
      if (mounted) {
        setState(() {
          _opening = false;
          _error = 'Adresse de flux invalide ou protocole réseau non pris en charge.';
          _controlsVisible = true;
        });
      }
      return;
    }
    final attempt = ++_attempt;
    if (mounted) setState(() { _opening = true; _error = null; _controlsVisible = true; });
    try {
      // Stop the previous session before retrying or switching the source.
      await _player.stop();
      if (!mounted || attempt != _attempt) return;
      await _player.open(Media(widget.url.trim())).timeout(
        const Duration(seconds: 35),
        onTimeout: () => throw TimeoutException('Le flux ne répond pas après 35 secondes.'),
      );
      if (mounted && attempt == _attempt) {
        setState(() => _opening = false);
        _restoreWatchPosition();
        _startHistoryTracking();
        _scheduleControlsHide();
      }
    } catch (error) {
      if (attempt == _attempt) {
        try {
          await _player.stop();
        } catch (_) {
          // Keep the original playback error for the user.
        }
      }
      if (mounted && attempt == _attempt) {
        final message = error is TimeoutException
            ? 'Le flux ne répond pas après 35 secondes. Vérifie la source ou réessaie.'
            : error.toString();
        setState(() { _opening = false; _error = message; _controlsVisible = true; });
      }
    }
  }

  bool get _hasWatchHistory =>
      widget.historyItemId != null &&
      int.tryParse(widget.historyItemId ?? '') != null &&
      (widget.historyType == 'movie' || widget.historyType == 'show');

  Future<void> _restoreWatchPosition() async {
    if (!_hasWatchHistory) return;
    try {
      final result = await _watchStateRequest('GET');
      final raw = result['items'];
      if (raw is! List) return;
      final matches = raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).where((item) =>
        item['item_id']?.toString() == widget.historyItemId && item['item_type'] == widget.historyType && item['completed'] != true).toList();
      if (matches.isEmpty) return;
      final savedMs = (matches.first['position_ms'] as num?)?.toInt() ?? 0;
      final durationMs = (matches.first['duration_ms'] as num?)?.toInt() ?? 0;
      if (savedMs < 30000 || durationMs <= 0 || savedMs >= durationMs - 30000) return;
      await _player.seek(Duration(milliseconds: savedMs));
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reprise de la lecture à votre dernière position.')));
    } catch (_) {
      // Resume is best-effort; playback must continue if history is unavailable.
    }
  }

  void _startHistoryTracking() {
    if (!_hasWatchHistory || _historySaveTimer != null) return;
    _historySaveTimer = Timer.periodic(const Duration(seconds: 15), (_) => unawaited(_saveWatchState()));
  }

  Future<void> _saveWatchState() async {
    if (!_hasWatchHistory || _historySaveInProgress || _opening || _error != null) return;
    final position = _player.state.position;
    final duration = _player.state.duration;
    if (position <= Duration.zero || duration <= Duration.zero) return;
    _historySaveInProgress = true;
    try {
      await _watchStateRequest('POST', data: {
        'itemId': widget.historyItemId,
        'type': widget.historyType,
        'title': widget.title,
        'summary': widget.historySummary,
        'year': widget.historyYear,
        'posterUrl': widget.historyPosterUrl,
        'positionMs': position.inMilliseconds,
        'durationMs': duration.inMilliseconds,
      });
    } catch (_) {
      // A transient history failure must never interrupt the stream.
    } finally {
      _historySaveInProgress = false;
    }
  }

  String _formatPlaybackTime(Duration value) {
    final totalSeconds = value.inSeconds < 0 ? 0 : value.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$mm:$ss' : '$mm:$ss';
  }

  void _beginPlaybackSeek(double value) {
    _hideControlsTimer?.cancel();
    setState(() {
      _isSeekingPlayback = true;
      _pendingSeekPosition = Duration(milliseconds: value.round());
      _controlsVisible = true;
    });
  }

  void _updatePlaybackSeek(double value) {
    setState(() {
      _pendingSeekPosition = Duration(milliseconds: value.round());
    });
  }

  Future<void> _finishPlaybackSeek(double value) async {
    final target = Duration(milliseconds: value.round());
    setState(() {
      _pendingSeekPosition = target;
      _isSeekingPlayback = false;
    });
    try {
      await _player.seek(target);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cette source ne permet pas de déplacer la lecture.')),
        );
      }
    }
    unawaited(_saveWatchState());
    _scheduleControlsHide();
  }

  Widget _playbackTimeline() {
    return StreamBuilder<Duration>(
      stream: _player.stream.duration,
      initialData: _player.state.duration,
      builder: (context, durationSnapshot) {
        final duration = durationSnapshot.data ?? Duration.zero;
        if (duration <= Duration.zero) return const SizedBox.shrink();
        return StreamBuilder<Duration>(
          stream: _player.stream.position,
          initialData: _player.state.position,
          builder: (context, positionSnapshot) {
            final livePosition = positionSnapshot.data ?? Duration.zero;
            final position = _isSeekingPlayback ? _pendingSeekPosition : livePosition;
            final maxMs = duration.inMilliseconds.toDouble();
            final value = position.inMilliseconds.toDouble().clamp(0.0, maxMs);
            return Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: _red,
                      inactiveTrackColor: Colors.white30,
                      thumbColor: _red,
                      overlayColor: _red.withValues(alpha: 0.18),
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                    ),
                    child: Slider(
                      min: 0,
                      max: maxMs,
                      value: value,
                      onChangeStart: _beginPlaybackSeek,
                      onChanged: _updatePlaybackSeek,
                      onChangeEnd: _finishPlaybackSeek,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_formatPlaybackTime(position),
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                      Text(_formatPlaybackTime(duration),
                        style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _scheduleControlsHide() {
    _hideControlsTimer?.cancel();
    if (!_controlsVisible || _opening || _error != null) return;
    _hideControlsTimer = Timer(Duration(seconds: _playerControlsHideDelaySeconds.value), () {
      if (mounted && _player.state.playing) setState(() => _controlsVisible = false);
    });
  }

  void _showControls() {
    if (!_controlsVisible) {
      setState(() => _controlsVisible = true);
    }
    _scheduleControlsHide();
  }

  Future<void> _togglePlayback() async {
    if (_player.state.playing) {
      await _player.pause();
      _hideControlsTimer?.cancel();
      if (mounted) setState(() => _controlsVisible = true);
    } else {
      await _player.play();
      _showControls();
    }
  }

  Future<void> _seekBy(Duration offset) async {
    final duration = _player.state.duration;
    if (duration <= Duration.zero) return;
    final target = _player.state.position + offset;
    final clamped = target < Duration.zero ? Duration.zero : target > duration ? duration : target;
    try {
      await _player.seek(clamped);
      _showControls();
      unawaited(_saveWatchState());
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cette source ne permet pas de déplacer la lecture.')));
    }
  }

  KeyEventResult _handlePlayerKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.space || key == LogicalKeyboardKey.enter) {
      unawaited(_togglePlayback());
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      unawaited(_seekBy(const Duration(seconds: -10)));
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      unawaited(_seekBy(const Duration(seconds: 10)));
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp || key == LogicalKeyboardKey.arrowDown) {
      _showControls();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape) {
      Navigator.maybePop(context);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }
  Future<void> _chooseSpeed() async {
    const speeds = <double>[0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0];
    final selected = await showModalBottomSheet<double>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(padding: const EdgeInsets.all(18), child: Text(_t('speed'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          for (final speed in speeds)
            ListTile(
              leading: Icon(speed == _speed ? Icons.check_circle : Icons.speed, color: speed == _speed ? _red : Colors.white70),
              title: Text(speed == 1.0 ? _t('normal') : '$speed×'),
              onTap: () => Navigator.pop(context, speed),
            ),
        ],
      )),
    );
    if (selected == null || !mounted) return;
    await _player.setRate(selected);
    if (mounted) setState(() => _speed = selected);
    _showControls();
  }

  String _trackLabel(dynamic track, String fallback) {
    final title = (track.title ?? '').toString().trim();
    final language = (track.language ?? '').toString().trim();
    if (title.isNotEmpty) return title;
    if (language.isNotEmpty) return language.toUpperCase();
    if (track.id == 'auto') return fallback;
    if (track.id == 'no') return 'Désactivé';
    return 'Piste ${track.id}';
  }

  Future<void> _chooseAudioTrack() async {
    final tracks = _player.state.tracks.audio;
    if (!mounted) return;
    if (tracks.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aucune autre langue audio proposée par cette source.')));
      _showControls();
      return;
    }
    final selected = await showModalBottomSheet<AudioTrack>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(padding: EdgeInsets.all(18), child: Text('Langue audio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          for (final track in tracks)
            ListTile(
              leading: const Icon(Icons.volume_up_rounded),
              title: Text(_trackLabel(track, 'Automatique')),
              onTap: () => Navigator.pop(context, track),
            ),
        ],
      )),
    );
    if (selected != null) await _player.setAudioTrack(selected);
    _showControls();
  }

  Future<void> _chooseSubtitleTrack() async {
    final tracks = _player.state.tracks.subtitle.toList();
    if (!tracks.any((track) => track.id == 'no')) tracks.insert(0, SubtitleTrack.no());
    if (!mounted) return;
    final selected = await showModalBottomSheet<SubtitleTrack>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(padding: EdgeInsets.all(18), child: Text('Sous-titres', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          for (final track in tracks)
            ListTile(
              leading: Icon(track.id == 'no' ? Icons.closed_caption_disabled : Icons.closed_caption, color: track.id == 'no' ? Colors.white70 : _red),
              title: Text(track.id == 'no' ? 'Désactivés' : _trackLabel(track, 'Automatique')),
              trailing: _player.state.track.subtitle.id == track.id ? const Icon(Icons.check_circle, color: _red) : null,
              onTap: () => Navigator.pop(context, track),
            ),
        ],
      )),
    );
    if (selected != null) await _player.setSubtitleTrack(selected);
    _showControls();
  }

  @override
  void dispose() {
    _attempt++;
    _hideControlsTimer?.cancel();
    _historySaveTimer?.cancel();
    unawaited(_saveWatchState());
    _player.dispose();
    _restoreSystemUi();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLive = RegExp(r'\\b(live|direct)\\b', caseSensitive: false).hasMatch(widget.title);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Focus(
        autofocus: true,
        onKeyEvent: _handlePlayerKey,
        child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _showControls,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Video(
              controller: _controller,
              controls: (state) => const SizedBox.shrink(),
            ),
            if (_opening)
              const ColoredBox(
                color: Color(0x88000000),
                child: Center(child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(width: 40, height: 40, child: CircularProgressIndicator(color: _red, strokeWidth: 3)),
                    SizedBox(height: 14),
                    Text('Connexion au flux…', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                  ],
                )),
              ),
            if (_error != null)
              ColoredBox(
                color: const Color(0xDD000000),
                child: Center(child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.wifi_off_rounded, color: _red, size: 46),
                    const SizedBox(height: 12),
                    Text(_t('playback_unavailable'), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 18),
                    FilledButton.icon(onPressed: _openSource, icon: const Icon(Icons.refresh_rounded), label: Text(_t('retry'))),
                  ]),
                )),
              ),
            if (_controlsVisible && _error == null)
              DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xB8000000), Colors.transparent, Colors.transparent, Color(0xD9000000)], stops: [0, 0.28, 0.58, 1]),
                ),
                child: SafeArea(child: Column(children: [
                  Row(children: [
                    IconButton(
                      tooltip: 'Retour',
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800))),
                    if (isLive)
                      Container(margin: const EdgeInsets.only(right: 14), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.circular(5)), child: const Text('● LIVE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900))),
                    if (!isLive)
                      Padding(padding: const EdgeInsets.only(right: 14), child: Text(_streamTypeLabel(), style: const TextStyle(color: Colors.white70, fontSize: 11))),
                  ]),
                  const Spacer(),
                  Center(
                    child: StreamBuilder<bool>(
                      stream: _player.stream.playing,
                      initialData: _player.state.playing,
                      builder: (context, snapshot) => IconButton(
                        iconSize: 68,
                        onPressed: _togglePlayback,
                        icon: Icon(snapshot.data == true ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded, color: Colors.white),
                      ),
                    ),
                  ),
                  const Spacer(),
                  _playbackTimeline(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _fullscreenAction(Icons.audiotrack_rounded, _t('audio'), _chooseAudioTrack),
                        _fullscreenAction(Icons.closed_caption_rounded, _t('subtitles'), _chooseSubtitleTrack),
                        _fullscreenAction(Icons.speed_rounded, _speed == 1 ? _t('speed') : '$_speed×', _chooseSpeed),
                        _fullscreenAction(Icons.refresh_rounded, _t('reload'), _openSource),
                      ],
                    ),
                  ),
                ])),
              ),
            if (!_opening && _error == null)
              StreamBuilder<bool>(
                stream: _player.stream.buffering,
                initialData: false,
                builder: (context, snapshot) => snapshot.data == true
                    ? const Stack(
                        children: [
                          Align(
                            alignment: Alignment.topCenter,
                            child: LinearProgressIndicator(
                              minHeight: 3,
                              color: _red,
                              backgroundColor: Colors.white12,
                            ),
                          ),
                          Center(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Color(0xB8000000),
                                borderRadius: BorderRadius.all(Radius.circular(12)),
                              ),
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 19,
                                      height: 19,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: _red,
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'Reconnexion au flux…',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _fullscreenAction(IconData icon, String label, VoidCallback onPressed) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 19, color: Colors.white),
      label: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
      style: TextButton.styleFrom(backgroundColor: Colors.black45, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
    );
  }
}

class _WelcomeHero extends StatelessWidget {
  const _WelcomeHero();
  @override Widget build(BuildContext context) => Container(width: double.infinity, height: 340, margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF64151C), Color(0xFF211012), Color(0xFF090909)])),
    child: const Padding(padding: EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('ULTIMATE STREAM', style: TextStyle(color: _red, fontWeight: FontWeight.w900, letterSpacing: 2)), SizedBox(height: 12),
      Text('Tout votre divertissement.\nAu même endroit.', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, height: 1.05)),
      SizedBox(height: 12), Text('Films et séries de votre bibliothèque personnelle.', style: TextStyle(color: Colors.white70)),
    ])));
}

class _StreamingHero extends StatelessWidget {
  const _StreamingHero({
    required this.item,
    required this.imageUrl,
    required this.onDetails,
    required this.onExplore,
  });

  final Map<String, dynamic> item;
  final String? imageUrl;
  final VoidCallback onDetails;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 850;
    final heroHeight = wide ? 560.0 : 470.0;
    final posterUrl = (item['posterUrl'] ?? '').toString();
    final imageHeaders = posterUrl.isNotEmpty && imageUrl == posterUrl
        ? null
        : {'Authorization': 'Bearer $_apiKey'};
    final title = (item['title'] ?? 'À découvrir').toString();
    final summary = (item['summary'] ?? '').toString();
    final year = (item['year'] ?? '').toString();
    final type = (item['type'] ?? item['mediaType'] ?? '').toString();
    final metadata = [
      if (year.isNotEmpty) year,
      if (type == 'movie' || type == 'film') 'Film',
      if (type == 'show' || type == 'tv') 'Série',
    ];

    return SizedBox(
      height: heroHeight,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl != null)
            CachedNetworkImage(
              imageUrl: imageUrl!,
              httpHeaders: imageHeaders,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorWidget: (_, __, ___) =>
                  const ColoredBox(color: _surface),
            )
          else
            const ColoredBox(color: _surface),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x99000000),
                  Color(0x16000000),
                  Color(0xF5080808),
                ],
                stops: [0, 0.42, 1],
              ),
            ),
          ),
          Positioned(
            left: wide ? 56 : 22,
            right: wide ? 56 : 22,
            bottom: wide ? 54 : 30,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 4,
                        height: 16,
                        decoration: BoxDecoration(
                          color: _red,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 9),
                      const Text(
                        'ULTIMATE STREAM  •  À LA UNE',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: wide ? 46 : 32,
                      height: 1.02,
                      fontWeight: FontWeight.w900,
                      shadows: const [
                        Shadow(color: Colors.black, blurRadius: 16),
                      ],
                    ),
                  ),
                  if (metadata.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      metadata.join('  •  '),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  if (summary.isNotEmpty) ...[
                    const SizedBox(height: 9),
                    Text(
                      summary,
                      maxLines: wide ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        height: 1.4,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: onDetails,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Voir le titre'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 13,
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: onExplore,
                        icon: const Icon(Icons.grid_view_rounded),
                        label: const Text('Explorer'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white54),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 13,
                          ),
                        ),
                      ),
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

class _PosterRail extends StatelessWidget {
  const _PosterRail({
    required this.title,
    required this.items,
    required this.imageFor,
    required this.onTap,
  });

  final String title;
  final List<Map<String, dynamic>> items;
  final String? Function(Map<String, dynamic>) imageFor;
  final ValueChanged<Map<String, dynamic>> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text(
              title,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 205,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 11),
              itemBuilder: (context, index) {
                final item = items[index];
                final image = imageFor(item);
                final posterUrl = (item['posterUrl'] ?? '').toString();
                return SizedBox(
                  width: 128,
                  child: InkWell(
                    onTap: () => onTap(item),
                    borderRadius: BorderRadius.circular(7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(7),
                            child: SizedBox(
                              width: double.infinity,
                              child: image == null
                                  ? Container(
                                      color: _surface,
                                      child: const Icon(
                                        Icons.movie_outlined,
                                        color: _muted,
                                      ),
                                    )
                                  : CachedNetworkImage(
                                      imageUrl: image,
                                      httpHeaders: posterUrl.isNotEmpty
                                          ? null
                                          : {'Authorization': 'Bearer $_apiKey'},
                                      fit: BoxFit.cover,
                                      placeholder: (_, __) =>
                                          Container(color: _surface),
                                      errorWidget: (_, __, ___) =>
                                          Container(color: _surface),
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          (item['title'] ?? '').toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ExploreCard extends StatelessWidget {
  const _ExploreCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 292,
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Ink(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colors,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, size: 30, color: Colors.white),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key, required this.title, required this.subtitle, required this.icon, required this.message});
  final String title;
  final String subtitle;
  final IconData icon;
  final String message;
  @override State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  late Future<List<Map<String, dynamic>>> _favorites;
  @override void initState() { super.initState(); _favorites = _loadFavorites(); }
  Future<void> _refresh() async { final next = _loadFavorites(); setState(() => _favorites = next); await next; }
  @override Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _favorites, builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator(color: _red));
      }
      if (snapshot.hasError) {
        return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.cloud_off_outlined, size: 48, color: _red),
        const SizedBox(height: 12),
        Text(snapshot.error.toString().replaceFirst('Exception: ', ''), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Réessayer')),
        ]));
      }
      final items = snapshot.data ?? [];
      if (items.isEmpty) {
        return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(widget.icon, size: 58, color: _red),
        const SizedBox(height: 16),
        Text(widget.title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text('Votre liste est vide. Ajoutez un film ou une série depuis sa fiche.', style: TextStyle(color: _muted), textAlign: TextAlign.center),
        ]));
      }
      return RefreshIndicator(color: _red, onRefresh: _refresh, child: ListView.separated(
        padding: const EdgeInsets.all(16), itemCount: items.length,
        separatorBuilder: (_, __) => const Divider(color: Color(0xFF303030)),
        itemBuilder: (context, index) {
          final item = items[index];
          return ListTile(
            leading: SizedBox(width: 54, height: 76, child: (item['poster_url'] ?? '').toString().isEmpty
              ? const Icon(Icons.bookmark, color: _red)
              : CachedNetworkImage(
                  imageUrl: (item['poster_url'] ?? '').toString(), fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => const Icon(Icons.bookmark, color: _red),
                )),
            title: Text((item['title'] ?? 'Sans titre').toString()),
            subtitle: Text((item['year'] ?? '').toString()),
            trailing: IconButton(
              tooltip: 'Retirer de Ma liste',
              icon: const Icon(Icons.bookmark_remove_outlined),
              onPressed: () async {
                try {
                  await _favoriteRequest('DELETE', itemId: (item['item_id'] ?? '').toString(), type: (item['item_type'] ?? '').toString());
                  await _refresh();
                } catch (error) {
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
                }
              },
            ),
            onTap: () => _openDetailsPage(context, {
              'id': item['item_id'],
              'tmdbId': int.tryParse((item['item_id'] ?? '').toString()),
              'mediaType': item['item_type'] == 'movie' ? 'movie' : 'tv',
              'type': item['item_type'],
              'title': item['title'],
              'year': item['year'],
              'summary': item['summary'],
              'posterUrl': item['poster_url'],
            }),
          );
        },
      ));
    });
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'U',
          style: TextStyle(
            color: _red,
            fontSize: 32,
            fontWeight: FontWeight.w900,
            height: 1,
          ),
        ),
        if (!compact) ...[
          const SizedBox(width: 7),
          const Text(
            'ULTIMATE STREAM',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.7,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }
}


class SportsPage extends StatefulWidget {
  const SportsPage({super.key});
  @override
  State<SportsPage> createState() => _SportsPageState();
}

class _SportsPageState extends State<SportsPage> {
  int _section = 0;
  String _genre = '';
  late Future<Map<String, dynamic>> _catalog;

  static const _sections = ['En direct', 'Résumés', 'Découvrir'];
  static const _sports = [
    'Football', 'Cricket', 'Basketball', 'Motorsport', 'Moto', 'Esports', 'Tennis', 'Baseball',
    'Hockey', 'Rugby', 'American Football', 'MMA', 'Golf', 'Darts',
    'Premier League', 'Championship', 'Serie A', 'LaLiga', 'Bundesliga',
    'Ligue 1', 'FA Cup', 'Champions League', 'Europa League',
    'UEFA Nations League', 'DFB Cup',
  ];

  @override
  void initState() {
    super.initState();
    _catalog = _loadCatalog();
  }

  Future<Map<String, dynamic>> _loadCatalog() {
    final query = <String, String>{'section': ['live', 'highlights', 'discover'][_section]};
    if (_genre.isNotEmpty) query['genre'] = _genre;
    final path = Uri(path: '/api/app/sports/catalog', queryParameters: query).toString();
    return _fetchAppJson(path);
  }

  void _selectSection(int index) {
    setState(() {
      _section = index;
      _genre = '';
      _catalog = _loadCatalog();
    });
  }

  Future<void> _filterGenre(String genre) async {
    setState(() {
      _genre = _genre == genre ? '' : genre;
      _catalog = _loadCatalog();
    });
  }

  Future<void> _openSportsItem(Map<String, dynamic> item) async {
    try {
      final sourceId = (item['sourceId'] ?? '').toString();
      final itemId = (item['sourceItemId'] ?? '').toString();
      final mediaType = (item['mediaType'] ?? '').toString();
      final query = Uri(queryParameters: {'sourceId': sourceId, 'itemId': itemId, 'type': mediaType}).query;
      final result = await _fetchAppJson('/api/app/sports/streams?$query');
      final raw = result['streams'];
      final streams = raw is List ? raw.whereType<Map>().map((entry) => Map<String, dynamic>.from(entry)).toList() : <Map<String, dynamic>>[];
      if (!mounted) return;
      if (streams.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aucun flux HTTPS direct disponible pour cet événement.')));
        return;
      }
      Map<String, dynamic>? selected = streams.first;
      if (streams.length > 1) {
        selected = await showModalBottomSheet<Map<String, dynamic>>(
          context: context,
          backgroundColor: _surface,
          builder: (context) => SafeArea(child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(padding: EdgeInsets.all(18), child: Text('Choisir une source', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
              for (final stream in streams)
                ListTile(
                  leading: const Icon(Icons.play_circle_outline, color: _red),
                  title: Text((stream['title'] ?? 'Flux vidéo').toString()),
                  subtitle: Text([stream['quality'], stream['language']].where((value) => value != null && value.toString().isNotEmpty).join(' · ')),
                  onTap: () => Navigator.pop(context, stream),
                ),
            ],
          )),
        );
      }
      if (selected == null || !mounted) return;
      final mediaUrl = (selected['url'] ?? '').toString();
      if (!mediaUrl.startsWith('https://')) throw Exception('URL vidéo HTTPS invalide.');
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _DirectSourcePlayerPage(
        url: mediaUrl,
        title: (item['title'] ?? 'Ultimate Sports').toString(),
      )));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lecture indisponible : $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return RefreshIndicator(
      color: _red,
      onRefresh: () async => setState(() => _catalog = _loadCatalog()),
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('sports-page'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(compact ? 16 : 34, 24, compact ? 16 : 34, 36),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(compact ? 20 : 30),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(colors: [Color(0xFF351014), Color(0xFF171717), Color(0xFF101820)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(children: [Icon(Icons.sports_soccer_rounded, color: _red, size: 25), SizedBox(width: 9), Text('ULTIMATE SPORTS', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w800, letterSpacing: 1.5))]),
              const SizedBox(height: 14),
              Text('Le sport, en direct et en vidéo', style: TextStyle(fontSize: compact ? 25 : 34, fontWeight: FontWeight.w900, color: Colors.white)),
              const SizedBox(height: 8),
              const Text('Matchs, chaînes sportives, résumés et temps forts réunis dans un seul espace.', style: TextStyle(color: Colors.white70, height: 1.5)),
            ]),
          ),
          const SizedBox(height: 22),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < _sections.length; i++)
              ChoiceChip(
                label: Text(_sections[i]), selected: _section == i,
                onSelected: (_) => _selectSection(i),
                selectedColor: _red.withValues(alpha: .24),
                side: BorderSide(color: _section == i ? _red : Colors.white12),
                labelStyle: TextStyle(color: Colors.white, fontWeight: _section == i ? FontWeight.w800 : FontWeight.w500),
              ),
          ]),
          if (_section != 0) ...[
            const SizedBox(height: 18),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final sport in _sports)
                FilterChip(
                  label: Text(sport), selected: _genre == sport,
                  onSelected: (_) => _filterGenre(sport),
                  selectedColor: _red.withValues(alpha: .24),
                  checkmarkColor: Colors.white,
                ),
            ]),
          ],
          const SizedBox(height: 24),
          Row(children: [
            Icon(_section == 0 ? Icons.sensors_rounded : _section == 1 ? Icons.video_library_outlined : Icons.explore_outlined, color: _red),
            const SizedBox(width: 10),
            Expanded(child: Text(_genre.isNotEmpty ? _genre : _sections[_section], style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800))),
            IconButton(tooltip: 'Actualiser', onPressed: () => setState(() => _catalog = _loadCatalog()), icon: const Icon(Icons.refresh)),
          ]),
          const SizedBox(height: 12),
          FutureBuilder<Map<String, dynamic>>(
            future: _catalog,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(42), child: Center(child: CircularProgressIndicator(color: _red)));
              if (snapshot.hasError) return _sportsMessage(Icons.cloud_off_outlined, 'Impossible de charger les événements sportifs.', snapshot.error.toString());
              final raw = snapshot.data?['items'];
              final items = raw is List ? raw.whereType<Map>().map((entry) => Map<String, dynamic>.from(entry)).toList() : <Map<String, dynamic>>[];
              if (items.isEmpty) return _sportsMessage(Icons.sports_outlined, 'Aucun contenu dans cette section.', 'Vérifie que les add-ons sportifs sont installés et activés dans le panneau d’administration puis dans Paramètres → Add-ons.');
              final width = MediaQuery.sizeOf(context).width;
              final columns = width >= 1200 ? 5 : width >= 850 ? 4 : width >= 560 ? 3 : 2;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: columns, crossAxisSpacing: 12, mainAxisSpacing: 16, childAspectRatio: _section == 1 ? 1.18 : .82),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final poster = (item['backdropUrl'] ?? item['posterUrl'] ?? '').toString();
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _openSportsItem(item),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: Stack(fit: StackFit.expand, children: [
                          if (poster.isNotEmpty) CachedNetworkImage(imageUrl: poster, fit: BoxFit.cover, errorWidget: (_, __, ___) => const ColoredBox(color: _surface, child: Icon(Icons.sports, color: _muted)))
                          else const ColoredBox(color: _surface, child: Icon(Icons.sports, color: _muted, size: 34)),
                          if (_section == 0) const Positioned(left: 8, top: 8, child: DecoratedBox(decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.all(Radius.circular(4))), child: Padding(padding: EdgeInsets.symmetric(horizontal: 7, vertical: 4), child: Text('SPORT', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900))))),
                          const Positioned(right: 7, bottom: 7, child: CircleAvatar(radius: 16, backgroundColor: Color(0xCC000000), child: Icon(Icons.play_arrow_rounded, color: Colors.white))),
                        ]),
                      )),
                      const SizedBox(height: 8),
                      Text((item['title'] ?? 'Événement sportif').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                      const SizedBox(height: 3),
                      Text((item['sourceName'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted, fontSize: 11)),
                    ]),
                  );
                },
              );
            },
          ),
        ]),
      ),
    );
  }

  Widget _sportsMessage(IconData icon, String title, String message) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white10)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 30, color: Colors.white70),
      const SizedBox(height: 12),
      Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 7),
      Text(message, style: const TextStyle(color: _muted, height: 1.5)),
    ]),
  );
}

class SourceCatalogPage extends StatefulWidget {
  const SourceCatalogPage({super.key, required this.title, required this.type, required this.emptyMessage});
  final String title;
  final String type;
  final String emptyMessage;
  @override
  State<SourceCatalogPage> createState() => _SourceCatalogPageState();
}

class _SourceCatalogPageState extends State<SourceCatalogPage> {
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _items = [];
  int _page = 0;
  int _totalPages = 1;
  bool _loading = true;
  bool _loadingMore = false;
  Object? _error;
  bool _hasLoaded = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadFirstPage();
  }

  @override
  void didUpdateWidget(covariant SourceCatalogPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.type != widget.type) _loadFirstPage();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _loadingMore || _loading) return;
    if (_scrollController.position.extentAfter < 700) _loadNextPage();
  }

  Future<Map<String, dynamic>> _requestPage(int page) async {
    if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) throw const _CatalogConfigurationException();
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.parse('$base/api/app/unified-catalog').replace(queryParameters: {'type': widget.type, 'page': '$page'});
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
    try {
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
      final response = await request.close().timeout(const Duration(seconds: 35));
      final body = await response.transform(utf8.decoder).join();
      dynamic decoded;
      try { decoded = jsonDecode(body); } catch (_) {
        throw Exception('Réponse invalide du catalogue TMDB (HTTP ${response.statusCode}).');
      }
      if (response.statusCode != 200) {
        final message = decoded is Map ? (decoded['error'] ?? decoded['message']) : null;
        throw Exception(message?.toString() ?? 'Catalogue TMDB indisponible (HTTP ${response.statusCode}).');
      }
      if (decoded is! Map || decoded['items'] is! List) throw Exception('Réponse du catalogue TMDB sans liste de titres.');
      return Map<String, dynamic>.from(decoded);
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _loadFirstPage() async {
    setState(() { _loading = true; _loadingMore = false; _error = null; _items.clear(); _page = 0; _totalPages = 1; _hasLoaded = false; });
    try {
      final result = await _requestPage(1);
      if (!mounted) return;
      final raw = result['items'] as List;
      setState(() {
        _items.addAll(raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)));
        _page = (result['page'] as num?)?.toInt() ?? 1;
        _totalPages = (result['totalPages'] as num?)?.toInt() ?? 1;
        _loading = false;
        _hasLoaded = true;
      });
    } catch (error) {
      if (mounted) setState(() { _error = error; _loading = false; _hasLoaded = true; });
    }
  }

  Future<void> _loadNextPage() async {
    if (_loadingMore || _loading || _page >= _totalPages) return;
    setState(() => _loadingMore = true);
    try {
      final result = await _requestPage(_page + 1);
      if (!mounted) return;
      final existing = _items.map((item) => item['metadataId']?.toString()).whereType<String>().toSet();
      final raw = result['items'] as List;
      final incoming = raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item))
          .where((item) => !existing.contains(item['metadataId']?.toString())).toList();
      setState(() {
        _items.addAll(incoming);
        _page = (result['page'] as num?)?.toInt() ?? _page + 1;
        _totalPages = (result['totalPages'] as num?)?.toInt() ?? _totalPages;
        _loadingMore = false;
      });
    } catch (error) {
      if (mounted) setState(() { _loadingMore = false; _error = error; });
    }
  }

  void _refresh() => _loadFirstPage();

  @override
  Widget build(BuildContext context) {
    if (_loading && _items.isEmpty) return const Center(child: CircularProgressIndicator(color: _red));
    if (_error != null && _items.isEmpty) {
      final missingConfig = _error is _CatalogConfigurationException;
      return Center(child: Padding(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(missingConfig ? Icons.settings_outlined : Icons.cloud_off_outlined, size: 54, color: _red),
            const SizedBox(height: 18),
            Text(widget.title, style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(missingConfig ? widget.emptyMessage : _error.toString().replaceFirst('Exception: ', ''),
              textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, height: 1.5)),
            if (!missingConfig) ...[const SizedBox(height: 18), FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Réessayer'))],
          ],
        )),
      ));
    }
    if (_hasLoaded && _items.isEmpty) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.movie_filter_outlined, size: 52, color: _muted),
        const SizedBox(height: 14),
        Text('Aucun contenu trouvé', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 28), child: Text(
          'Le catalogue TMDB n’a renvoyé aucun titre. Les add-ons servent à trouver les flux vidéo après avoir choisi un film ou une série.',
          textAlign: TextAlign.center, style: TextStyle(color: _muted))),
        const SizedBox(height: 16),
        FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Actualiser')),
      ]));
    }
    return RefreshIndicator(
      onRefresh: _loadFirstPage,
      color: _red,
      child: GridView.builder(
        key: PageStorageKey<String>('catalog-${widget.type}'),
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 190, mainAxisExtent: 285, crossAxisSpacing: 14, mainAxisSpacing: 18),
        itemCount: _items.length + (_loadingMore || _page < _totalPages ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= _items.length) {
            if (_error != null) return Center(child: TextButton.icon(onPressed: _loadNextPage, icon: const Icon(Icons.refresh), label: const Text('Réessayer')));
            return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(color: _red)));
          }
          final item = _items[index];
          final title = (item['title'] ?? 'Sans titre').toString();
          final year = item['year']?.toString() ?? '';
          final poster = (item['posterUrl'] ?? '').toString();
          return InkWell(
            onTap: () => _openDetailsPage(context, item),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: SizedBox(width: double.infinity, child: poster.isEmpty
                  ? Container(color: _surface, child: const Icon(Icons.movie_outlined, size: 42, color: _muted))
                  : CachedNetworkImage(imageUrl: poster, fit: BoxFit.cover, fadeInDuration: Duration.zero,
                      placeholder: (_, __) => Container(color: _surface),
                      errorWidget: (_, __, ___) => Container(color: _surface, child: const Icon(Icons.broken_image_outlined, color: _muted, size: 38))),
              ))),
              const SizedBox(height: 8),
              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
              if (year.isNotEmpty) Text(year, style: const TextStyle(color: _muted, fontSize: 12)),
            ]),
          );
        },
      ),
    );
  }
}

class _CatalogConfigurationException implements Exception {
  const _CatalogConfigurationException();
}

class _SearchDialog extends StatefulWidget {
  const _SearchDialog({required this.onOpenDetails});
  final ValueChanged<Map<String, dynamic>> onOpenDetails;
  @override
  State<_SearchDialog> createState() => _SearchDialogState();
}

class _SearchDialogState extends State<_SearchDialog> {
  final TextEditingController _controller = TextEditingController();
  late final Future<List<Map<String, dynamic>>> _catalogue = _loadCatalogue();

  Future<List<Map<String, dynamic>>> _loadType(String type) async {
    if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) return [];
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.getUrl(Uri.parse('$base/api/app/unified-catalog?type=$type'));
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
      final response = await request.close().timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return [];
      final decoded = jsonDecode(await response.transform(utf8.decoder).join());
      final raw = decoded is Map ? decoded['items'] : null;
      if (raw is! List) return [];
      return raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
    } catch (_) {
      return [];
    } finally {
      client.close(force: true);
    }
  }

  Future<List<Map<String, dynamic>>> _loadCatalogue() async {
    final results = await Future.wait([_loadType('movie'), _loadType('show')]);
    return [...results[0], ...results[1]];
  }

  String? _image(Map<String, dynamic> item) {
    final poster = (item['posterUrl'] ?? '').toString();
    return poster.isEmpty ? null : poster;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 700;
    return Dialog(
      backgroundColor: const Color(0xFF151515),
      insetPadding: EdgeInsets.symmetric(horizontal: wide ? 48 : 12, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 760, maxHeight: MediaQuery.sizeOf(context).height * 0.82),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(child: Text('Rechercher', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900))),
                  IconButton(tooltip: 'Fermer', onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Films, séries, titres…',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _controller.text.isEmpty
                      ? null
                      : IconButton(tooltip: 'Effacer', onPressed: () { _controller.clear(); setState(() {}); }, icon: const Icon(Icons.close)),
                  filled: true,
                  fillColor: const Color(0xFF252525),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: _catalogue,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: _red));
                    }
                    if (snapshot.hasError || snapshot.data == null || snapshot.data!.isEmpty) {
                      return const Center(
                        child: Text('Aucun catalogue disponible. Activez un add-on compatible.', textAlign: TextAlign.center, style: TextStyle(color: _muted)),
                      );
                    }
                    final query = _controller.text.trim().toLowerCase();
                    if (query.isEmpty) {
                      return const Center(child: Text('Saisissez un titre pour rechercher dans les add-ons.', style: TextStyle(color: _muted)));
                    }
                    final results = snapshot.data!.where((item) {
                      final title = (item['title'] ?? '').toString().toLowerCase();
                      final summary = (item['summary'] ?? '').toString().toLowerCase();
                      return title.contains(query) || summary.contains(query);
                    }).take(60).toList();
                    if (results.isEmpty) {
                      return const Center(child: Text('Aucun résultat trouvé.', style: TextStyle(color: _muted)));
                    }
                    return ListView.separated(
                      itemCount: results.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFF303030)),
                      itemBuilder: (context, index) {
                        final item = results[index];
                        final image = _image(item);
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(vertical: 5),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: SizedBox(
                              width: 48,
                              height: 68,
                              child: image == null
                                  ? const ColoredBox(color: _surface, child: Icon(Icons.movie_outlined, color: _muted))
                                  : CachedNetworkImage(imageUrl: image, fit: BoxFit.cover, errorWidget: (_, __, ___) => const ColoredBox(color: _surface)),
                            ),
                          ),
                          title: Text((item['title'] ?? 'Sans titre').toString(), maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text([
                            if ((item['year'] ?? '').toString().isNotEmpty) item['year'].toString(),
                            (item['type'] ?? '').toString() == 'show' ? 'Série' : 'Film',
                          ].join(' • '), style: const TextStyle(color: _muted)),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => widget.onOpenDetails(item),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}




class WatchHistoryPage extends StatefulWidget {
  const WatchHistoryPage({super.key});
  @override
  State<WatchHistoryPage> createState() => _WatchHistoryPageState();
}

class _WatchHistoryPageState extends State<WatchHistoryPage> {
  late Future<List<Map<String, dynamic>>> _history = _loadHistory();

  Future<List<Map<String, dynamic>>> _loadHistory() async {
    final result = await _watchStateRequest('GET');
    final raw = result['items'];
    return raw is List ? raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList() : <Map<String, dynamic>>[];
  }

  Future<void> _refresh() async {
    final next = _loadHistory();
    setState(() => _history = next);
    await next;
  }

  Future<void> _remove(Map<String, dynamic> item) async {
    try {
      await _watchStateRequest('DELETE', itemId: item['item_id'].toString(), type: item['item_type'].toString());
      await _refresh();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_t('history')), actions: [
        IconButton(tooltip: 'Actualiser', onPressed: _refresh, icon: const Icon(Icons.refresh)),
      ]),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _history,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator(color: _red));
          if (snapshot.hasError) return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.cloud_off_outlined, size: 46, color: _red),
            const SizedBox(height: 12),
            Text(snapshot.error.toString(), textAlign: TextAlign.center),
            TextButton(onPressed: _refresh, child: const Text('Réessayer')),
          ]));
          final items = snapshot.data ?? [];
          if (items.isEmpty) return const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.history_rounded, size: 54, color: _muted),
            SizedBox(height: 12),
            Text('Votre historique est vide', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            SizedBox(height: 6),
            Text('Les films et séries regardés apparaîtront ici.', style: TextStyle(color: _muted)),
          ]));
          return RefreshIndicator(
            color: _red,
            onRefresh: _refresh,
            child: ListView.separated(
              padding: const EdgeInsets.all(14),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(color: Colors.white12),
              itemBuilder: (context, index) {
                final item = items[index];
                final position = (item['position_ms'] as num?)?.toInt() ?? 0;
                final duration = (item['duration_ms'] as num?)?.toInt() ?? 0;
                final progress = duration > 0 ? (position / duration).clamp(0.0, 1.0) : 0.0;
                final poster = (item['poster_url'] ?? '').toString();
                final type = item['item_type'] == 'movie' ? 'movie' : 'tv';
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 5),
                  leading: SizedBox(
                    width: 54,
                    height: 78,
                    child: poster.startsWith('https://')
                      ? CachedNetworkImage(imageUrl: poster, fit: BoxFit.cover, errorWidget: (_, __, ___) => const Icon(Icons.movie_outlined))
                      : const Icon(Icons.movie_outlined, color: _muted),
                  ),
                  title: Text((item['title'] ?? 'Sans titre').toString(), maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item['item_type'] == 'movie' ? 'Film' : 'Série', style: const TextStyle(color: _muted, fontSize: 11)),
                    const SizedBox(height: 7),
                    LinearProgressIndicator(value: progress, minHeight: 3, backgroundColor: Colors.white12, color: _red),
                    const SizedBox(height: 4),
                    Text(duration > 0 ? '${(position ~/ 60000)} min regardées sur ${(duration ~/ 60000)} min' : 'Progression enregistrée', style: const TextStyle(color: _muted, fontSize: 11)),
                  ]),
                  trailing: IconButton(tooltip: 'Retirer de l’historique', onPressed: () => _remove(item), icon: const Icon(Icons.delete_outline)),
                  onTap: () => _openDetailsPage(context, {
                    'id': item['item_id'],
                    'tmdbId': int.tryParse((item['item_id'] ?? '').toString()),
                    'mediaType': type,
                    'type': item['item_type'],
                    'title': item['title'],
                    'summary': item['summary'],
                    'year': item['year'],
                    'posterUrl': item['poster_url'],
                  }),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _ProfileManagerDialog extends StatefulWidget {
  const _ProfileManagerDialog();
  @override
  State<_ProfileManagerDialog> createState() => _ProfileManagerDialogState();
}

class _ProfileManagerDialogState extends State<_ProfileManagerDialog> {
  late Future<Map<String, dynamic>> _future = _profileRequest('GET');
  bool _busy = false;

  Future<void> _refresh() async {
    setState(() => _future = _profileRequest('GET'));
    await _future;
  }

  Future<void> _createProfile() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Nouveau profil'),
        content: TextField(controller: controller, autofocus: true, maxLength: 32, decoration: const InputDecoration(labelText: 'Nom du profil')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Créer')),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty) return;
    setState(() => _busy = true);
    try {
      await _profileRequest('POST', data: {'displayName': name});
      await _refresh();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _renameProfile(Map<String, dynamic> profile) async {
    final controller = TextEditingController(text: (profile['display_name'] ?? '').toString());
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Renommer le profil'),
        content: TextField(controller: controller, autofocus: true, maxLength: 32, decoration: const InputDecoration(labelText: 'Nom du profil')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Enregistrer')),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty) return;
    setState(() => _busy = true);
    try {
      await _profileRequest('PATCH', profileKey: profile['profile_key'].toString(), data: {'displayName': name});
      await _refresh();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteProfile(Map<String, dynamic> profile) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Supprimer ce profil ?'),
        content: Text('Le profil « ${profile['display_name']} », ses favoris et son historique seront supprimés de cet appareil.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _busy = true);
    try {
      await _profileRequest('DELETE', profileKey: profile['profile_key'].toString());
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getString('active_profile_key') == profile['profile_key']) {
        await prefs.setString('active_profile_key', 'default');
      }
      await _refresh();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _selectProfile(Map<String, dynamic> profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('active_profile_key', profile['profile_key'].toString());
    await prefs.setString('active_profile_name', profile['display_name'].toString());
    if (mounted) {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(SnackBar(content: Text('Profil actif : ${profile['display_name']}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _surface,
      title: const Text('Choisir un profil'),
      content: SizedBox(
        width: 420,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator(color: _red)));
            if (snapshot.hasError) return Column(mainAxisSize: MainAxisSize.min, children: [
              Text(snapshot.error.toString()),
              TextButton(onPressed: _refresh, child: const Text('Réessayer')),
            ]);
            final raw = snapshot.data?['profiles'];
            final profiles = raw is List ? raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList() : <Map<String, dynamic>>[];
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final profile in profiles)
                  FutureBuilder<String>(
                    future: _getActiveProfileKey(),
                    builder: (context, activeSnapshot) {
                      final key = profile['profile_key'].toString();
                      final active = activeSnapshot.data == key;
                      return ListTile(
                        enabled: !_busy,
                        leading: CircleAvatar(backgroundColor: active ? _red : const Color(0xFF343434), child: Icon(profile['is_default'] == true ? Icons.person : Icons.face)),
                        title: Text((profile['display_name'] ?? 'Profil').toString()),
                        subtitle: Text(active ? 'Profil actuel' : (profile['is_default'] == true ? 'Principal' : 'Profil de cet appareil')),
                        onTap: () => _selectProfile(profile),
                        trailing: PopupMenuButton<String>(
                          enabled: !_busy,
                          onSelected: (action) {
                            if (action == 'rename') _renameProfile(profile);
                            if (action == 'delete') _deleteProfile(profile);
                          },
                          itemBuilder: (_) => [
                            const PopupMenuItem(value: 'rename', child: Text('Renommer')),
                            if (profile['is_default'] != true) const PopupMenuItem(value: 'delete', child: Text('Supprimer')),
                          ],
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 8),
                Align(alignment: Alignment.centerLeft, child: Text('Maximum : ${snapshot.data?['maxProfiles'] ?? 6} profils sur cet appareil.', style: const TextStyle(color: _muted, fontSize: 12))),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : _refresh, child: const Text('Actualiser')),
        FilledButton.icon(onPressed: _busy ? null : _createProfile, icon: const Icon(Icons.add), label: const Text('Ajouter')),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer')),
      ],
    );
  }
}

class _AppSettingsDialog extends StatefulWidget {
  const _AppSettingsDialog();
  @override
  State<_AppSettingsDialog> createState() => _AppSettingsDialogState();
}

class _AppSettingsDialogState extends State<_AppSettingsDialog> {
  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      final saved = prefs.getInt('player_controls_hide_delay') ?? 4;
      if (mounted && {3, 4, 6, 8}.contains(saved)) _playerControlsHideDelaySeconds.value = saved;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _surface,
      title: Text(_t('app_settings')),
      content: ValueListenableBuilder<int>(
        valueListenable: _playerControlsHideDelaySeconds,
        builder: (context, seconds, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_t('language'), style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _appLanguageCode.value,
              items: [
                DropdownMenuItem(value: 'fr', child: Text(_t('french'))),
                DropdownMenuItem(value: 'en', child: Text(_t('english'))),
                DropdownMenuItem(value: 'mfe', child: Text(_t('creole'))),
              ],
              onChanged: (value) async {
                if (value == null) return;
                _appLanguageCode.value = value;
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString('app_language_code', value);
              },
            ),
            const SizedBox(height: 18),
            Text(_t('video_player'), style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(_t('hide_delay_help'), style: const TextStyle(color: _muted)),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: seconds,
              decoration: InputDecoration(labelText: _t('hide_after')),
              items: const [
                DropdownMenuItem(value: 3, child: Text('3 secondes')),
                DropdownMenuItem(value: 4, child: Text('4 secondes')),
                DropdownMenuItem(value: 6, child: Text('6 secondes')),
                DropdownMenuItem(value: 8, child: Text('8 secondes')),
              ],
              onChanged: (value) async {
                if (value == null) return;
                _playerControlsHideDelaySeconds.value = value;
                final prefs = await SharedPreferences.getInstance();
                await prefs.setInt('player_controls_hide_delay', value);
              },
            ),
            const SizedBox(height: 14),
            const Text('La qualité vidéo, les pistes audio et les sous-titres dépendent des options réellement proposées par le flux.', style: TextStyle(color: _muted, fontSize: 12)),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(_t('close'))],
    );
  }
}

class IptvPlaylistPage extends StatefulWidget {
  const IptvPlaylistPage({super.key});
  @override
  State<IptvPlaylistPage> createState() => _IptvPlaylistPageState();
}

class _IptvPlaylistPageState extends State<IptvPlaylistPage> {
  static const _storageKey = 'ultimate_stream_iptv_channels_v1';
  final TextEditingController _search = TextEditingController();
  List<Map<String, String>> _channels = [];
  String _group = 'Tous';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _channels = decoded.whereType<Map>().map((item) =>
            item.map((key, value) => MapEntry(key.toString(), value.toString()))).toList();
        }
      }
    } catch (_) {
      _error = 'La playlist enregistrée est illisible. Vous pouvez en importer une nouvelle.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _importPlaylist() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['m3u', 'm3u8'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.single;
      final bytes = file.bytes ?? (file.path != null ? await File(file.path!).readAsBytes() : null);
      if (bytes == null || bytes.isEmpty) throw Exception('Le fichier est vide ou inaccessible.');
      if (bytes.length > 5 * 1024 * 1024) throw Exception('La playlist dépasse la limite de 5 Mo.');
      final text = utf8.decode(bytes, allowMalformed: true);
      final parsed = parseM3uPlaylist(text);
      if (parsed.isEmpty) throw Exception('Aucune chaîne valide trouvée dans ce fichier M3U.');
      final named = parsed.map((channel) => {
        ...channel,
        'playlist': file.name,
      }).toList();
      final prefs = await SharedPreferences.getInstance();
      final combined = [..._channels, ...named];
      final unique = <String, Map<String, String>>{};
      for (final channel in combined) {
        unique['${channel['url']}'] = channel;
      }
      final next = unique.values.take(10000).toList();
      await prefs.setString(_storageKey, jsonEncode(next));
      if (!mounted) return;
      setState(() {
        _channels = next;
        _group = 'Tous';
        _error = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${parsed.length} chaînes importées depuis ${file.name}.')));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))));
    }
  }

  Future<void> _clearPlaylist() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Effacer les chaînes ?'),
        content: const Text('Toutes les chaînes importées sur cet appareil seront supprimées.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Effacer')),
        ],
      ),
    );
    if (confirmed != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    if (mounted) setState(() { _channels = []; _group = 'Tous'; });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groups = <String>{'Tous', ..._channels.map((item) => item['group'] ?? '').where((value) => value.isNotEmpty)}.toList()
      ..sort((a, b) => a == 'Tous' ? -1 : b == 'Tous' ? 1 : a.compareTo(b));
    final query = _search.text.trim().toLowerCase();
    final filtered = _channels.where((channel) {
      final matchesGroup = _group == 'Tous' || channel['group'] == _group;
      final matchesQuery = query.isEmpty ||
        (channel['title'] ?? '').toLowerCase().contains(query) ||
        (channel['group'] ?? '').toLowerCase().contains(query);
      return matchesGroup && matchesQuery;
    }).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(_t('iptv')),
        actions: [
          IconButton(tooltip: _t('import_playlist'), onPressed: _importPlaylist, icon: const Icon(Icons.playlist_add_rounded)),
          if (_channels.isNotEmpty) IconButton(tooltip: 'Effacer les chaînes', onPressed: _clearPlaylist, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: _loading
        ? const Center(child: CircularProgressIndicator(color: _red))
        : Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(children: [
                Expanded(child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: _t('search_channel'),
                    filled: true,
                    fillColor: _surface,
                    border: OutlineInputBorder(borderSide: BorderSide.none),
                  ),
                )),
                const SizedBox(width: 10),
                IconButton.filled(onPressed: _importPlaylist, tooltip: _t('import_playlist'), icon: const Icon(Icons.add)),
              ]),
            ),
            if (_channels.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(children: [
                  Expanded(child: Text('${_channels.length} chaînes enregistrées sur cet appareil', style: const TextStyle(color: _muted, fontSize: 12))),
                  DropdownButton<String>(
                    value: groups.contains(_group) ? _group : 'Tous',
                    items: groups.map((group) => DropdownMenuItem(value: group, child: Text(group, overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (value) => setState(() => _group = value ?? 'Tous'),
                  ),
                ]),
              ),
            Expanded(
              child: _channels.isEmpty
                ? Center(child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.live_tv_outlined, size: 56, color: _red),
                      const SizedBox(height: 14),
                      Text(_t('no_playlist'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Text(_t('no_playlist_help'), textAlign: TextAlign.center, style: const TextStyle(color: _muted, height: 1.5)),
                      const SizedBox(height: 16),
                      FilledButton.icon(onPressed: _importPlaylist, icon: const Icon(Icons.upload_file), label: Text(_t('import_playlist'))),
                    ]),
                  ))
                : filtered.isEmpty
                  ? const Center(child: Text('Aucune chaîne ne correspond à votre recherche.', style: TextStyle(color: _muted)))
                  : FocusTraversalGroup(
                      policy: OrderedTraversalPolicy(),
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.white12),
                        itemBuilder: (context, index) {
                          final channel = filtered[index];
                          final logo = channel['logo'] ?? '';
                          return ListTile(
                            autofocus: index == 0,
                            leading: SizedBox(
                              width: 52, height: 42,
                              child: logo.startsWith('https://')
                                ? CachedNetworkImage(imageUrl: logo, fit: BoxFit.contain, errorWidget: (_, __, ___) => const Icon(Icons.live_tv))
                                : const Icon(Icons.live_tv, color: _red, size: 30),
                            ),
                            title: Text(channel['title'] ?? 'Chaîne', maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text([
                              if ((channel['group'] ?? '').isNotEmpty) channel['group']!,
                              if ((channel['playlist'] ?? '').isNotEmpty) channel['playlist']!,
                            ].join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis),
                            trailing: const Icon(Icons.play_circle_outline_rounded, color: _red),
                            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                              builder: (_) => _DirectSourcePlayerPage(url: channel['url']!, title: channel['title'] ?? 'Chaîne IPTV'),
                            )),
                          );
                        },
                      ),
                    ),
            ),
          ]),
    );
  }
}

), '');
  final suffix = profileKey == null ? '' : '/${Uri.encodeComponent(profileKey)}';
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.openUrl(method, Uri.parse('$base/api/app/profiles$suffix'));
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set('X-Installation-Id', await _getInstallationId());
    request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    if (data != null) {
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(data));
    }
    final response = await request.close().timeout(const Duration(seconds: 20));
    final decoded = jsonDecode(await response.transform(utf8.decoder).join());
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(decoded is Map ? decoded['error'] ?? 'Gestion des profils impossible.' : 'Gestion des profils impossible.');
    }
    return decoded is Map ? Map<String, dynamic>.from(decoded) : <String, dynamic>{};
  } finally {
    client.close(force: true);
  }
}

Future<Map<String, dynamic>> _favoriteRequest(String method, {Map<String, dynamic>? data, String? itemId, String? type}) async {
  if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) throw Exception('Configuration de l’API Ultimate Stream absente.');
  final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
  final uri = Uri.parse('$base/api/app/favorites').replace(queryParameters: method == 'DELETE' ? {'itemId': itemId ?? '', 'type': type ?? ''} : null);
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.openUrl(method, uri);
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    if (data != null) { request.headers.contentType = ContentType.json; request.write(jsonEncode(data)); }
    final response = await request.close().timeout(const Duration(seconds: 20));
    final decoded = jsonDecode(await response.transform(utf8.decoder).join());
    if (response.statusCode < 200 || response.statusCode >= 300) throw Exception(decoded is Map ? decoded['error'] ?? 'Erreur des favoris.' : 'Erreur des favoris.');
    if (decoded is! Map) return <String, dynamic>{};
    return Map<String, dynamic>.from(decoded);
  } finally { client.close(force: true); }
}

Future<List<Map<String, dynamic>>> _loadFavorites() async {
  final response = await _favoriteRequest('GET');
  final raw = response['items'];
  return raw is List ? raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList() : <Map<String, dynamic>>[];
}

Future<Map<String, dynamic>> _fetchAppJson(String path) async {
  if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) {
    throw Exception("L’API Ultimate Stream n’est pas configurée.");
  }
  final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.getUrl(Uri.parse('$base$path'));
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    final response = await request.close().timeout(const Duration(seconds: 20));
    final body = await response.transform(utf8.decoder).join();
    final decoded = jsonDecode(body);
    if (response.statusCode != 200) {
      throw Exception(decoded is Map ? decoded['error'] ?? 'Erreur de service.' : 'Erreur de service.');
    }
    if (decoded is! Map) throw Exception('Réponse du service invalide.');
    return Map<String, dynamic>.from(decoded);
  } finally {
    client.close(force: true);
  }
}


class _AddonsSettingsDialog extends StatefulWidget {
  const _AddonsSettingsDialog();
  @override
  State<_AddonsSettingsDialog> createState() => _AddonsSettingsDialogState();
}

class _AddonsSettingsDialogState extends State<_AddonsSettingsDialog> {
  late Future<Map<String, dynamic>> _future = _fetchAppJson('/api/app/sources');
  final Set<String> _busy = {};

  Future<void> _toggle(String sourceId, bool enabled) async {
    setState(() => _busy.add(sourceId));
    try {
      final result = await _postAppJson('/api/app/sources/preferences', {
        'sourceId': sourceId, 'enabled': enabled,
      });
      if (result['enabled'] == enabled) {
        setState(() => _future = _fetchAppJson('/api/app/sources'));
      }
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _busy.remove(sourceId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _surface,
      title: const Text('Paramètres · Add-ons'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 460,
            child: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator(color: _red)));
            }
            if (snapshot.hasError) return Text('Impossible de charger les add-ons : ${snapshot.error}');
            final raw = snapshot.data?['sources'];
            final sources = raw is List ? raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : <Map<String, dynamic>>[];
            if (sources.isEmpty) {
              return const Text('Aucun add-on installé pour le moment. Les extensions autorisées seront ajoutées depuis le panneau d’administration, puis apparaîtront ici.');
            }
            return SizedBox(
              height: 360,
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: sources.length,
                separatorBuilder: (_, __) => const Divider(color: Colors.white12),
                itemBuilder: (context, index) {
                  final source = sources[index];
                  final id = (source['sourceId'] ?? '').toString();
                  final enabled = source['enabled'] == true;
                  return SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text((source['name'] ?? id).toString()),
                    subtitle: Text('Version ${source['version'] ?? '—'} · ${source['status'] ?? 'installé'}'),
                    value: enabled,
                    activeThumbColor: _red,
                    onChanged: _busy.contains(id) ? null : (value) => _toggle(id, value),
                  );
                },
              ),
            );
            },
          ),
          ),
          const SizedBox(height: 12),
          const Text('This product uses the TMDB API but is not endorsed or certified by TMDB.', style: TextStyle(color: _muted, fontSize: 11)),
        ],
      ),
      actions: [
        TextButton(onPressed: () => setState(() => _future = _fetchAppJson('/api/app/sources')), child: const Text('Actualiser')),
        FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer')),
      ],
    );
  }
}

Future<Map<String, dynamic>> _postAppJson(String path, Map<String, dynamic> data) async {
  if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) throw Exception('Configuration de l’API absente.');
  final base = _apiBaseUrl.endsWith('/') ? _apiBaseUrl.substring(0, _apiBaseUrl.length - 1) : _apiBaseUrl;
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.postUrl(Uri.parse('$base$path'));
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.contentType = ContentType.json;
    request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    request.write(jsonEncode(data));
    final response = await request.close().timeout(const Duration(seconds: 20));
    final decoded = jsonDecode(await response.transform(utf8.decoder).join());
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(decoded is Map ? decoded['error'] ?? 'Enregistrement impossible.' : 'Enregistrement impossible.');
    }
    return decoded is Map ? Map<String, dynamic>.from(decoded) : <String, dynamic>{};
  } finally { client.close(force: true); }
}

void _openDetailsPage(BuildContext context, Map<String, dynamic> item) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _UnifiedDetailsSheet(item: item)));
}

class _UnifiedDetailsSheet extends StatefulWidget {
  const _UnifiedDetailsSheet({required this.item});
  final Map<String, dynamic> item;
  @override
  State<_UnifiedDetailsSheet> createState() => _UnifiedDetailsSheetState();
}

class _UnifiedDetailsSheetState extends State<_UnifiedDetailsSheet> {
  late Future<Map<String, dynamic>> _future;
  bool _starting = false;
  bool _savingFavorite = false;
  final Map<int, Future<List<Map<String, dynamic>>>> _episodeFutures = {};

  Future<void> _saveToList(Map<String, dynamic> details) async {
    if (_savingFavorite) return;
    final rawId = details['tmdbId'] ?? widget.item['tmdbId'] ?? details['id'] ?? widget.item['id'];
    final itemId = rawId is num ? rawId.toInt().toString() : int.tryParse(rawId?.toString() ?? '')?.toString();
    final type = (widget.item['mediaType'] ?? details['mediaType']) == 'movie' || widget.item['type'] == 'movie' ? 'movie' : 'show';
    if (itemId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Identifiant du titre indisponible : impossible de l’ajouter à Ma liste.')));
      return;
    }
    setState(() => _savingFavorite = true);
    try {
      await _favoriteRequest('POST', data: {
        'itemId': itemId,
        'type': type,
        'title': (details['title'] ?? widget.item['title'] ?? 'Sans titre').toString(),
        'summary': (details['overview'] ?? details['summary'] ?? widget.item['summary'] ?? '').toString(),
        'year': (details['year'] ?? widget.item['year'] ?? '').toString(),
        'posterUrl': (details['posterUrl'] ?? widget.item['posterUrl'] ?? '').toString(),
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ajouté à Ma liste.')));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ajout impossible : $error')));
    } finally {
      if (mounted) setState(() => _savingFavorite = false);
    }
  }
  @override
  void initState() {
    super.initState();
    final id = widget.item['tmdbId'];
    final type = widget.item['mediaType'] == 'movie' ? 'movie' : 'tv';
    _future = id is num
        ? _fetchAppJson('/api/app/metadata/details?id=$id&type=$type')
        : Future.value(widget.item);
  }

  Future<List<Map<String, dynamic>>> _loadSeasonEpisodes(int seasonNumber) async {
    final id = widget.item['tmdbId'];
    if (id is! num) return [];
    final data = await _fetchAppJson('/api/app/metadata/season?id=$id&season=$seasonNumber');
    final raw = data['episodes'];
    return raw is List ? raw.whereType<Map>().map((episode) => Map<String, dynamic>.from(episode)).toList() : <Map<String, dynamic>>[];
  }

  Future<void> _play({int? seasonNumber, int? episodeNumber, String? episodeTitle}) async {
    setState(() => _starting = true);
    try {
      final tmdbId = widget.item['tmdbId'];
      if (tmdbId is! num) throw Exception('Identifiant TMDB indisponible pour ce titre.');
      final mediaType = widget.item['mediaType'] == 'movie' ? 'movie' : 'series';
      final episodeQuery = seasonNumber != null && episodeNumber != null
          ? '&season=$seasonNumber&episode=$episodeNumber'
          : '';
      final data = await _fetchAppJson('/api/app/source-playback-options?tmdbId=${tmdbId.toInt()}&type=$mediaType$episodeQuery');
      final raw = data['options'];
      final options = raw is List
          ? raw.whereType<Map>().map((entry) => Map<String, dynamic>.from(entry)).toList()
          : <Map<String, dynamic>>[];
      if (!mounted) return;
      if (options.isEmpty) {
        throw Exception('Aucun flux autorisé trouvé dans les add-ons activés.');
      }
      Map<String, dynamic>? selected;
      if (options.length == 1) {
        selected = options.first;
      } else {
        selected = await showDialog<Map<String, dynamic>>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: _surface,
            title: const Text('Choisir une source vidéo'),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final option in options)
                    ListTile(
                      leading: const Icon(Icons.play_circle_outline, color: _red),
                      title: Text((option['sourceName'] ?? 'Add-on').toString()),
                      subtitle: Text([
                        (option['quality'] ?? '').toString(),
                        (option['language'] ?? '').toString(),
                        (option['format'] ?? '').toString().toUpperCase(),
                      ].where((value) => value.isNotEmpty).join(' · ').isEmpty
                          ? 'Flux vidéo disponible'
                          : [
                              (option['quality'] ?? '').toString(),
                              (option['language'] ?? '').toString(),
                              (option['format'] ?? '').toString().toUpperCase(),
                            ].where((value) => value.isNotEmpty).join(' · ')),
                      onTap: () => Navigator.pop(dialogContext, option),
                    ),
                ],
              ),
            ),
          ),
        );
      }
      if (selected == null || !mounted) return;
      Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(
        builder: (_) => _DirectSourcePlayerPage(
          url: (selected!['url'] ?? '').toString(),
          title: (episodeTitle ?? widget.item['title'] ?? 'Lecture').toString(),
        ),
      ));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lecture indisponible : $error')));
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final backdrop = (item['backdropUrl'] ?? item['posterUrl'] ?? '').toString();
    final isSeries = item['mediaType'] != 'movie' && item['type'] == 'show';
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snapshot) {
            final details = snapshot.data ?? item;
            final title = (details['title'] ?? item['title'] ?? '').toString();
            final overview = (details['overview'] ?? details['summary'] ?? item['summary'] ?? 'Aucun résumé disponible.').toString();
            final cast = details['cast'] is List ? details['cast'] as List : const [];
            final seasons = details['seasons'] is List ? details['seasons'] as List : const [];
            final width = MediaQuery.of(context).size.width;
            final wide = width >= 850;
            final heroHeight = wide ? 570.0 : 510.0;
            return ListView(
              padding: EdgeInsets.zero,
              children: [
                SizedBox(
                  height: heroHeight,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (backdrop.isNotEmpty)
                        CachedNetworkImage(
                          imageUrl: backdrop,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          errorWidget: (_, __, ___) => const ColoredBox(color: _surface),
                        )
                      else
                        const ColoredBox(color: _surface),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: .58),
                              Colors.black.withValues(alpha: .12),
                              _background.withValues(alpha: .92),
                              _background,
                            ],
                            stops: const [0, .30, .78, 1],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        left: 12,
                        right: 12,
                        child: Row(
                          children: [
                            Material(
                              color: Colors.black.withValues(alpha: .48),
                              shape: const CircleBorder(),
                              child: IconButton(
                                tooltip: 'Retour',
                                onPressed: () => Navigator.of(context).maybePop(),
                                icon: const Icon(Icons.arrow_back_rounded),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text('ULTIMATE STREAM', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.8, fontSize: 13)),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1180),
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(wide ? 42 : 22, 20, wide ? 42 : 22, 28),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.circular(4)),
                                    child: Text(isSeries ? 'SÉRIE' : 'FILM', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    title,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: wide ? 48 : 34, height: 1.04, fontWeight: FontWeight.w900, letterSpacing: -.6, shadows: const [Shadow(color: Colors.black87, blurRadius: 18)]),
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 9,
                                    runSpacing: 8,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      if ((details['year'] ?? item['year'] ?? '').toString().isNotEmpty)
                                        _detailMeta(Icons.calendar_today_outlined, (details['year'] ?? item['year']).toString()),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  ConstrainedBox(
                                    constraints: BoxConstraints(maxWidth: wide ? 680 : 560),
                                    child: Text(overview, maxLines: wide ? 4 : 3, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white.withValues(alpha: .92), fontSize: wide ? 15 : 14, height: 1.55)),
                                  ),
                                  const SizedBox(height: 22),
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 10,
                                    children: [
                                      FilledButton.icon(
                                        style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 15), textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                                        onPressed: _starting ? null : _play,
                                        icon: _starting ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.play_arrow_rounded, size: 25),
                                        label: Text(_starting ? 'Recherche d’une source…' : 'Lecture'),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: _savingFavorite ? null : () => _saveToList(details),
                                        icon: _savingFavorite
                                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                                            : const Icon(Icons.bookmark_add_outlined),
                                        label: Text(_savingFavorite ? 'Ajout…' : 'Ma liste'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.white,
                                          side: const BorderSide(color: Colors.white54),
                                          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (snapshot.connectionState == ConnectionState.waiting) ...[
                                    const SizedBox(height: 16),
                                    const LinearProgressIndicator(color: _red),
                                  ],
                                  if (snapshot.hasError)
                                    Padding(padding: const EdgeInsets.only(top: 10), child: Text('Certaines informations ne sont pas disponibles pour le moment.', style: TextStyle(color: Colors.white.withValues(alpha: .7), fontSize: 12))),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(wide ? 42 : 20, 8, wide ? 42 : 20, 42),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (cast.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            const Text('Distribution', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 9,
                              runSpacing: 9,
                              children: [
                                for (final person in cast.take(12))
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                                    decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white.withValues(alpha: .06))),
                                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                                      Text((person['name'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
                                      if ((person['character'] ?? '').toString().isNotEmpty)
                                        Text((person['character'] ?? '').toString(), style: const TextStyle(color: _muted, fontSize: 12)),
                                    ]),
                                  ),
                              ],
                            ),
                          ],
                          if (seasons.isNotEmpty) ...[
                            const SizedBox(height: 30),
                            const Text('Épisodes et saisons', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 10),
                            for (final season in seasons)
                              Builder(builder: (context) {
                                final seasonNumber = (season['seasonNumber'] as num?)?.toInt() ?? 0;
                                final future = _episodeFutures[seasonNumber];
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(10)),
                                  child: ExpansionTile(
                                    shape: const RoundedRectangleBorder(),
                                    collapsedShape: const RoundedRectangleBorder(),
                                    title: Text((season['name'] ?? 'Saison').toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
                                    subtitle: Text('${season['episodeCount'] ?? 0} épisodes', style: const TextStyle(color: _muted)),
                                    onExpansionChanged: (expanded) {
                                      if (expanded && !_episodeFutures.containsKey(seasonNumber)) {
                                        setState(() => _episodeFutures[seasonNumber] = _loadSeasonEpisodes(seasonNumber));
                                      }
                                    },
                                    children: [
                                      if (future == null)
                                        const ListTile(title: Text('Ouvrez cette saison pour charger les épisodes.'))
                                      else
                                        FutureBuilder<List<Map<String, dynamic>>>(
                                          future: future,
                                          builder: (context, episodeSnapshot) {
                                            if (episodeSnapshot.connectionState != ConnectionState.done) return const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator(color: _red)));
                                            final episodes = episodeSnapshot.data ?? [];
                                            if (episodes.isEmpty) return const ListTile(title: Text('Aucun épisode disponible.'));
                                            return Column(children: [
                                              for (final episode in episodes)
                                                ListTile(
                                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                                                  leading: ClipRRect(
                                                    borderRadius: BorderRadius.circular(6),
                                                    child: episode['stillUrl'] == null
                                                        ? Container(width: 104, height: 60, color: _background, child: const Icon(Icons.play_circle_outline))
                                                        : CachedNetworkImage(imageUrl: episode['stillUrl'].toString(), width: 104, height: 60, fit: BoxFit.cover),
                                                  ),
                                                  title: Text('${episode['episodeNumber'] ?? ''}. ${episode['title'] ?? 'Épisode'}', style: const TextStyle(fontWeight: FontWeight.w700)),
                                                  subtitle: Text((episode['overview'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted)),
                                                  trailing: IconButton(icon: const Icon(Icons.play_circle_fill_rounded, color: _red, size: 30), onPressed: () => _play(seasonNumber: seasonNumber, episodeNumber: (episode['episodeNumber'] as num?)?.toInt(), episodeTitle: (episode['title'] ?? 'Épisode').toString())),
                                                ),
                                            ]);
                                          },
                                        ),
                                    ],
                                  ),
                                );
                              }),
                          ],
                          if (cast.isEmpty && seasons.isEmpty)
                            const Text('Les informations complémentaires ne sont pas disponibles.', style: TextStyle(color: _muted)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _detailMeta(IconData icon, String label) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 15, color: Colors.white70),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
    ]);
  }

}

class _DirectSourcePlayerPage extends StatefulWidget {
  const _DirectSourcePlayerPage({required this.url, required this.title});
  final String url;
  final String title;

  @override
  State<_DirectSourcePlayerPage> createState() => _DirectSourcePlayerPageState();
}

class _DirectSourcePlayerPageState extends State<_DirectSourcePlayerPage> {
  late final Player _player = Player(
    configuration: const PlayerConfiguration(
      bufferSize: 64 * 1024 * 1024,
      protocolWhitelist: [
        'http', 'https', 'tcp', 'tls', 'crypto',
        'rtmp', 'rtmps', 'rtsp', 'udp', 'rtp', 'srt', 'rist',
      ],
    ),
  );
  late final VideoController _controller = VideoController(_player);
  String? _error;
  bool _opening = true;
  bool _controlsVisible = true;
  double _speed = 1.0;
  int _attempt = 0;
  Timer? _hideControlsTimer;
  bool _isSeekingPlayback = false;
  Duration _pendingSeekPosition = Duration.zero;

  @override
  void initState() {
    super.initState();
    _enterFullscreen();
    _openSource();
  }

  Future<void> _enterFullscreen() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  Future<void> _restoreSystemUi() async {
    _hideControlsTimer?.cancel();
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  String _streamTypeLabel() {
    final uri = Uri.tryParse(widget.url);
    final path = (uri?.path ?? '').toLowerCase();
    final extension = path.contains('.') ? path.split('.').last : '';
    const labels = <String, String>{
      'm3u8': 'HLS / M3U8', 'm3u': 'Playlist M3U', 'ts': 'MPEG-TS',
      'mpd': 'MPEG-DASH', 'mp4': 'MP4', 'm4v': 'M4V',
      'mkv': 'Matroska', 'mov': 'QuickTime', 'webm': 'WebM',
      'flv': 'FLV', 'avi': 'AVI', 'mp3': 'Audio MP3',
      'aac': 'Audio AAC', 'm4a': 'Audio M4A', 'ogg': 'Audio OGG',
      'opus': 'Audio Opus',
    };
    if (labels.containsKey(extension)) return labels[extension]!;
    switch (uri?.scheme.toLowerCase()) {
      case 'rtmp':
      case 'rtmps': return 'RTMP';
      case 'rtsp': return 'RTSP';
      case 'udp':
      case 'rtp': return 'Transport UDP/RTP';
      case 'srt': return 'SRT';
      case 'rist': return 'RIST';
      default: return 'Flux réseau automatique';
    }
  }

  bool _isSupportedNetworkUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null || !uri.hasAuthority || uri.host.isEmpty) return false;
    return const {
      'http', 'https', 'rtmp', 'rtmps', 'rtsp', 'udp', 'rtp', 'srt', 'rist',
    }.contains(uri.scheme.toLowerCase());
  }

  Future<void> _openSource() async {
    if (!_isSupportedNetworkUrl(widget.url)) {
      if (mounted) {
        setState(() {
          _opening = false;
          _error = 'Adresse de flux invalide ou protocole réseau non pris en charge.';
          _controlsVisible = true;
        });
      }
      return;
    }
    final attempt = ++_attempt;
    if (mounted) setState(() { _opening = true; _error = null; _controlsVisible = true; });
    try {
      // Stop the previous session before retrying or switching the source.
      await _player.stop();
      if (!mounted || attempt != _attempt) return;
      await _player.open(Media(widget.url.trim())).timeout(
        const Duration(seconds: 35),
        onTimeout: () => throw TimeoutException('Le flux ne répond pas après 35 secondes.'),
      );
      if (mounted && attempt == _attempt) {
        setState(() => _opening = false);
        _scheduleControlsHide();
      }
    } catch (error) {
      if (attempt == _attempt) {
        try {
          await _player.stop();
        } catch (_) {
          // Keep the original playback error for the user.
        }
      }
      if (mounted && attempt == _attempt) {
        final message = error is TimeoutException
            ? 'Le flux ne répond pas après 35 secondes. Vérifie la source ou réessaie.'
            : error.toString();
        setState(() { _opening = false; _error = message; _controlsVisible = true; });
      }
    }
  }

  String _formatPlaybackTime(Duration value) {
    final totalSeconds = value.inSeconds < 0 ? 0 : value.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$mm:$ss' : '$mm:$ss';
  }

  void _beginPlaybackSeek(double value) {
    _hideControlsTimer?.cancel();
    setState(() {
      _isSeekingPlayback = true;
      _pendingSeekPosition = Duration(milliseconds: value.round());
      _controlsVisible = true;
    });
  }

  void _updatePlaybackSeek(double value) {
    setState(() {
      _pendingSeekPosition = Duration(milliseconds: value.round());
    });
  }

  Future<void> _finishPlaybackSeek(double value) async {
    final target = Duration(milliseconds: value.round());
    setState(() {
      _pendingSeekPosition = target;
      _isSeekingPlayback = false;
    });
    try {
      await _player.seek(target);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cette source ne permet pas de déplacer la lecture.')),
        );
      }
    }
    _scheduleControlsHide();
  }

  Widget _playbackTimeline() {
    return StreamBuilder<Duration>(
      stream: _player.stream.duration,
      initialData: _player.state.duration,
      builder: (context, durationSnapshot) {
        final duration = durationSnapshot.data ?? Duration.zero;
        if (duration <= Duration.zero) return const SizedBox.shrink();
        return StreamBuilder<Duration>(
          stream: _player.stream.position,
          initialData: _player.state.position,
          builder: (context, positionSnapshot) {
            final livePosition = positionSnapshot.data ?? Duration.zero;
            final position = _isSeekingPlayback ? _pendingSeekPosition : livePosition;
            final maxMs = duration.inMilliseconds.toDouble();
            final value = position.inMilliseconds.toDouble().clamp(0.0, maxMs);
            return Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: _red,
                      inactiveTrackColor: Colors.white30,
                      thumbColor: _red,
                      overlayColor: _red.withValues(alpha: 0.18),
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                    ),
                    child: Slider(
                      min: 0,
                      max: maxMs,
                      value: value,
                      onChangeStart: _beginPlaybackSeek,
                      onChanged: _updatePlaybackSeek,
                      onChangeEnd: _finishPlaybackSeek,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_formatPlaybackTime(position),
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                      Text(_formatPlaybackTime(duration),
                        style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _scheduleControlsHide() {
    _hideControlsTimer?.cancel();
    if (!_controlsVisible || _opening || _error != null) return;
    _hideControlsTimer = Timer(Duration(seconds: _playerControlsHideDelaySeconds.value), () {
      if (mounted && _player.state.playing) setState(() => _controlsVisible = false);
    });
  }

  void _showControls() {
    if (!_controlsVisible) {
      setState(() => _controlsVisible = true);
    }
    _scheduleControlsHide();
  }

  Future<void> _togglePlayback() async {
    if (_player.state.playing) {
      await _player.pause();
      _hideControlsTimer?.cancel();
      if (mounted) setState(() => _controlsVisible = true);
    } else {
      await _player.play();
      _showControls();
    }
  }

  Future<void> _chooseSpeed() async {
    const speeds = <double>[0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0];
    final selected = await showModalBottomSheet<double>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(padding: EdgeInsets.all(18), child: Text('Vitesse de lecture', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          for (final speed in speeds)
            ListTile(
              leading: Icon(speed == _speed ? Icons.check_circle : Icons.speed, color: speed == _speed ? _red : Colors.white70),
              title: Text(speed == 1.0 ? 'Normale' : '$speed×'),
              onTap: () => Navigator.pop(context, speed),
            ),
        ],
      )),
    );
    if (selected == null || !mounted) return;
    await _player.setRate(selected);
    if (mounted) setState(() => _speed = selected);
    _showControls();
  }

  String _trackLabel(dynamic track, String fallback) {
    final title = (track.title ?? '').toString().trim();
    final language = (track.language ?? '').toString().trim();
    if (title.isNotEmpty) return title;
    if (language.isNotEmpty) return language.toUpperCase();
    if (track.id == 'auto') return fallback;
    if (track.id == 'no') return 'Désactivé';
    return 'Piste ${track.id}';
  }

  Future<void> _chooseAudioTrack() async {
    final tracks = _player.state.tracks.audio;
    if (!mounted) return;
    if (tracks.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aucune autre langue audio proposée par cette source.')));
      _showControls();
      return;
    }
    final selected = await showModalBottomSheet<AudioTrack>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(padding: EdgeInsets.all(18), child: Text('Langue audio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          for (final track in tracks)
            ListTile(
              leading: const Icon(Icons.volume_up_rounded),
              title: Text(_trackLabel(track, 'Automatique')),
              onTap: () => Navigator.pop(context, track),
            ),
        ],
      )),
    );
    if (selected != null) await _player.setAudioTrack(selected);
    _showControls();
  }

  Future<void> _chooseSubtitleTrack() async {
    final tracks = _player.state.tracks.subtitle.toList();
    if (!tracks.any((track) => track.id == 'no')) tracks.insert(0, SubtitleTrack.no());
    if (!mounted) return;
    final selected = await showModalBottomSheet<SubtitleTrack>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(padding: EdgeInsets.all(18), child: Text('Sous-titres', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          for (final track in tracks)
            ListTile(
              leading: Icon(track.id == 'no' ? Icons.closed_caption_disabled : Icons.closed_caption, color: track.id == 'no' ? Colors.white70 : _red),
              title: Text(track.id == 'no' ? 'Désactivés' : _trackLabel(track, 'Automatique')),
              trailing: _player.state.track.subtitle.id == track.id ? const Icon(Icons.check_circle, color: _red) : null,
              onTap: () => Navigator.pop(context, track),
            ),
        ],
      )),
    );
    if (selected != null) await _player.setSubtitleTrack(selected);
    _showControls();
  }

  @override
  void dispose() {
    _attempt++;
    _hideControlsTimer?.cancel();
    _player.dispose();
    _restoreSystemUi();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLive = RegExp(r'\\b(live|direct)\\b', caseSensitive: false).hasMatch(widget.title);
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _showControls,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Video(
              controller: _controller,
              controls: (state) => const SizedBox.shrink(),
            ),
            if (_opening)
              const ColoredBox(
                color: Color(0x88000000),
                child: Center(child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(width: 40, height: 40, child: CircularProgressIndicator(color: _red, strokeWidth: 3)),
                    SizedBox(height: 14),
                    Text('Connexion au flux…', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                  ],
                )),
              ),
            if (_error != null)
              ColoredBox(
                color: const Color(0xDD000000),
                child: Center(child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.wifi_off_rounded, color: _red, size: 46),
                    const SizedBox(height: 12),
                    const Text('Lecture indisponible', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 18),
                    FilledButton.icon(onPressed: _openSource, icon: const Icon(Icons.refresh_rounded), label: const Text('Réessayer')),
                  ]),
                )),
              ),
            if (_controlsVisible && _error == null)
              DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xB8000000), Colors.transparent, Colors.transparent, Color(0xD9000000)], stops: [0, 0.28, 0.58, 1]),
                ),
                child: SafeArea(child: Column(children: [
                  Row(children: [
                    IconButton(
                      tooltip: 'Retour',
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800))),
                    if (isLive)
                      Container(margin: const EdgeInsets.only(right: 14), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.circular(5)), child: const Text('● LIVE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900))),
                    if (!isLive)
                      Padding(padding: const EdgeInsets.only(right: 14), child: Text(_streamTypeLabel(), style: const TextStyle(color: Colors.white70, fontSize: 11))),
                  ]),
                  const Spacer(),
                  Center(
                    child: StreamBuilder<bool>(
                      stream: _player.stream.playing,
                      initialData: _player.state.playing,
                      builder: (context, snapshot) => IconButton(
                        iconSize: 68,
                        onPressed: _togglePlayback,
                        icon: Icon(snapshot.data == true ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded, color: Colors.white),
                      ),
                    ),
                  ),
                  const Spacer(),
                  _playbackTimeline(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _fullscreenAction(Icons.audiotrack_rounded, 'Audio', _chooseAudioTrack),
                        _fullscreenAction(Icons.closed_caption_rounded, 'Sous-titres', _chooseSubtitleTrack),
                        _fullscreenAction(Icons.speed_rounded, _speed == 1 ? 'Vitesse' : '$_speed×', _chooseSpeed),
                        _fullscreenAction(Icons.refresh_rounded, 'Recharger', _openSource),
                      ],
                    ),
                  ),
                ])),
              ),
            if (!_opening && _error == null)
              StreamBuilder<bool>(
                stream: _player.stream.buffering,
                initialData: false,
                builder: (context, snapshot) => snapshot.data == true
                    ? const Stack(
                        children: [
                          Align(
                            alignment: Alignment.topCenter,
                            child: LinearProgressIndicator(
                              minHeight: 3,
                              color: _red,
                              backgroundColor: Colors.white12,
                            ),
                          ),
                          Center(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Color(0xB8000000),
                                borderRadius: BorderRadius.all(Radius.circular(12)),
                              ),
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 19,
                                      height: 19,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: _red,
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'Reconnexion au flux…',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _fullscreenAction(IconData icon, String label, VoidCallback onPressed) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 19, color: Colors.white),
      label: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
      style: TextButton.styleFrom(backgroundColor: Colors.black45, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
    );
  }
}

class _WelcomeHero extends StatelessWidget {
  const _WelcomeHero();
  @override Widget build(BuildContext context) => Container(width: double.infinity, height: 340, margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF64151C), Color(0xFF211012), Color(0xFF090909)])),
    child: const Padding(padding: EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('ULTIMATE STREAM', style: TextStyle(color: _red, fontWeight: FontWeight.w900, letterSpacing: 2)), SizedBox(height: 12),
      Text('Tout votre divertissement.\nAu même endroit.', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, height: 1.05)),
      SizedBox(height: 12), Text('Films et séries de votre bibliothèque personnelle.', style: TextStyle(color: Colors.white70)),
    ])));
}

class _StreamingHero extends StatelessWidget {
  const _StreamingHero({
    required this.item,
    required this.imageUrl,
    required this.onDetails,
    required this.onExplore,
  });

  final Map<String, dynamic> item;
  final String? imageUrl;
  final VoidCallback onDetails;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 850;
    final heroHeight = wide ? 560.0 : 470.0;
    final posterUrl = (item['posterUrl'] ?? '').toString();
    final imageHeaders = posterUrl.isNotEmpty && imageUrl == posterUrl
        ? null
        : {'Authorization': 'Bearer $_apiKey'};
    final title = (item['title'] ?? 'À découvrir').toString();
    final summary = (item['summary'] ?? '').toString();
    final year = (item['year'] ?? '').toString();
    final type = (item['type'] ?? item['mediaType'] ?? '').toString();
    final metadata = [
      if (year.isNotEmpty) year,
      if (type == 'movie' || type == 'film') 'Film',
      if (type == 'show' || type == 'tv') 'Série',
    ];

    return SizedBox(
      height: heroHeight,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl != null)
            CachedNetworkImage(
              imageUrl: imageUrl!,
              httpHeaders: imageHeaders,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorWidget: (_, __, ___) =>
                  const ColoredBox(color: _surface),
            )
          else
            const ColoredBox(color: _surface),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x99000000),
                  Color(0x16000000),
                  Color(0xF5080808),
                ],
                stops: [0, 0.42, 1],
              ),
            ),
          ),
          Positioned(
            left: wide ? 56 : 22,
            right: wide ? 56 : 22,
            bottom: wide ? 54 : 30,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 4,
                        height: 16,
                        decoration: BoxDecoration(
                          color: _red,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 9),
                      const Text(
                        'ULTIMATE STREAM  •  À LA UNE',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: wide ? 46 : 32,
                      height: 1.02,
                      fontWeight: FontWeight.w900,
                      shadows: const [
                        Shadow(color: Colors.black, blurRadius: 16),
                      ],
                    ),
                  ),
                  if (metadata.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      metadata.join('  •  '),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  if (summary.isNotEmpty) ...[
                    const SizedBox(height: 9),
                    Text(
                      summary,
                      maxLines: wide ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        height: 1.4,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: onDetails,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Voir le titre'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 13,
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: onExplore,
                        icon: const Icon(Icons.grid_view_rounded),
                        label: const Text('Explorer'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white54),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 13,
                          ),
                        ),
                      ),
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

class _PosterRail extends StatelessWidget {
  const _PosterRail({
    required this.title,
    required this.items,
    required this.imageFor,
    required this.onTap,
  });

  final String title;
  final List<Map<String, dynamic>> items;
  final String? Function(Map<String, dynamic>) imageFor;
  final ValueChanged<Map<String, dynamic>> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text(
              title,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 205,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 11),
              itemBuilder: (context, index) {
                final item = items[index];
                final image = imageFor(item);
                final posterUrl = (item['posterUrl'] ?? '').toString();
                return SizedBox(
                  width: 128,
                  child: InkWell(
                    onTap: () => onTap(item),
                    borderRadius: BorderRadius.circular(7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(7),
                            child: SizedBox(
                              width: double.infinity,
                              child: image == null
                                  ? Container(
                                      color: _surface,
                                      child: const Icon(
                                        Icons.movie_outlined,
                                        color: _muted,
                                      ),
                                    )
                                  : CachedNetworkImage(
                                      imageUrl: image,
                                      httpHeaders: posterUrl.isNotEmpty
                                          ? null
                                          : {'Authorization': 'Bearer $_apiKey'},
                                      fit: BoxFit.cover,
                                      placeholder: (_, __) =>
                                          Container(color: _surface),
                                      errorWidget: (_, __, ___) =>
                                          Container(color: _surface),
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          (item['title'] ?? '').toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ExploreCard extends StatelessWidget {
  const _ExploreCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 292,
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Ink(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colors,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, size: 30, color: Colors.white),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key, required this.title, required this.subtitle, required this.icon, required this.message});
  final String title;
  final String subtitle;
  final IconData icon;
  final String message;
  @override State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  late Future<List<Map<String, dynamic>>> _favorites;
  @override void initState() { super.initState(); _favorites = _loadFavorites(); }
  Future<void> _refresh() async { final next = _loadFavorites(); setState(() => _favorites = next); await next; }
  @override Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _favorites, builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator(color: _red));
      }
      if (snapshot.hasError) {
        return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.cloud_off_outlined, size: 48, color: _red),
        const SizedBox(height: 12),
        Text(snapshot.error.toString().replaceFirst('Exception: ', ''), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Réessayer')),
        ]));
      }
      final items = snapshot.data ?? [];
      if (items.isEmpty) {
        return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(widget.icon, size: 58, color: _red),
        const SizedBox(height: 16),
        Text(widget.title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text('Votre liste est vide. Ajoutez un film ou une série depuis sa fiche.', style: TextStyle(color: _muted), textAlign: TextAlign.center),
        ]));
      }
      return RefreshIndicator(color: _red, onRefresh: _refresh, child: ListView.separated(
        padding: const EdgeInsets.all(16), itemCount: items.length,
        separatorBuilder: (_, __) => const Divider(color: Color(0xFF303030)),
        itemBuilder: (context, index) {
          final item = items[index];
          return ListTile(
            leading: SizedBox(width: 54, height: 76, child: (item['poster_url'] ?? '').toString().isEmpty
              ? const Icon(Icons.bookmark, color: _red)
              : CachedNetworkImage(
                  imageUrl: (item['poster_url'] ?? '').toString(), fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => const Icon(Icons.bookmark, color: _red),
                )),
            title: Text((item['title'] ?? 'Sans titre').toString()),
            subtitle: Text((item['year'] ?? '').toString()),
            trailing: IconButton(
              tooltip: 'Retirer de Ma liste',
              icon: const Icon(Icons.bookmark_remove_outlined),
              onPressed: () async {
                try {
                  await _favoriteRequest('DELETE', itemId: (item['item_id'] ?? '').toString(), type: (item['item_type'] ?? '').toString());
                  await _refresh();
                } catch (error) {
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
                }
              },
            ),
            onTap: () => _openDetailsPage(context, {
              'id': item['item_id'],
              'tmdbId': int.tryParse((item['item_id'] ?? '').toString()),
              'mediaType': item['item_type'] == 'movie' ? 'movie' : 'tv',
              'type': item['item_type'],
              'title': item['title'],
              'year': item['year'],
              'summary': item['summary'],
              'posterUrl': item['poster_url'],
            }),
          );
        },
      ));
    });
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'U',
          style: TextStyle(
            color: _red,
            fontSize: 32,
            fontWeight: FontWeight.w900,
            height: 1,
          ),
        ),
        if (!compact) ...[
          const SizedBox(width: 7),
          const Text(
            'ULTIMATE STREAM',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.7,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }
}


class SportsPage extends StatefulWidget {
  const SportsPage({super.key});
  @override
  State<SportsPage> createState() => _SportsPageState();
}

class _SportsPageState extends State<SportsPage> {
  int _section = 0;
  String _genre = '';
  late Future<Map<String, dynamic>> _catalog;

  static const _sections = ['En direct', 'Résumés', 'Découvrir'];
  static const _sports = [
    'Football', 'Cricket', 'Basketball', 'Motorsport', 'Moto', 'Esports', 'Tennis', 'Baseball',
    'Hockey', 'Rugby', 'American Football', 'MMA', 'Golf', 'Darts',
    'Premier League', 'Championship', 'Serie A', 'LaLiga', 'Bundesliga',
    'Ligue 1', 'FA Cup', 'Champions League', 'Europa League',
    'UEFA Nations League', 'DFB Cup',
  ];

  @override
  void initState() {
    super.initState();
    _catalog = _loadCatalog();
  }

  Future<Map<String, dynamic>> _loadCatalog() {
    final query = <String, String>{'section': ['live', 'highlights', 'discover'][_section]};
    if (_genre.isNotEmpty) query['genre'] = _genre;
    final path = Uri(path: '/api/app/sports/catalog', queryParameters: query).toString();
    return _fetchAppJson(path);
  }

  void _selectSection(int index) {
    setState(() {
      _section = index;
      _genre = '';
      _catalog = _loadCatalog();
    });
  }

  Future<void> _filterGenre(String genre) async {
    setState(() {
      _genre = _genre == genre ? '' : genre;
      _catalog = _loadCatalog();
    });
  }

  Future<void> _openSportsItem(Map<String, dynamic> item) async {
    try {
      final sourceId = (item['sourceId'] ?? '').toString();
      final itemId = (item['sourceItemId'] ?? '').toString();
      final mediaType = (item['mediaType'] ?? '').toString();
      final query = Uri(queryParameters: {'sourceId': sourceId, 'itemId': itemId, 'type': mediaType}).query;
      final result = await _fetchAppJson('/api/app/sports/streams?$query');
      final raw = result['streams'];
      final streams = raw is List ? raw.whereType<Map>().map((entry) => Map<String, dynamic>.from(entry)).toList() : <Map<String, dynamic>>[];
      if (!mounted) return;
      if (streams.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aucun flux HTTPS direct disponible pour cet événement.')));
        return;
      }
      Map<String, dynamic>? selected = streams.first;
      if (streams.length > 1) {
        selected = await showModalBottomSheet<Map<String, dynamic>>(
          context: context,
          backgroundColor: _surface,
          builder: (context) => SafeArea(child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(padding: EdgeInsets.all(18), child: Text('Choisir une source', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
              for (final stream in streams)
                ListTile(
                  leading: const Icon(Icons.play_circle_outline, color: _red),
                  title: Text((stream['title'] ?? 'Flux vidéo').toString()),
                  subtitle: Text([stream['quality'], stream['language']].where((value) => value != null && value.toString().isNotEmpty).join(' · ')),
                  onTap: () => Navigator.pop(context, stream),
                ),
            ],
          )),
        );
      }
      if (selected == null || !mounted) return;
      final mediaUrl = (selected['url'] ?? '').toString();
      if (!mediaUrl.startsWith('https://')) throw Exception('URL vidéo HTTPS invalide.');
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _DirectSourcePlayerPage(
        url: mediaUrl,
        title: (item['title'] ?? 'Ultimate Sports').toString(),
      )));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lecture indisponible : $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return RefreshIndicator(
      color: _red,
      onRefresh: () async => setState(() => _catalog = _loadCatalog()),
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('sports-page'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(compact ? 16 : 34, 24, compact ? 16 : 34, 36),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(compact ? 20 : 30),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(colors: [Color(0xFF351014), Color(0xFF171717), Color(0xFF101820)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(children: [Icon(Icons.sports_soccer_rounded, color: _red, size: 25), SizedBox(width: 9), Text('ULTIMATE SPORTS', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w800, letterSpacing: 1.5))]),
              const SizedBox(height: 14),
              Text('Le sport, en direct et en vidéo', style: TextStyle(fontSize: compact ? 25 : 34, fontWeight: FontWeight.w900, color: Colors.white)),
              const SizedBox(height: 8),
              const Text('Matchs, chaînes sportives, résumés et temps forts réunis dans un seul espace.', style: TextStyle(color: Colors.white70, height: 1.5)),
            ]),
          ),
          const SizedBox(height: 22),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < _sections.length; i++)
              ChoiceChip(
                label: Text(_sections[i]), selected: _section == i,
                onSelected: (_) => _selectSection(i),
                selectedColor: _red.withValues(alpha: .24),
                side: BorderSide(color: _section == i ? _red : Colors.white12),
                labelStyle: TextStyle(color: Colors.white, fontWeight: _section == i ? FontWeight.w800 : FontWeight.w500),
              ),
          ]),
          if (_section != 0) ...[
            const SizedBox(height: 18),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final sport in _sports)
                FilterChip(
                  label: Text(sport), selected: _genre == sport,
                  onSelected: (_) => _filterGenre(sport),
                  selectedColor: _red.withValues(alpha: .24),
                  checkmarkColor: Colors.white,
                ),
            ]),
          ],
          const SizedBox(height: 24),
          Row(children: [
            Icon(_section == 0 ? Icons.sensors_rounded : _section == 1 ? Icons.video_library_outlined : Icons.explore_outlined, color: _red),
            const SizedBox(width: 10),
            Expanded(child: Text(_genre.isNotEmpty ? _genre : _sections[_section], style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800))),
            IconButton(tooltip: 'Actualiser', onPressed: () => setState(() => _catalog = _loadCatalog()), icon: const Icon(Icons.refresh)),
          ]),
          const SizedBox(height: 12),
          FutureBuilder<Map<String, dynamic>>(
            future: _catalog,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(42), child: Center(child: CircularProgressIndicator(color: _red)));
              if (snapshot.hasError) return _sportsMessage(Icons.cloud_off_outlined, 'Impossible de charger les événements sportifs.', snapshot.error.toString());
              final raw = snapshot.data?['items'];
              final items = raw is List ? raw.whereType<Map>().map((entry) => Map<String, dynamic>.from(entry)).toList() : <Map<String, dynamic>>[];
              if (items.isEmpty) return _sportsMessage(Icons.sports_outlined, 'Aucun contenu dans cette section.', 'Vérifie que les add-ons sportifs sont installés et activés dans le panneau d’administration puis dans Paramètres → Add-ons.');
              final width = MediaQuery.sizeOf(context).width;
              final columns = width >= 1200 ? 5 : width >= 850 ? 4 : width >= 560 ? 3 : 2;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: columns, crossAxisSpacing: 12, mainAxisSpacing: 16, childAspectRatio: _section == 1 ? 1.18 : .82),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final poster = (item['backdropUrl'] ?? item['posterUrl'] ?? '').toString();
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _openSportsItem(item),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: Stack(fit: StackFit.expand, children: [
                          if (poster.isNotEmpty) CachedNetworkImage(imageUrl: poster, fit: BoxFit.cover, errorWidget: (_, __, ___) => const ColoredBox(color: _surface, child: Icon(Icons.sports, color: _muted)))
                          else const ColoredBox(color: _surface, child: Icon(Icons.sports, color: _muted, size: 34)),
                          if (_section == 0) const Positioned(left: 8, top: 8, child: DecoratedBox(decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.all(Radius.circular(4))), child: Padding(padding: EdgeInsets.symmetric(horizontal: 7, vertical: 4), child: Text('SPORT', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900))))),
                          const Positioned(right: 7, bottom: 7, child: CircleAvatar(radius: 16, backgroundColor: Color(0xCC000000), child: Icon(Icons.play_arrow_rounded, color: Colors.white))),
                        ]),
                      )),
                      const SizedBox(height: 8),
                      Text((item['title'] ?? 'Événement sportif').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                      const SizedBox(height: 3),
                      Text((item['sourceName'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted, fontSize: 11)),
                    ]),
                  );
                },
              );
            },
          ),
        ]),
      ),
    );
  }

  Widget _sportsMessage(IconData icon, String title, String message) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white10)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 30, color: Colors.white70),
      const SizedBox(height: 12),
      Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 7),
      Text(message, style: const TextStyle(color: _muted, height: 1.5)),
    ]),
  );
}

class SourceCatalogPage extends StatefulWidget {
  const SourceCatalogPage({super.key, required this.title, required this.type, required this.emptyMessage});
  final String title;
  final String type;
  final String emptyMessage;
  @override
  State<SourceCatalogPage> createState() => _SourceCatalogPageState();
}

class _SourceCatalogPageState extends State<SourceCatalogPage> {
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _items = [];
  int _page = 0;
  int _totalPages = 1;
  bool _loading = true;
  bool _loadingMore = false;
  Object? _error;
  bool _hasLoaded = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadFirstPage();
  }

  @override
  void didUpdateWidget(covariant SourceCatalogPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.type != widget.type) _loadFirstPage();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _loadingMore || _loading) return;
    if (_scrollController.position.extentAfter < 700) _loadNextPage();
  }

  Future<Map<String, dynamic>> _requestPage(int page) async {
    if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) throw const _CatalogConfigurationException();
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.parse('$base/api/app/unified-catalog').replace(queryParameters: {'type': widget.type, 'page': '$page'});
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
    try {
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
      final response = await request.close().timeout(const Duration(seconds: 35));
      final body = await response.transform(utf8.decoder).join();
      dynamic decoded;
      try { decoded = jsonDecode(body); } catch (_) {
        throw Exception('Réponse invalide du catalogue TMDB (HTTP ${response.statusCode}).');
      }
      if (response.statusCode != 200) {
        final message = decoded is Map ? (decoded['error'] ?? decoded['message']) : null;
        throw Exception(message?.toString() ?? 'Catalogue TMDB indisponible (HTTP ${response.statusCode}).');
      }
      if (decoded is! Map || decoded['items'] is! List) throw Exception('Réponse du catalogue TMDB sans liste de titres.');
      return Map<String, dynamic>.from(decoded);
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _loadFirstPage() async {
    setState(() { _loading = true; _loadingMore = false; _error = null; _items.clear(); _page = 0; _totalPages = 1; _hasLoaded = false; });
    try {
      final result = await _requestPage(1);
      if (!mounted) return;
      final raw = result['items'] as List;
      setState(() {
        _items.addAll(raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)));
        _page = (result['page'] as num?)?.toInt() ?? 1;
        _totalPages = (result['totalPages'] as num?)?.toInt() ?? 1;
        _loading = false;
        _hasLoaded = true;
      });
    } catch (error) {
      if (mounted) setState(() { _error = error; _loading = false; _hasLoaded = true; });
    }
  }

  Future<void> _loadNextPage() async {
    if (_loadingMore || _loading || _page >= _totalPages) return;
    setState(() => _loadingMore = true);
    try {
      final result = await _requestPage(_page + 1);
      if (!mounted) return;
      final existing = _items.map((item) => item['metadataId']?.toString()).whereType<String>().toSet();
      final raw = result['items'] as List;
      final incoming = raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item))
          .where((item) => !existing.contains(item['metadataId']?.toString())).toList();
      setState(() {
        _items.addAll(incoming);
        _page = (result['page'] as num?)?.toInt() ?? _page + 1;
        _totalPages = (result['totalPages'] as num?)?.toInt() ?? _totalPages;
        _loadingMore = false;
      });
    } catch (error) {
      if (mounted) setState(() { _loadingMore = false; _error = error; });
    }
  }

  void _refresh() => _loadFirstPage();

  @override
  Widget build(BuildContext context) {
    if (_loading && _items.isEmpty) return const Center(child: CircularProgressIndicator(color: _red));
    if (_error != null && _items.isEmpty) {
      final missingConfig = _error is _CatalogConfigurationException;
      return Center(child: Padding(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(missingConfig ? Icons.settings_outlined : Icons.cloud_off_outlined, size: 54, color: _red),
            const SizedBox(height: 18),
            Text(widget.title, style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(missingConfig ? widget.emptyMessage : _error.toString().replaceFirst('Exception: ', ''),
              textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, height: 1.5)),
            if (!missingConfig) ...[const SizedBox(height: 18), FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Réessayer'))],
          ],
        )),
      ));
    }
    if (_hasLoaded && _items.isEmpty) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.movie_filter_outlined, size: 52, color: _muted),
        const SizedBox(height: 14),
        Text('Aucun contenu trouvé', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 28), child: Text(
          'Le catalogue TMDB n’a renvoyé aucun titre. Les add-ons servent à trouver les flux vidéo après avoir choisi un film ou une série.',
          textAlign: TextAlign.center, style: TextStyle(color: _muted))),
        const SizedBox(height: 16),
        FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Actualiser')),
      ]));
    }
    return RefreshIndicator(
      onRefresh: _loadFirstPage,
      color: _red,
      child: GridView.builder(
        key: PageStorageKey<String>('catalog-${widget.type}'),
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 190, mainAxisExtent: 285, crossAxisSpacing: 14, mainAxisSpacing: 18),
        itemCount: _items.length + (_loadingMore || _page < _totalPages ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= _items.length) {
            if (_error != null) return Center(child: TextButton.icon(onPressed: _loadNextPage, icon: const Icon(Icons.refresh), label: const Text('Réessayer')));
            return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(color: _red)));
          }
          final item = _items[index];
          final title = (item['title'] ?? 'Sans titre').toString();
          final year = item['year']?.toString() ?? '';
          final poster = (item['posterUrl'] ?? '').toString();
          return InkWell(
            onTap: () => _openDetailsPage(context, item),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: SizedBox(width: double.infinity, child: poster.isEmpty
                  ? Container(color: _surface, child: const Icon(Icons.movie_outlined, size: 42, color: _muted))
                  : CachedNetworkImage(imageUrl: poster, fit: BoxFit.cover, fadeInDuration: Duration.zero,
                      placeholder: (_, __) => Container(color: _surface),
                      errorWidget: (_, __, ___) => Container(color: _surface, child: const Icon(Icons.broken_image_outlined, color: _muted, size: 38))),
              ))),
              const SizedBox(height: 8),
              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
              if (year.isNotEmpty) Text(year, style: const TextStyle(color: _muted, fontSize: 12)),
            ]),
          );
        },
      ),
    );
  }
}

class _CatalogConfigurationException implements Exception {
  const _CatalogConfigurationException();
}

class _SearchDialog extends StatefulWidget {
  const _SearchDialog({required this.onOpenDetails});
  final ValueChanged<Map<String, dynamic>> onOpenDetails;
  @override
  State<_SearchDialog> createState() => _SearchDialogState();
}

class _SearchDialogState extends State<_SearchDialog> {
  final TextEditingController _controller = TextEditingController();
  late final Future<List<Map<String, dynamic>>> _catalogue = _loadCatalogue();

  Future<List<Map<String, dynamic>>> _loadType(String type) async {
    if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) return [];
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.getUrl(Uri.parse('$base/api/app/unified-catalog?type=$type'));
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
      final response = await request.close().timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return [];
      final decoded = jsonDecode(await response.transform(utf8.decoder).join());
      final raw = decoded is Map ? decoded['items'] : null;
      if (raw is! List) return [];
      return raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
    } catch (_) {
      return [];
    } finally {
      client.close(force: true);
    }
  }

  Future<List<Map<String, dynamic>>> _loadCatalogue() async {
    final results = await Future.wait([_loadType('movie'), _loadType('show')]);
    return [...results[0], ...results[1]];
  }

  String? _image(Map<String, dynamic> item) {
    final poster = (item['posterUrl'] ?? '').toString();
    return poster.isEmpty ? null : poster;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 700;
    return Dialog(
      backgroundColor: const Color(0xFF151515),
      insetPadding: EdgeInsets.symmetric(horizontal: wide ? 48 : 12, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 760, maxHeight: MediaQuery.sizeOf(context).height * 0.82),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(child: Text('Rechercher', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900))),
                  IconButton(tooltip: 'Fermer', onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Films, séries, titres…',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _controller.text.isEmpty
                      ? null
                      : IconButton(tooltip: 'Effacer', onPressed: () { _controller.clear(); setState(() {}); }, icon: const Icon(Icons.close)),
                  filled: true,
                  fillColor: const Color(0xFF252525),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: _catalogue,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: _red));
                    }
                    if (snapshot.hasError || snapshot.data == null || snapshot.data!.isEmpty) {
                      return const Center(
                        child: Text('Aucun catalogue disponible. Activez un add-on compatible.', textAlign: TextAlign.center, style: TextStyle(color: _muted)),
                      );
                    }
                    final query = _controller.text.trim().toLowerCase();
                    if (query.isEmpty) {
                      return const Center(child: Text('Saisissez un titre pour rechercher dans les add-ons.', style: TextStyle(color: _muted)));
                    }
                    final results = snapshot.data!.where((item) {
                      final title = (item['title'] ?? '').toString().toLowerCase();
                      final summary = (item['summary'] ?? '').toString().toLowerCase();
                      return title.contains(query) || summary.contains(query);
                    }).take(60).toList();
                    if (results.isEmpty) {
                      return const Center(child: Text('Aucun résultat trouvé.', style: TextStyle(color: _muted)));
                    }
                    return ListView.separated(
                      itemCount: results.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFF303030)),
                      itemBuilder: (context, index) {
                        final item = results[index];
                        final image = _image(item);
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(vertical: 5),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: SizedBox(
                              width: 48,
                              height: 68,
                              child: image == null
                                  ? const ColoredBox(color: _surface, child: Icon(Icons.movie_outlined, color: _muted))
                                  : CachedNetworkImage(imageUrl: image, fit: BoxFit.cover, errorWidget: (_, __, ___) => const ColoredBox(color: _surface)),
                            ),
                          ),
                          title: Text((item['title'] ?? 'Sans titre').toString(), maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text([
                            if ((item['year'] ?? '').toString().isNotEmpty) item['year'].toString(),
                            (item['type'] ?? '').toString() == 'show' ? 'Série' : 'Film',
                          ].join(' • '), style: const TextStyle(color: _muted)),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => widget.onOpenDetails(item),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _AppSettingsDialog extends StatefulWidget {
  const _AppSettingsDialog();
  @override
  State<_AppSettingsDialog> createState() => _AppSettingsDialogState();
}

class _AppSettingsDialogState extends State<_AppSettingsDialog> {
  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      final saved = prefs.getInt('player_controls_hide_delay') ?? 4;
      if (mounted && {3, 4, 6, 8}.contains(saved)) _playerControlsHideDelaySeconds.value = saved;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _surface,
      title: const Text('Paramètres de l’application'),
      content: ValueListenableBuilder<int>(
        valueListenable: _playerControlsHideDelaySeconds,
        builder: (context, seconds, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Lecteur vidéo', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text('Délai avant le masquage automatique des commandes pendant la lecture.', style: TextStyle(color: _muted)),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: seconds,
              decoration: const InputDecoration(labelText: 'Masquer les commandes après'),
              items: const [
                DropdownMenuItem(value: 3, child: Text('3 secondes')),
                DropdownMenuItem(value: 4, child: Text('4 secondes')),
                DropdownMenuItem(value: 6, child: Text('6 secondes')),
                DropdownMenuItem(value: 8, child: Text('8 secondes')),
              ],
              onChanged: (value) async {
                if (value == null) return;
                _playerControlsHideDelaySeconds.value = value;
                final prefs = await SharedPreferences.getInstance();
                await prefs.setInt('player_controls_hide_delay', value);
              },
            ),
            const SizedBox(height: 14),
            const Text('La qualité vidéo, les pistes audio et les sous-titres dépendent des options réellement proposées par le flux.', style: TextStyle(color: _muted, fontSize: 12)),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer'))],
    );
  }
}

class IptvPlaylistPage extends StatefulWidget {
  const IptvPlaylistPage({super.key});
  @override
  State<IptvPlaylistPage> createState() => _IptvPlaylistPageState();
}

class _IptvPlaylistPageState extends State<IptvPlaylistPage> {
  static const _storageKey = 'ultimate_stream_iptv_channels_v1';
  final TextEditingController _search = TextEditingController();
  List<Map<String, String>> _channels = [];
  String _group = 'Tous';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _channels = decoded.whereType<Map>().map((item) =>
            item.map((key, value) => MapEntry(key.toString(), value.toString()))).toList();
        }
      }
    } catch (_) {
      _error = 'La playlist enregistrée est illisible. Vous pouvez en importer une nouvelle.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _importPlaylist() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['m3u', 'm3u8'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.single;
      final bytes = file.bytes ?? (file.path != null ? await File(file.path!).readAsBytes() : null);
      if (bytes == null || bytes.isEmpty) throw Exception('Le fichier est vide ou inaccessible.');
      if (bytes.length > 5 * 1024 * 1024) throw Exception('La playlist dépasse la limite de 5 Mo.');
      final text = utf8.decode(bytes, allowMalformed: true);
      final parsed = parseM3uPlaylist(text);
      if (parsed.isEmpty) throw Exception('Aucune chaîne valide trouvée dans ce fichier M3U.');
      final named = parsed.map((channel) => {
        ...channel,
        'playlist': file.name,
      }).toList();
      final prefs = await SharedPreferences.getInstance();
      final combined = [..._channels, ...named];
      final unique = <String, Map<String, String>>{};
      for (final channel in combined) {
        unique['${channel['url']}'] = channel;
      }
      final next = unique.values.take(10000).toList();
      await prefs.setString(_storageKey, jsonEncode(next));
      if (!mounted) return;
      setState(() {
        _channels = next;
        _group = 'Tous';
        _error = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${parsed.length} chaînes importées depuis ${file.name}.')));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))));
    }
  }

  Future<void> _clearPlaylist() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Effacer les chaînes ?'),
        content: const Text('Toutes les chaînes importées sur cet appareil seront supprimées.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Effacer')),
        ],
      ),
    );
    if (confirmed != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    if (mounted) setState(() { _channels = []; _group = 'Tous'; });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groups = <String>{'Tous', ..._channels.map((item) => item['group'] ?? '').where((value) => value.isNotEmpty)}.toList()
      ..sort((a, b) => a == 'Tous' ? -1 : b == 'Tous' ? 1 : a.compareTo(b));
    final query = _search.text.trim().toLowerCase();
    final filtered = _channels.where((channel) {
      final matchesGroup = _group == 'Tous' || channel['group'] == _group;
      final matchesQuery = query.isEmpty ||
        (channel['title'] ?? '').toLowerCase().contains(query) ||
        (channel['group'] ?? '').toLowerCase().contains(query);
      return matchesGroup && matchesQuery;
    }).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Playlists IPTV'),
        actions: [
          IconButton(tooltip: 'Importer une playlist M3U', onPressed: _importPlaylist, icon: const Icon(Icons.playlist_add_rounded)),
          if (_channels.isNotEmpty) IconButton(tooltip: 'Effacer les chaînes', onPressed: _clearPlaylist, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: _loading
        ? const Center(child: CircularProgressIndicator(color: _red))
        : Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(children: [
                Expanded(child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Rechercher une chaîne…',
                    filled: true,
                    fillColor: _surface,
                    border: OutlineInputBorder(borderSide: BorderSide.none),
                  ),
                )),
                const SizedBox(width: 10),
                IconButton.filled(onPressed: _importPlaylist, tooltip: 'Importer M3U', icon: const Icon(Icons.add)),
              ]),
            ),
            if (_channels.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(children: [
                  Expanded(child: Text('${_channels.length} chaînes enregistrées sur cet appareil', style: const TextStyle(color: _muted, fontSize: 12))),
                  DropdownButton<String>(
                    value: groups.contains(_group) ? _group : 'Tous',
                    items: groups.map((group) => DropdownMenuItem(value: group, child: Text(group, overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (value) => setState(() => _group = value ?? 'Tous'),
                  ),
                ]),
              ),
            Expanded(
              child: _channels.isEmpty
                ? Center(child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.live_tv_outlined, size: 56, color: _red),
                      const SizedBox(height: 14),
                      const Text('Aucune playlist importée', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      const Text('Importez un fichier .m3u ou .m3u8 depuis votre appareil. Les chaînes seront conservées localement.', textAlign: TextAlign.center, style: TextStyle(color: _muted, height: 1.5)),
                      const SizedBox(height: 16),
                      FilledButton.icon(onPressed: _importPlaylist, icon: const Icon(Icons.upload_file), label: const Text('Importer une playlist')),
                    ]),
                  ))
                : filtered.isEmpty
                  ? const Center(child: Text('Aucune chaîne ne correspond à votre recherche.', style: TextStyle(color: _muted)))
                  : FocusTraversalGroup(
                      policy: OrderedTraversalPolicy(),
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.white12),
                        itemBuilder: (context, index) {
                          final channel = filtered[index];
                          final logo = channel['logo'] ?? '';
                          return ListTile(
                            autofocus: index == 0,
                            leading: SizedBox(
                              width: 52, height: 42,
                              child: logo.startsWith('https://')
                                ? CachedNetworkImage(imageUrl: logo, fit: BoxFit.contain, errorWidget: (_, __, ___) => const Icon(Icons.live_tv))
                                : const Icon(Icons.live_tv, color: _red, size: 30),
                            ),
                            title: Text(channel['title'] ?? 'Chaîne', maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text([
                              if ((channel['group'] ?? '').isNotEmpty) channel['group']!,
                              if ((channel['playlist'] ?? '').isNotEmpty) channel['playlist']!,
                            ].join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis),
                            trailing: const Icon(Icons.play_circle_outline_rounded, color: _red),
                            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                              builder: (_) => _DirectSourcePlayerPage(url: channel['url']!, title: channel['title'] ?? 'Chaîne IPTV'),
                            )),
                          );
                        },
                      ),
                    ),
            ),
          ]),
    );
  }
}

), '');
  final query = method == 'DELETE' ? {'itemId': itemId ?? '', 'type': type ?? ''} : null;
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.openUrl(method, Uri.parse('$base/api/app/watch-state').replace(queryParameters: query));
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set('X-Installation-Id', await _getInstallationId());
    request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    if (data != null) { request.headers.contentType = ContentType.json; request.write(jsonEncode(data)); }
    final response = await request.close().timeout(const Duration(seconds: 20));
    final decoded = jsonDecode(await response.transform(utf8.decoder).join());
    if (response.statusCode < 200 || response.statusCode >= 300) throw Exception(decoded is Map ? decoded['error'] ?? 'Historique indisponible.' : 'Historique indisponible.');
    return decoded is Map ? Map<String, dynamic>.from(decoded) : <String, dynamic>{};
  } finally { client.close(force: true); }
}
Future<List<Map<String, dynamic>>> _loadFavorites() async {
  final response = await _favoriteRequest('GET');
  final raw = response['items'];
  return raw is List ? raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList() : <Map<String, dynamic>>[];
}

Future<Map<String, dynamic>> _fetchAppJson(String path) async {
  if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) {
    throw Exception("L’API Ultimate Stream n’est pas configurée.");
  }
  final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.getUrl(Uri.parse('$base$path'));
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    final response = await request.close().timeout(const Duration(seconds: 20));
    final body = await response.transform(utf8.decoder).join();
    final decoded = jsonDecode(body);
    if (response.statusCode != 200) {
      throw Exception(decoded is Map ? decoded['error'] ?? 'Erreur de service.' : 'Erreur de service.');
    }
    if (decoded is! Map) throw Exception('Réponse du service invalide.');
    return Map<String, dynamic>.from(decoded);
  } finally {
    client.close(force: true);
  }
}


class _AddonsSettingsDialog extends StatefulWidget {
  const _AddonsSettingsDialog();
  @override
  State<_AddonsSettingsDialog> createState() => _AddonsSettingsDialogState();
}

class _AddonsSettingsDialogState extends State<_AddonsSettingsDialog> {
  late Future<Map<String, dynamic>> _future = _fetchAppJson('/api/app/sources');
  final Set<String> _busy = {};

  Future<void> _toggle(String sourceId, bool enabled) async {
    setState(() => _busy.add(sourceId));
    try {
      final result = await _postAppJson('/api/app/sources/preferences', {
        'sourceId': sourceId, 'enabled': enabled,
      });
      if (result['enabled'] == enabled) {
        setState(() => _future = _fetchAppJson('/api/app/sources'));
      }
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _busy.remove(sourceId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _surface,
      title: const Text('Paramètres · Add-ons'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 460,
            child: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator(color: _red)));
            }
            if (snapshot.hasError) return Text('Impossible de charger les add-ons : ${snapshot.error}');
            final raw = snapshot.data?['sources'];
            final sources = raw is List ? raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : <Map<String, dynamic>>[];
            if (sources.isEmpty) {
              return const Text('Aucun add-on installé pour le moment. Les extensions autorisées seront ajoutées depuis le panneau d’administration, puis apparaîtront ici.');
            }
            return SizedBox(
              height: 360,
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: sources.length,
                separatorBuilder: (_, __) => const Divider(color: Colors.white12),
                itemBuilder: (context, index) {
                  final source = sources[index];
                  final id = (source['sourceId'] ?? '').toString();
                  final enabled = source['enabled'] == true;
                  return SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text((source['name'] ?? id).toString()),
                    subtitle: Text('Version ${source['version'] ?? '—'} · ${source['status'] ?? 'installé'}'),
                    value: enabled,
                    activeThumbColor: _red,
                    onChanged: _busy.contains(id) ? null : (value) => _toggle(id, value),
                  );
                },
              ),
            );
            },
          ),
          ),
          const SizedBox(height: 12),
          const Text('This product uses the TMDB API but is not endorsed or certified by TMDB.', style: TextStyle(color: _muted, fontSize: 11)),
        ],
      ),
      actions: [
        TextButton(onPressed: () => setState(() => _future = _fetchAppJson('/api/app/sources')), child: const Text('Actualiser')),
        FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer')),
      ],
    );
  }
}

Future<Map<String, dynamic>> _postAppJson(String path, Map<String, dynamic> data) async {
  if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) throw Exception('Configuration de l’API absente.');
  final base = _apiBaseUrl.endsWith('/') ? _apiBaseUrl.substring(0, _apiBaseUrl.length - 1) : _apiBaseUrl;
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.postUrl(Uri.parse('$base$path'));
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.contentType = ContentType.json;
    request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    request.write(jsonEncode(data));
    final response = await request.close().timeout(const Duration(seconds: 20));
    final decoded = jsonDecode(await response.transform(utf8.decoder).join());
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(decoded is Map ? decoded['error'] ?? 'Enregistrement impossible.' : 'Enregistrement impossible.');
    }
    return decoded is Map ? Map<String, dynamic>.from(decoded) : <String, dynamic>{};
  } finally { client.close(force: true); }
}

void _openDetailsPage(BuildContext context, Map<String, dynamic> item) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _UnifiedDetailsSheet(item: item)));
}

class _UnifiedDetailsSheet extends StatefulWidget {
  const _UnifiedDetailsSheet({required this.item});
  final Map<String, dynamic> item;
  @override
  State<_UnifiedDetailsSheet> createState() => _UnifiedDetailsSheetState();
}

class _UnifiedDetailsSheetState extends State<_UnifiedDetailsSheet> {
  late Future<Map<String, dynamic>> _future;
  bool _starting = false;
  bool _savingFavorite = false;
  final Map<int, Future<List<Map<String, dynamic>>>> _episodeFutures = {};

  Future<void> _saveToList(Map<String, dynamic> details) async {
    if (_savingFavorite) return;
    final rawId = details['tmdbId'] ?? widget.item['tmdbId'] ?? details['id'] ?? widget.item['id'];
    final itemId = rawId is num ? rawId.toInt().toString() : int.tryParse(rawId?.toString() ?? '')?.toString();
    final type = (widget.item['mediaType'] ?? details['mediaType']) == 'movie' || widget.item['type'] == 'movie' ? 'movie' : 'show';
    if (itemId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Identifiant du titre indisponible : impossible de l’ajouter à Ma liste.')));
      return;
    }
    setState(() => _savingFavorite = true);
    try {
      await _favoriteRequest('POST', data: {
        'itemId': itemId,
        'type': type,
        'title': (details['title'] ?? widget.item['title'] ?? 'Sans titre').toString(),
        'summary': (details['overview'] ?? details['summary'] ?? widget.item['summary'] ?? '').toString(),
        'year': (details['year'] ?? widget.item['year'] ?? '').toString(),
        'posterUrl': (details['posterUrl'] ?? widget.item['posterUrl'] ?? '').toString(),
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ajouté à Ma liste.')));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ajout impossible : $error')));
    } finally {
      if (mounted) setState(() => _savingFavorite = false);
    }
  }
  @override
  void initState() {
    super.initState();
    final id = widget.item['tmdbId'];
    final type = widget.item['mediaType'] == 'movie' ? 'movie' : 'tv';
    _future = id is num
        ? _fetchAppJson('/api/app/metadata/details?id=$id&type=$type')
        : Future.value(widget.item);
  }

  Future<List<Map<String, dynamic>>> _loadSeasonEpisodes(int seasonNumber) async {
    final id = widget.item['tmdbId'];
    if (id is! num) return [];
    final data = await _fetchAppJson('/api/app/metadata/season?id=$id&season=$seasonNumber');
    final raw = data['episodes'];
    return raw is List ? raw.whereType<Map>().map((episode) => Map<String, dynamic>.from(episode)).toList() : <Map<String, dynamic>>[];
  }

  Future<void> _play({int? seasonNumber, int? episodeNumber, String? episodeTitle}) async {
    setState(() => _starting = true);
    try {
      final tmdbId = widget.item['tmdbId'];
      if (tmdbId is! num) throw Exception('Identifiant TMDB indisponible pour ce titre.');
      final mediaType = widget.item['mediaType'] == 'movie' ? 'movie' : 'series';
      final episodeQuery = seasonNumber != null && episodeNumber != null
          ? '&season=$seasonNumber&episode=$episodeNumber'
          : '';
      final data = await _fetchAppJson('/api/app/source-playback-options?tmdbId=${tmdbId.toInt()}&type=$mediaType$episodeQuery');
      final raw = data['options'];
      final options = raw is List
          ? raw.whereType<Map>().map((entry) => Map<String, dynamic>.from(entry)).toList()
          : <Map<String, dynamic>>[];
      if (!mounted) return;
      if (options.isEmpty) {
        throw Exception('Aucun flux autorisé trouvé dans les add-ons activés.');
      }
      Map<String, dynamic>? selected;
      if (options.length == 1) {
        selected = options.first;
      } else {
        selected = await showDialog<Map<String, dynamic>>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: _surface,
            title: const Text('Choisir une source vidéo'),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final option in options)
                    ListTile(
                      leading: const Icon(Icons.play_circle_outline, color: _red),
                      title: Text((option['sourceName'] ?? 'Add-on').toString()),
                      subtitle: Text([
                        (option['quality'] ?? '').toString(),
                        (option['language'] ?? '').toString(),
                        (option['format'] ?? '').toString().toUpperCase(),
                      ].where((value) => value.isNotEmpty).join(' · ').isEmpty
                          ? 'Flux vidéo disponible'
                          : [
                              (option['quality'] ?? '').toString(),
                              (option['language'] ?? '').toString(),
                              (option['format'] ?? '').toString().toUpperCase(),
                            ].where((value) => value.isNotEmpty).join(' · ')),
                      onTap: () => Navigator.pop(dialogContext, option),
                    ),
                ],
              ),
            ),
          ),
        );
      }
      if (selected == null || !mounted) return;
      Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(
        builder: (_) => _DirectSourcePlayerPage(
          url: (selected!['url'] ?? '').toString(),
          title: (episodeTitle ?? widget.item['title'] ?? 'Lecture').toString(),
        ),
      ));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lecture indisponible : $error')));
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final backdrop = (item['backdropUrl'] ?? item['posterUrl'] ?? '').toString();
    final isSeries = item['mediaType'] != 'movie' && item['type'] == 'show';
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snapshot) {
            final details = snapshot.data ?? item;
            final title = (details['title'] ?? item['title'] ?? '').toString();
            final overview = (details['overview'] ?? details['summary'] ?? item['summary'] ?? 'Aucun résumé disponible.').toString();
            final cast = details['cast'] is List ? details['cast'] as List : const [];
            final seasons = details['seasons'] is List ? details['seasons'] as List : const [];
            final width = MediaQuery.of(context).size.width;
            final wide = width >= 850;
            final heroHeight = wide ? 570.0 : 510.0;
            return ListView(
              padding: EdgeInsets.zero,
              children: [
                SizedBox(
                  height: heroHeight,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (backdrop.isNotEmpty)
                        CachedNetworkImage(
                          imageUrl: backdrop,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          errorWidget: (_, __, ___) => const ColoredBox(color: _surface),
                        )
                      else
                        const ColoredBox(color: _surface),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: .58),
                              Colors.black.withValues(alpha: .12),
                              _background.withValues(alpha: .92),
                              _background,
                            ],
                            stops: const [0, .30, .78, 1],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        left: 12,
                        right: 12,
                        child: Row(
                          children: [
                            Material(
                              color: Colors.black.withValues(alpha: .48),
                              shape: const CircleBorder(),
                              child: IconButton(
                                tooltip: 'Retour',
                                onPressed: () => Navigator.of(context).maybePop(),
                                icon: const Icon(Icons.arrow_back_rounded),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text('ULTIMATE STREAM', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.8, fontSize: 13)),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1180),
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(wide ? 42 : 22, 20, wide ? 42 : 22, 28),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.circular(4)),
                                    child: Text(isSeries ? 'SÉRIE' : 'FILM', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    title,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: wide ? 48 : 34, height: 1.04, fontWeight: FontWeight.w900, letterSpacing: -.6, shadows: const [Shadow(color: Colors.black87, blurRadius: 18)]),
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 9,
                                    runSpacing: 8,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      if ((details['year'] ?? item['year'] ?? '').toString().isNotEmpty)
                                        _detailMeta(Icons.calendar_today_outlined, (details['year'] ?? item['year']).toString()),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  ConstrainedBox(
                                    constraints: BoxConstraints(maxWidth: wide ? 680 : 560),
                                    child: Text(overview, maxLines: wide ? 4 : 3, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white.withValues(alpha: .92), fontSize: wide ? 15 : 14, height: 1.55)),
                                  ),
                                  const SizedBox(height: 22),
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 10,
                                    children: [
                                      FilledButton.icon(
                                        style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 15), textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                                        onPressed: _starting ? null : _play,
                                        icon: _starting ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.play_arrow_rounded, size: 25),
                                        label: Text(_starting ? 'Recherche d’une source…' : 'Lecture'),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: _savingFavorite ? null : () => _saveToList(details),
                                        icon: _savingFavorite
                                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                                            : const Icon(Icons.bookmark_add_outlined),
                                        label: Text(_savingFavorite ? 'Ajout…' : 'Ma liste'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.white,
                                          side: const BorderSide(color: Colors.white54),
                                          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (snapshot.connectionState == ConnectionState.waiting) ...[
                                    const SizedBox(height: 16),
                                    const LinearProgressIndicator(color: _red),
                                  ],
                                  if (snapshot.hasError)
                                    Padding(padding: const EdgeInsets.only(top: 10), child: Text('Certaines informations ne sont pas disponibles pour le moment.', style: TextStyle(color: Colors.white.withValues(alpha: .7), fontSize: 12))),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(wide ? 42 : 20, 8, wide ? 42 : 20, 42),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (cast.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            const Text('Distribution', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 9,
                              runSpacing: 9,
                              children: [
                                for (final person in cast.take(12))
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                                    decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white.withValues(alpha: .06))),
                                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                                      Text((person['name'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
                                      if ((person['character'] ?? '').toString().isNotEmpty)
                                        Text((person['character'] ?? '').toString(), style: const TextStyle(color: _muted, fontSize: 12)),
                                    ]),
                                  ),
                              ],
                            ),
                          ],
                          if (seasons.isNotEmpty) ...[
                            const SizedBox(height: 30),
                            const Text('Épisodes et saisons', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 10),
                            for (final season in seasons)
                              Builder(builder: (context) {
                                final seasonNumber = (season['seasonNumber'] as num?)?.toInt() ?? 0;
                                final future = _episodeFutures[seasonNumber];
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(10)),
                                  child: ExpansionTile(
                                    shape: const RoundedRectangleBorder(),
                                    collapsedShape: const RoundedRectangleBorder(),
                                    title: Text((season['name'] ?? 'Saison').toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
                                    subtitle: Text('${season['episodeCount'] ?? 0} épisodes', style: const TextStyle(color: _muted)),
                                    onExpansionChanged: (expanded) {
                                      if (expanded && !_episodeFutures.containsKey(seasonNumber)) {
                                        setState(() => _episodeFutures[seasonNumber] = _loadSeasonEpisodes(seasonNumber));
                                      }
                                    },
                                    children: [
                                      if (future == null)
                                        const ListTile(title: Text('Ouvrez cette saison pour charger les épisodes.'))
                                      else
                                        FutureBuilder<List<Map<String, dynamic>>>(
                                          future: future,
                                          builder: (context, episodeSnapshot) {
                                            if (episodeSnapshot.connectionState != ConnectionState.done) return const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator(color: _red)));
                                            final episodes = episodeSnapshot.data ?? [];
                                            if (episodes.isEmpty) return const ListTile(title: Text('Aucun épisode disponible.'));
                                            return Column(children: [
                                              for (final episode in episodes)
                                                ListTile(
                                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                                                  leading: ClipRRect(
                                                    borderRadius: BorderRadius.circular(6),
                                                    child: episode['stillUrl'] == null
                                                        ? Container(width: 104, height: 60, color: _background, child: const Icon(Icons.play_circle_outline))
                                                        : CachedNetworkImage(imageUrl: episode['stillUrl'].toString(), width: 104, height: 60, fit: BoxFit.cover),
                                                  ),
                                                  title: Text('${episode['episodeNumber'] ?? ''}. ${episode['title'] ?? 'Épisode'}', style: const TextStyle(fontWeight: FontWeight.w700)),
                                                  subtitle: Text((episode['overview'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted)),
                                                  trailing: IconButton(icon: const Icon(Icons.play_circle_fill_rounded, color: _red, size: 30), onPressed: () => _play(seasonNumber: seasonNumber, episodeNumber: (episode['episodeNumber'] as num?)?.toInt(), episodeTitle: (episode['title'] ?? 'Épisode').toString())),
                                                ),
                                            ]);
                                          },
                                        ),
                                    ],
                                  ),
                                );
                              }),
                          ],
                          if (cast.isEmpty && seasons.isEmpty)
                            const Text('Les informations complémentaires ne sont pas disponibles.', style: TextStyle(color: _muted)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _detailMeta(IconData icon, String label) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 15, color: Colors.white70),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
    ]);
  }

}

class _DirectSourcePlayerPage extends StatefulWidget {
  const _DirectSourcePlayerPage({required this.url, required this.title});
  final String url;
  final String title;

  @override
  State<_DirectSourcePlayerPage> createState() => _DirectSourcePlayerPageState();
}

class _DirectSourcePlayerPageState extends State<_DirectSourcePlayerPage> {
  late final Player _player = Player(
    configuration: const PlayerConfiguration(
      bufferSize: 64 * 1024 * 1024,
      protocolWhitelist: [
        'http', 'https', 'tcp', 'tls', 'crypto',
        'rtmp', 'rtmps', 'rtsp', 'udp', 'rtp', 'srt', 'rist',
      ],
    ),
  );
  late final VideoController _controller = VideoController(_player);
  String? _error;
  bool _opening = true;
  bool _controlsVisible = true;
  double _speed = 1.0;
  int _attempt = 0;
  Timer? _hideControlsTimer;
  bool _isSeekingPlayback = false;
  Duration _pendingSeekPosition = Duration.zero;

  @override
  void initState() {
    super.initState();
    _enterFullscreen();
    _openSource();
  }

  Future<void> _enterFullscreen() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  Future<void> _restoreSystemUi() async {
    _hideControlsTimer?.cancel();
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  String _streamTypeLabel() {
    final uri = Uri.tryParse(widget.url);
    final path = (uri?.path ?? '').toLowerCase();
    final extension = path.contains('.') ? path.split('.').last : '';
    const labels = <String, String>{
      'm3u8': 'HLS / M3U8', 'm3u': 'Playlist M3U', 'ts': 'MPEG-TS',
      'mpd': 'MPEG-DASH', 'mp4': 'MP4', 'm4v': 'M4V',
      'mkv': 'Matroska', 'mov': 'QuickTime', 'webm': 'WebM',
      'flv': 'FLV', 'avi': 'AVI', 'mp3': 'Audio MP3',
      'aac': 'Audio AAC', 'm4a': 'Audio M4A', 'ogg': 'Audio OGG',
      'opus': 'Audio Opus',
    };
    if (labels.containsKey(extension)) return labels[extension]!;
    switch (uri?.scheme.toLowerCase()) {
      case 'rtmp':
      case 'rtmps': return 'RTMP';
      case 'rtsp': return 'RTSP';
      case 'udp':
      case 'rtp': return 'Transport UDP/RTP';
      case 'srt': return 'SRT';
      case 'rist': return 'RIST';
      default: return 'Flux réseau automatique';
    }
  }

  bool _isSupportedNetworkUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null || !uri.hasAuthority || uri.host.isEmpty) return false;
    return const {
      'http', 'https', 'rtmp', 'rtmps', 'rtsp', 'udp', 'rtp', 'srt', 'rist',
    }.contains(uri.scheme.toLowerCase());
  }

  Future<void> _openSource() async {
    if (!_isSupportedNetworkUrl(widget.url)) {
      if (mounted) {
        setState(() {
          _opening = false;
          _error = 'Adresse de flux invalide ou protocole réseau non pris en charge.';
          _controlsVisible = true;
        });
      }
      return;
    }
    final attempt = ++_attempt;
    if (mounted) setState(() { _opening = true; _error = null; _controlsVisible = true; });
    try {
      // Stop the previous session before retrying or switching the source.
      await _player.stop();
      if (!mounted || attempt != _attempt) return;
      await _player.open(Media(widget.url.trim())).timeout(
        const Duration(seconds: 35),
        onTimeout: () => throw TimeoutException('Le flux ne répond pas après 35 secondes.'),
      );
      if (mounted && attempt == _attempt) {
        setState(() => _opening = false);
        _scheduleControlsHide();
      }
    } catch (error) {
      if (attempt == _attempt) {
        try {
          await _player.stop();
        } catch (_) {
          // Keep the original playback error for the user.
        }
      }
      if (mounted && attempt == _attempt) {
        final message = error is TimeoutException
            ? 'Le flux ne répond pas après 35 secondes. Vérifie la source ou réessaie.'
            : error.toString();
        setState(() { _opening = false; _error = message; _controlsVisible = true; });
      }
    }
  }

  String _formatPlaybackTime(Duration value) {
    final totalSeconds = value.inSeconds < 0 ? 0 : value.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$mm:$ss' : '$mm:$ss';
  }

  void _beginPlaybackSeek(double value) {
    _hideControlsTimer?.cancel();
    setState(() {
      _isSeekingPlayback = true;
      _pendingSeekPosition = Duration(milliseconds: value.round());
      _controlsVisible = true;
    });
  }

  void _updatePlaybackSeek(double value) {
    setState(() {
      _pendingSeekPosition = Duration(milliseconds: value.round());
    });
  }

  Future<void> _finishPlaybackSeek(double value) async {
    final target = Duration(milliseconds: value.round());
    setState(() {
      _pendingSeekPosition = target;
      _isSeekingPlayback = false;
    });
    try {
      await _player.seek(target);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cette source ne permet pas de déplacer la lecture.')),
        );
      }
    }
    _scheduleControlsHide();
  }

  Widget _playbackTimeline() {
    return StreamBuilder<Duration>(
      stream: _player.stream.duration,
      initialData: _player.state.duration,
      builder: (context, durationSnapshot) {
        final duration = durationSnapshot.data ?? Duration.zero;
        if (duration <= Duration.zero) return const SizedBox.shrink();
        return StreamBuilder<Duration>(
          stream: _player.stream.position,
          initialData: _player.state.position,
          builder: (context, positionSnapshot) {
            final livePosition = positionSnapshot.data ?? Duration.zero;
            final position = _isSeekingPlayback ? _pendingSeekPosition : livePosition;
            final maxMs = duration.inMilliseconds.toDouble();
            final value = position.inMilliseconds.toDouble().clamp(0.0, maxMs);
            return Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: _red,
                      inactiveTrackColor: Colors.white30,
                      thumbColor: _red,
                      overlayColor: _red.withValues(alpha: 0.18),
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                    ),
                    child: Slider(
                      min: 0,
                      max: maxMs,
                      value: value,
                      onChangeStart: _beginPlaybackSeek,
                      onChanged: _updatePlaybackSeek,
                      onChangeEnd: _finishPlaybackSeek,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_formatPlaybackTime(position),
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                      Text(_formatPlaybackTime(duration),
                        style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _scheduleControlsHide() {
    _hideControlsTimer?.cancel();
    if (!_controlsVisible || _opening || _error != null) return;
    _hideControlsTimer = Timer(Duration(seconds: _playerControlsHideDelaySeconds.value), () {
      if (mounted && _player.state.playing) setState(() => _controlsVisible = false);
    });
  }

  void _showControls() {
    if (!_controlsVisible) {
      setState(() => _controlsVisible = true);
    }
    _scheduleControlsHide();
  }

  Future<void> _togglePlayback() async {
    if (_player.state.playing) {
      await _player.pause();
      _hideControlsTimer?.cancel();
      if (mounted) setState(() => _controlsVisible = true);
    } else {
      await _player.play();
      _showControls();
    }
  }

  Future<void> _chooseSpeed() async {
    const speeds = <double>[0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0];
    final selected = await showModalBottomSheet<double>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(padding: EdgeInsets.all(18), child: Text('Vitesse de lecture', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          for (final speed in speeds)
            ListTile(
              leading: Icon(speed == _speed ? Icons.check_circle : Icons.speed, color: speed == _speed ? _red : Colors.white70),
              title: Text(speed == 1.0 ? 'Normale' : '$speed×'),
              onTap: () => Navigator.pop(context, speed),
            ),
        ],
      )),
    );
    if (selected == null || !mounted) return;
    await _player.setRate(selected);
    if (mounted) setState(() => _speed = selected);
    _showControls();
  }

  String _trackLabel(dynamic track, String fallback) {
    final title = (track.title ?? '').toString().trim();
    final language = (track.language ?? '').toString().trim();
    if (title.isNotEmpty) return title;
    if (language.isNotEmpty) return language.toUpperCase();
    if (track.id == 'auto') return fallback;
    if (track.id == 'no') return 'Désactivé';
    return 'Piste ${track.id}';
  }

  Future<void> _chooseAudioTrack() async {
    final tracks = _player.state.tracks.audio;
    if (!mounted) return;
    if (tracks.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aucune autre langue audio proposée par cette source.')));
      _showControls();
      return;
    }
    final selected = await showModalBottomSheet<AudioTrack>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(padding: EdgeInsets.all(18), child: Text('Langue audio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          for (final track in tracks)
            ListTile(
              leading: const Icon(Icons.volume_up_rounded),
              title: Text(_trackLabel(track, 'Automatique')),
              onTap: () => Navigator.pop(context, track),
            ),
        ],
      )),
    );
    if (selected != null) await _player.setAudioTrack(selected);
    _showControls();
  }

  Future<void> _chooseSubtitleTrack() async {
    final tracks = _player.state.tracks.subtitle.toList();
    if (!tracks.any((track) => track.id == 'no')) tracks.insert(0, SubtitleTrack.no());
    if (!mounted) return;
    final selected = await showModalBottomSheet<SubtitleTrack>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(padding: EdgeInsets.all(18), child: Text('Sous-titres', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          for (final track in tracks)
            ListTile(
              leading: Icon(track.id == 'no' ? Icons.closed_caption_disabled : Icons.closed_caption, color: track.id == 'no' ? Colors.white70 : _red),
              title: Text(track.id == 'no' ? 'Désactivés' : _trackLabel(track, 'Automatique')),
              trailing: _player.state.track.subtitle.id == track.id ? const Icon(Icons.check_circle, color: _red) : null,
              onTap: () => Navigator.pop(context, track),
            ),
        ],
      )),
    );
    if (selected != null) await _player.setSubtitleTrack(selected);
    _showControls();
  }

  @override
  void dispose() {
    _attempt++;
    _hideControlsTimer?.cancel();
    _player.dispose();
    _restoreSystemUi();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLive = RegExp(r'\\b(live|direct)\\b', caseSensitive: false).hasMatch(widget.title);
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _showControls,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Video(
              controller: _controller,
              controls: (state) => const SizedBox.shrink(),
            ),
            if (_opening)
              const ColoredBox(
                color: Color(0x88000000),
                child: Center(child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(width: 40, height: 40, child: CircularProgressIndicator(color: _red, strokeWidth: 3)),
                    SizedBox(height: 14),
                    Text('Connexion au flux…', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                  ],
                )),
              ),
            if (_error != null)
              ColoredBox(
                color: const Color(0xDD000000),
                child: Center(child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.wifi_off_rounded, color: _red, size: 46),
                    const SizedBox(height: 12),
                    const Text('Lecture indisponible', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 18),
                    FilledButton.icon(onPressed: _openSource, icon: const Icon(Icons.refresh_rounded), label: const Text('Réessayer')),
                  ]),
                )),
              ),
            if (_controlsVisible && _error == null)
              DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xB8000000), Colors.transparent, Colors.transparent, Color(0xD9000000)], stops: [0, 0.28, 0.58, 1]),
                ),
                child: SafeArea(child: Column(children: [
                  Row(children: [
                    IconButton(
                      tooltip: 'Retour',
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800))),
                    if (isLive)
                      Container(margin: const EdgeInsets.only(right: 14), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.circular(5)), child: const Text('● LIVE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900))),
                    if (!isLive)
                      Padding(padding: const EdgeInsets.only(right: 14), child: Text(_streamTypeLabel(), style: const TextStyle(color: Colors.white70, fontSize: 11))),
                  ]),
                  const Spacer(),
                  Center(
                    child: StreamBuilder<bool>(
                      stream: _player.stream.playing,
                      initialData: _player.state.playing,
                      builder: (context, snapshot) => IconButton(
                        iconSize: 68,
                        onPressed: _togglePlayback,
                        icon: Icon(snapshot.data == true ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded, color: Colors.white),
                      ),
                    ),
                  ),
                  const Spacer(),
                  _playbackTimeline(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _fullscreenAction(Icons.audiotrack_rounded, 'Audio', _chooseAudioTrack),
                        _fullscreenAction(Icons.closed_caption_rounded, 'Sous-titres', _chooseSubtitleTrack),
                        _fullscreenAction(Icons.speed_rounded, _speed == 1 ? 'Vitesse' : '$_speed×', _chooseSpeed),
                        _fullscreenAction(Icons.refresh_rounded, 'Recharger', _openSource),
                      ],
                    ),
                  ),
                ])),
              ),
            if (!_opening && _error == null)
              StreamBuilder<bool>(
                stream: _player.stream.buffering,
                initialData: false,
                builder: (context, snapshot) => snapshot.data == true
                    ? const Stack(
                        children: [
                          Align(
                            alignment: Alignment.topCenter,
                            child: LinearProgressIndicator(
                              minHeight: 3,
                              color: _red,
                              backgroundColor: Colors.white12,
                            ),
                          ),
                          Center(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Color(0xB8000000),
                                borderRadius: BorderRadius.all(Radius.circular(12)),
                              ),
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 19,
                                      height: 19,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: _red,
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'Reconnexion au flux…',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _fullscreenAction(IconData icon, String label, VoidCallback onPressed) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 19, color: Colors.white),
      label: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
      style: TextButton.styleFrom(backgroundColor: Colors.black45, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
    );
  }
}

class _WelcomeHero extends StatelessWidget {
  const _WelcomeHero();
  @override Widget build(BuildContext context) => Container(width: double.infinity, height: 340, margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF64151C), Color(0xFF211012), Color(0xFF090909)])),
    child: const Padding(padding: EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('ULTIMATE STREAM', style: TextStyle(color: _red, fontWeight: FontWeight.w900, letterSpacing: 2)), SizedBox(height: 12),
      Text('Tout votre divertissement.\nAu même endroit.', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, height: 1.05)),
      SizedBox(height: 12), Text('Films et séries de votre bibliothèque personnelle.', style: TextStyle(color: Colors.white70)),
    ])));
}

class _StreamingHero extends StatelessWidget {
  const _StreamingHero({
    required this.item,
    required this.imageUrl,
    required this.onDetails,
    required this.onExplore,
  });

  final Map<String, dynamic> item;
  final String? imageUrl;
  final VoidCallback onDetails;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 850;
    final heroHeight = wide ? 560.0 : 470.0;
    final posterUrl = (item['posterUrl'] ?? '').toString();
    final imageHeaders = posterUrl.isNotEmpty && imageUrl == posterUrl
        ? null
        : {'Authorization': 'Bearer $_apiKey'};
    final title = (item['title'] ?? 'À découvrir').toString();
    final summary = (item['summary'] ?? '').toString();
    final year = (item['year'] ?? '').toString();
    final type = (item['type'] ?? item['mediaType'] ?? '').toString();
    final metadata = [
      if (year.isNotEmpty) year,
      if (type == 'movie' || type == 'film') 'Film',
      if (type == 'show' || type == 'tv') 'Série',
    ];

    return SizedBox(
      height: heroHeight,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl != null)
            CachedNetworkImage(
              imageUrl: imageUrl!,
              httpHeaders: imageHeaders,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorWidget: (_, __, ___) =>
                  const ColoredBox(color: _surface),
            )
          else
            const ColoredBox(color: _surface),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x99000000),
                  Color(0x16000000),
                  Color(0xF5080808),
                ],
                stops: [0, 0.42, 1],
              ),
            ),
          ),
          Positioned(
            left: wide ? 56 : 22,
            right: wide ? 56 : 22,
            bottom: wide ? 54 : 30,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 4,
                        height: 16,
                        decoration: BoxDecoration(
                          color: _red,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 9),
                      const Text(
                        'ULTIMATE STREAM  •  À LA UNE',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: wide ? 46 : 32,
                      height: 1.02,
                      fontWeight: FontWeight.w900,
                      shadows: const [
                        Shadow(color: Colors.black, blurRadius: 16),
                      ],
                    ),
                  ),
                  if (metadata.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      metadata.join('  •  '),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  if (summary.isNotEmpty) ...[
                    const SizedBox(height: 9),
                    Text(
                      summary,
                      maxLines: wide ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        height: 1.4,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: onDetails,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Voir le titre'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 13,
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: onExplore,
                        icon: const Icon(Icons.grid_view_rounded),
                        label: const Text('Explorer'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white54),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 13,
                          ),
                        ),
                      ),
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

class _PosterRail extends StatelessWidget {
  const _PosterRail({
    required this.title,
    required this.items,
    required this.imageFor,
    required this.onTap,
  });

  final String title;
  final List<Map<String, dynamic>> items;
  final String? Function(Map<String, dynamic>) imageFor;
  final ValueChanged<Map<String, dynamic>> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text(
              title,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 205,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 11),
              itemBuilder: (context, index) {
                final item = items[index];
                final image = imageFor(item);
                final posterUrl = (item['posterUrl'] ?? '').toString();
                return SizedBox(
                  width: 128,
                  child: InkWell(
                    onTap: () => onTap(item),
                    borderRadius: BorderRadius.circular(7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(7),
                            child: SizedBox(
                              width: double.infinity,
                              child: image == null
                                  ? Container(
                                      color: _surface,
                                      child: const Icon(
                                        Icons.movie_outlined,
                                        color: _muted,
                                      ),
                                    )
                                  : CachedNetworkImage(
                                      imageUrl: image,
                                      httpHeaders: posterUrl.isNotEmpty
                                          ? null
                                          : {'Authorization': 'Bearer $_apiKey'},
                                      fit: BoxFit.cover,
                                      placeholder: (_, __) =>
                                          Container(color: _surface),
                                      errorWidget: (_, __, ___) =>
                                          Container(color: _surface),
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          (item['title'] ?? '').toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ExploreCard extends StatelessWidget {
  const _ExploreCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 292,
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Ink(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colors,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, size: 30, color: Colors.white),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key, required this.title, required this.subtitle, required this.icon, required this.message});
  final String title;
  final String subtitle;
  final IconData icon;
  final String message;
  @override State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  late Future<List<Map<String, dynamic>>> _favorites;
  @override void initState() { super.initState(); _favorites = _loadFavorites(); }
  Future<void> _refresh() async { final next = _loadFavorites(); setState(() => _favorites = next); await next; }
  @override Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _favorites, builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator(color: _red));
      }
      if (snapshot.hasError) {
        return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.cloud_off_outlined, size: 48, color: _red),
        const SizedBox(height: 12),
        Text(snapshot.error.toString().replaceFirst('Exception: ', ''), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Réessayer')),
        ]));
      }
      final items = snapshot.data ?? [];
      if (items.isEmpty) {
        return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(widget.icon, size: 58, color: _red),
        const SizedBox(height: 16),
        Text(widget.title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text('Votre liste est vide. Ajoutez un film ou une série depuis sa fiche.', style: TextStyle(color: _muted), textAlign: TextAlign.center),
        ]));
      }
      return RefreshIndicator(color: _red, onRefresh: _refresh, child: ListView.separated(
        padding: const EdgeInsets.all(16), itemCount: items.length,
        separatorBuilder: (_, __) => const Divider(color: Color(0xFF303030)),
        itemBuilder: (context, index) {
          final item = items[index];
          return ListTile(
            leading: SizedBox(width: 54, height: 76, child: (item['poster_url'] ?? '').toString().isEmpty
              ? const Icon(Icons.bookmark, color: _red)
              : CachedNetworkImage(
                  imageUrl: (item['poster_url'] ?? '').toString(), fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => const Icon(Icons.bookmark, color: _red),
                )),
            title: Text((item['title'] ?? 'Sans titre').toString()),
            subtitle: Text((item['year'] ?? '').toString()),
            trailing: IconButton(
              tooltip: 'Retirer de Ma liste',
              icon: const Icon(Icons.bookmark_remove_outlined),
              onPressed: () async {
                try {
                  await _favoriteRequest('DELETE', itemId: (item['item_id'] ?? '').toString(), type: (item['item_type'] ?? '').toString());
                  await _refresh();
                } catch (error) {
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
                }
              },
            ),
            onTap: () => _openDetailsPage(context, {
              'id': item['item_id'],
              'tmdbId': int.tryParse((item['item_id'] ?? '').toString()),
              'mediaType': item['item_type'] == 'movie' ? 'movie' : 'tv',
              'type': item['item_type'],
              'title': item['title'],
              'year': item['year'],
              'summary': item['summary'],
              'posterUrl': item['poster_url'],
            }),
          );
        },
      ));
    });
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'U',
          style: TextStyle(
            color: _red,
            fontSize: 32,
            fontWeight: FontWeight.w900,
            height: 1,
          ),
        ),
        if (!compact) ...[
          const SizedBox(width: 7),
          const Text(
            'ULTIMATE STREAM',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.7,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }
}


class SportsPage extends StatefulWidget {
  const SportsPage({super.key});
  @override
  State<SportsPage> createState() => _SportsPageState();
}

class _SportsPageState extends State<SportsPage> {
  int _section = 0;
  String _genre = '';
  late Future<Map<String, dynamic>> _catalog;

  static const _sections = ['En direct', 'Résumés', 'Découvrir'];
  static const _sports = [
    'Football', 'Cricket', 'Basketball', 'Motorsport', 'Moto', 'Esports', 'Tennis', 'Baseball',
    'Hockey', 'Rugby', 'American Football', 'MMA', 'Golf', 'Darts',
    'Premier League', 'Championship', 'Serie A', 'LaLiga', 'Bundesliga',
    'Ligue 1', 'FA Cup', 'Champions League', 'Europa League',
    'UEFA Nations League', 'DFB Cup',
  ];

  @override
  void initState() {
    super.initState();
    _catalog = _loadCatalog();
  }

  Future<Map<String, dynamic>> _loadCatalog() {
    final query = <String, String>{'section': ['live', 'highlights', 'discover'][_section]};
    if (_genre.isNotEmpty) query['genre'] = _genre;
    final path = Uri(path: '/api/app/sports/catalog', queryParameters: query).toString();
    return _fetchAppJson(path);
  }

  void _selectSection(int index) {
    setState(() {
      _section = index;
      _genre = '';
      _catalog = _loadCatalog();
    });
  }

  Future<void> _filterGenre(String genre) async {
    setState(() {
      _genre = _genre == genre ? '' : genre;
      _catalog = _loadCatalog();
    });
  }

  Future<void> _openSportsItem(Map<String, dynamic> item) async {
    try {
      final sourceId = (item['sourceId'] ?? '').toString();
      final itemId = (item['sourceItemId'] ?? '').toString();
      final mediaType = (item['mediaType'] ?? '').toString();
      final query = Uri(queryParameters: {'sourceId': sourceId, 'itemId': itemId, 'type': mediaType}).query;
      final result = await _fetchAppJson('/api/app/sports/streams?$query');
      final raw = result['streams'];
      final streams = raw is List ? raw.whereType<Map>().map((entry) => Map<String, dynamic>.from(entry)).toList() : <Map<String, dynamic>>[];
      if (!mounted) return;
      if (streams.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aucun flux HTTPS direct disponible pour cet événement.')));
        return;
      }
      Map<String, dynamic>? selected = streams.first;
      if (streams.length > 1) {
        selected = await showModalBottomSheet<Map<String, dynamic>>(
          context: context,
          backgroundColor: _surface,
          builder: (context) => SafeArea(child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(padding: EdgeInsets.all(18), child: Text('Choisir une source', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
              for (final stream in streams)
                ListTile(
                  leading: const Icon(Icons.play_circle_outline, color: _red),
                  title: Text((stream['title'] ?? 'Flux vidéo').toString()),
                  subtitle: Text([stream['quality'], stream['language']].where((value) => value != null && value.toString().isNotEmpty).join(' · ')),
                  onTap: () => Navigator.pop(context, stream),
                ),
            ],
          )),
        );
      }
      if (selected == null || !mounted) return;
      final mediaUrl = (selected['url'] ?? '').toString();
      if (!mediaUrl.startsWith('https://')) throw Exception('URL vidéo HTTPS invalide.');
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _DirectSourcePlayerPage(
        url: mediaUrl,
        title: (item['title'] ?? 'Ultimate Sports').toString(),
      )));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lecture indisponible : $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return RefreshIndicator(
      color: _red,
      onRefresh: () async => setState(() => _catalog = _loadCatalog()),
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('sports-page'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(compact ? 16 : 34, 24, compact ? 16 : 34, 36),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(compact ? 20 : 30),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(colors: [Color(0xFF351014), Color(0xFF171717), Color(0xFF101820)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(children: [Icon(Icons.sports_soccer_rounded, color: _red, size: 25), SizedBox(width: 9), Text('ULTIMATE SPORTS', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w800, letterSpacing: 1.5))]),
              const SizedBox(height: 14),
              Text('Le sport, en direct et en vidéo', style: TextStyle(fontSize: compact ? 25 : 34, fontWeight: FontWeight.w900, color: Colors.white)),
              const SizedBox(height: 8),
              const Text('Matchs, chaînes sportives, résumés et temps forts réunis dans un seul espace.', style: TextStyle(color: Colors.white70, height: 1.5)),
            ]),
          ),
          const SizedBox(height: 22),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < _sections.length; i++)
              ChoiceChip(
                label: Text(_sections[i]), selected: _section == i,
                onSelected: (_) => _selectSection(i),
                selectedColor: _red.withValues(alpha: .24),
                side: BorderSide(color: _section == i ? _red : Colors.white12),
                labelStyle: TextStyle(color: Colors.white, fontWeight: _section == i ? FontWeight.w800 : FontWeight.w500),
              ),
          ]),
          if (_section != 0) ...[
            const SizedBox(height: 18),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final sport in _sports)
                FilterChip(
                  label: Text(sport), selected: _genre == sport,
                  onSelected: (_) => _filterGenre(sport),
                  selectedColor: _red.withValues(alpha: .24),
                  checkmarkColor: Colors.white,
                ),
            ]),
          ],
          const SizedBox(height: 24),
          Row(children: [
            Icon(_section == 0 ? Icons.sensors_rounded : _section == 1 ? Icons.video_library_outlined : Icons.explore_outlined, color: _red),
            const SizedBox(width: 10),
            Expanded(child: Text(_genre.isNotEmpty ? _genre : _sections[_section], style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800))),
            IconButton(tooltip: 'Actualiser', onPressed: () => setState(() => _catalog = _loadCatalog()), icon: const Icon(Icons.refresh)),
          ]),
          const SizedBox(height: 12),
          FutureBuilder<Map<String, dynamic>>(
            future: _catalog,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(42), child: Center(child: CircularProgressIndicator(color: _red)));
              if (snapshot.hasError) return _sportsMessage(Icons.cloud_off_outlined, 'Impossible de charger les événements sportifs.', snapshot.error.toString());
              final raw = snapshot.data?['items'];
              final items = raw is List ? raw.whereType<Map>().map((entry) => Map<String, dynamic>.from(entry)).toList() : <Map<String, dynamic>>[];
              if (items.isEmpty) return _sportsMessage(Icons.sports_outlined, 'Aucun contenu dans cette section.', 'Vérifie que les add-ons sportifs sont installés et activés dans le panneau d’administration puis dans Paramètres → Add-ons.');
              final width = MediaQuery.sizeOf(context).width;
              final columns = width >= 1200 ? 5 : width >= 850 ? 4 : width >= 560 ? 3 : 2;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: columns, crossAxisSpacing: 12, mainAxisSpacing: 16, childAspectRatio: _section == 1 ? 1.18 : .82),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final poster = (item['backdropUrl'] ?? item['posterUrl'] ?? '').toString();
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _openSportsItem(item),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: Stack(fit: StackFit.expand, children: [
                          if (poster.isNotEmpty) CachedNetworkImage(imageUrl: poster, fit: BoxFit.cover, errorWidget: (_, __, ___) => const ColoredBox(color: _surface, child: Icon(Icons.sports, color: _muted)))
                          else const ColoredBox(color: _surface, child: Icon(Icons.sports, color: _muted, size: 34)),
                          if (_section == 0) const Positioned(left: 8, top: 8, child: DecoratedBox(decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.all(Radius.circular(4))), child: Padding(padding: EdgeInsets.symmetric(horizontal: 7, vertical: 4), child: Text('SPORT', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900))))),
                          const Positioned(right: 7, bottom: 7, child: CircleAvatar(radius: 16, backgroundColor: Color(0xCC000000), child: Icon(Icons.play_arrow_rounded, color: Colors.white))),
                        ]),
                      )),
                      const SizedBox(height: 8),
                      Text((item['title'] ?? 'Événement sportif').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                      const SizedBox(height: 3),
                      Text((item['sourceName'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted, fontSize: 11)),
                    ]),
                  );
                },
              );
            },
          ),
        ]),
      ),
    );
  }

  Widget _sportsMessage(IconData icon, String title, String message) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white10)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 30, color: Colors.white70),
      const SizedBox(height: 12),
      Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 7),
      Text(message, style: const TextStyle(color: _muted, height: 1.5)),
    ]),
  );
}

class SourceCatalogPage extends StatefulWidget {
  const SourceCatalogPage({super.key, required this.title, required this.type, required this.emptyMessage});
  final String title;
  final String type;
  final String emptyMessage;
  @override
  State<SourceCatalogPage> createState() => _SourceCatalogPageState();
}

class _SourceCatalogPageState extends State<SourceCatalogPage> {
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _items = [];
  int _page = 0;
  int _totalPages = 1;
  bool _loading = true;
  bool _loadingMore = false;
  Object? _error;
  bool _hasLoaded = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadFirstPage();
  }

  @override
  void didUpdateWidget(covariant SourceCatalogPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.type != widget.type) _loadFirstPage();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _loadingMore || _loading) return;
    if (_scrollController.position.extentAfter < 700) _loadNextPage();
  }

  Future<Map<String, dynamic>> _requestPage(int page) async {
    if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) throw const _CatalogConfigurationException();
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.parse('$base/api/app/unified-catalog').replace(queryParameters: {'type': widget.type, 'page': '$page'});
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
    try {
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
      final response = await request.close().timeout(const Duration(seconds: 35));
      final body = await response.transform(utf8.decoder).join();
      dynamic decoded;
      try { decoded = jsonDecode(body); } catch (_) {
        throw Exception('Réponse invalide du catalogue TMDB (HTTP ${response.statusCode}).');
      }
      if (response.statusCode != 200) {
        final message = decoded is Map ? (decoded['error'] ?? decoded['message']) : null;
        throw Exception(message?.toString() ?? 'Catalogue TMDB indisponible (HTTP ${response.statusCode}).');
      }
      if (decoded is! Map || decoded['items'] is! List) throw Exception('Réponse du catalogue TMDB sans liste de titres.');
      return Map<String, dynamic>.from(decoded);
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _loadFirstPage() async {
    setState(() { _loading = true; _loadingMore = false; _error = null; _items.clear(); _page = 0; _totalPages = 1; _hasLoaded = false; });
    try {
      final result = await _requestPage(1);
      if (!mounted) return;
      final raw = result['items'] as List;
      setState(() {
        _items.addAll(raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)));
        _page = (result['page'] as num?)?.toInt() ?? 1;
        _totalPages = (result['totalPages'] as num?)?.toInt() ?? 1;
        _loading = false;
        _hasLoaded = true;
      });
    } catch (error) {
      if (mounted) setState(() { _error = error; _loading = false; _hasLoaded = true; });
    }
  }

  Future<void> _loadNextPage() async {
    if (_loadingMore || _loading || _page >= _totalPages) return;
    setState(() => _loadingMore = true);
    try {
      final result = await _requestPage(_page + 1);
      if (!mounted) return;
      final existing = _items.map((item) => item['metadataId']?.toString()).whereType<String>().toSet();
      final raw = result['items'] as List;
      final incoming = raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item))
          .where((item) => !existing.contains(item['metadataId']?.toString())).toList();
      setState(() {
        _items.addAll(incoming);
        _page = (result['page'] as num?)?.toInt() ?? _page + 1;
        _totalPages = (result['totalPages'] as num?)?.toInt() ?? _totalPages;
        _loadingMore = false;
      });
    } catch (error) {
      if (mounted) setState(() { _loadingMore = false; _error = error; });
    }
  }

  void _refresh() => _loadFirstPage();

  @override
  Widget build(BuildContext context) {
    if (_loading && _items.isEmpty) return const Center(child: CircularProgressIndicator(color: _red));
    if (_error != null && _items.isEmpty) {
      final missingConfig = _error is _CatalogConfigurationException;
      return Center(child: Padding(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(missingConfig ? Icons.settings_outlined : Icons.cloud_off_outlined, size: 54, color: _red),
            const SizedBox(height: 18),
            Text(widget.title, style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(missingConfig ? widget.emptyMessage : _error.toString().replaceFirst('Exception: ', ''),
              textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, height: 1.5)),
            if (!missingConfig) ...[const SizedBox(height: 18), FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Réessayer'))],
          ],
        )),
      ));
    }
    if (_hasLoaded && _items.isEmpty) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.movie_filter_outlined, size: 52, color: _muted),
        const SizedBox(height: 14),
        Text('Aucun contenu trouvé', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 28), child: Text(
          'Le catalogue TMDB n’a renvoyé aucun titre. Les add-ons servent à trouver les flux vidéo après avoir choisi un film ou une série.',
          textAlign: TextAlign.center, style: TextStyle(color: _muted))),
        const SizedBox(height: 16),
        FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Actualiser')),
      ]));
    }
    return RefreshIndicator(
      onRefresh: _loadFirstPage,
      color: _red,
      child: GridView.builder(
        key: PageStorageKey<String>('catalog-${widget.type}'),
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 190, mainAxisExtent: 285, crossAxisSpacing: 14, mainAxisSpacing: 18),
        itemCount: _items.length + (_loadingMore || _page < _totalPages ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= _items.length) {
            if (_error != null) return Center(child: TextButton.icon(onPressed: _loadNextPage, icon: const Icon(Icons.refresh), label: const Text('Réessayer')));
            return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(color: _red)));
          }
          final item = _items[index];
          final title = (item['title'] ?? 'Sans titre').toString();
          final year = item['year']?.toString() ?? '';
          final poster = (item['posterUrl'] ?? '').toString();
          return InkWell(
            onTap: () => _openDetailsPage(context, item),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: SizedBox(width: double.infinity, child: poster.isEmpty
                  ? Container(color: _surface, child: const Icon(Icons.movie_outlined, size: 42, color: _muted))
                  : CachedNetworkImage(imageUrl: poster, fit: BoxFit.cover, fadeInDuration: Duration.zero,
                      placeholder: (_, __) => Container(color: _surface),
                      errorWidget: (_, __, ___) => Container(color: _surface, child: const Icon(Icons.broken_image_outlined, color: _muted, size: 38))),
              ))),
              const SizedBox(height: 8),
              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
              if (year.isNotEmpty) Text(year, style: const TextStyle(color: _muted, fontSize: 12)),
            ]),
          );
        },
      ),
    );
  }
}

class _CatalogConfigurationException implements Exception {
  const _CatalogConfigurationException();
}

class _SearchDialog extends StatefulWidget {
  const _SearchDialog({required this.onOpenDetails});
  final ValueChanged<Map<String, dynamic>> onOpenDetails;
  @override
  State<_SearchDialog> createState() => _SearchDialogState();
}

class _SearchDialogState extends State<_SearchDialog> {
  final TextEditingController _controller = TextEditingController();
  late final Future<List<Map<String, dynamic>>> _catalogue = _loadCatalogue();

  Future<List<Map<String, dynamic>>> _loadType(String type) async {
    if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) return [];
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.getUrl(Uri.parse('$base/api/app/unified-catalog?type=$type'));
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
      final response = await request.close().timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return [];
      final decoded = jsonDecode(await response.transform(utf8.decoder).join());
      final raw = decoded is Map ? decoded['items'] : null;
      if (raw is! List) return [];
      return raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
    } catch (_) {
      return [];
    } finally {
      client.close(force: true);
    }
  }

  Future<List<Map<String, dynamic>>> _loadCatalogue() async {
    final results = await Future.wait([_loadType('movie'), _loadType('show')]);
    return [...results[0], ...results[1]];
  }

  String? _image(Map<String, dynamic> item) {
    final poster = (item['posterUrl'] ?? '').toString();
    return poster.isEmpty ? null : poster;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 700;
    return Dialog(
      backgroundColor: const Color(0xFF151515),
      insetPadding: EdgeInsets.symmetric(horizontal: wide ? 48 : 12, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 760, maxHeight: MediaQuery.sizeOf(context).height * 0.82),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(child: Text('Rechercher', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900))),
                  IconButton(tooltip: 'Fermer', onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Films, séries, titres…',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _controller.text.isEmpty
                      ? null
                      : IconButton(tooltip: 'Effacer', onPressed: () { _controller.clear(); setState(() {}); }, icon: const Icon(Icons.close)),
                  filled: true,
                  fillColor: const Color(0xFF252525),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: _catalogue,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: _red));
                    }
                    if (snapshot.hasError || snapshot.data == null || snapshot.data!.isEmpty) {
                      return const Center(
                        child: Text('Aucun catalogue disponible. Activez un add-on compatible.', textAlign: TextAlign.center, style: TextStyle(color: _muted)),
                      );
                    }
                    final query = _controller.text.trim().toLowerCase();
                    if (query.isEmpty) {
                      return const Center(child: Text('Saisissez un titre pour rechercher dans les add-ons.', style: TextStyle(color: _muted)));
                    }
                    final results = snapshot.data!.where((item) {
                      final title = (item['title'] ?? '').toString().toLowerCase();
                      final summary = (item['summary'] ?? '').toString().toLowerCase();
                      return title.contains(query) || summary.contains(query);
                    }).take(60).toList();
                    if (results.isEmpty) {
                      return const Center(child: Text('Aucun résultat trouvé.', style: TextStyle(color: _muted)));
                    }
                    return ListView.separated(
                      itemCount: results.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFF303030)),
                      itemBuilder: (context, index) {
                        final item = results[index];
                        final image = _image(item);
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(vertical: 5),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: SizedBox(
                              width: 48,
                              height: 68,
                              child: image == null
                                  ? const ColoredBox(color: _surface, child: Icon(Icons.movie_outlined, color: _muted))
                                  : CachedNetworkImage(imageUrl: image, fit: BoxFit.cover, errorWidget: (_, __, ___) => const ColoredBox(color: _surface)),
                            ),
                          ),
                          title: Text((item['title'] ?? 'Sans titre').toString(), maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text([
                            if ((item['year'] ?? '').toString().isNotEmpty) item['year'].toString(),
                            (item['type'] ?? '').toString() == 'show' ? 'Série' : 'Film',
                          ].join(' • '), style: const TextStyle(color: _muted)),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => widget.onOpenDetails(item),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}



class _ProfileManagerDialog extends StatefulWidget {
  const _ProfileManagerDialog();
  @override
  State<_ProfileManagerDialog> createState() => _ProfileManagerDialogState();
}

class _ProfileManagerDialogState extends State<_ProfileManagerDialog> {
  late Future<Map<String, dynamic>> _future = _profileRequest('GET');
  bool _busy = false;

  Future<void> _refresh() async {
    setState(() => _future = _profileRequest('GET'));
    await _future;
  }

  Future<void> _createProfile() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Nouveau profil'),
        content: TextField(controller: controller, autofocus: true, maxLength: 32, decoration: const InputDecoration(labelText: 'Nom du profil')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Créer')),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty) return;
    setState(() => _busy = true);
    try {
      await _profileRequest('POST', data: {'displayName': name});
      await _refresh();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _renameProfile(Map<String, dynamic> profile) async {
    final controller = TextEditingController(text: (profile['display_name'] ?? '').toString());
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Renommer le profil'),
        content: TextField(controller: controller, autofocus: true, maxLength: 32, decoration: const InputDecoration(labelText: 'Nom du profil')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Enregistrer')),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty) return;
    setState(() => _busy = true);
    try {
      await _profileRequest('PATCH', profileKey: profile['profile_key'].toString(), data: {'displayName': name});
      await _refresh();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteProfile(Map<String, dynamic> profile) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Supprimer ce profil ?'),
        content: Text('Le profil « ${profile['display_name']} », ses favoris et son historique seront supprimés de cet appareil.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _busy = true);
    try {
      await _profileRequest('DELETE', profileKey: profile['profile_key'].toString());
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getString('active_profile_key') == profile['profile_key']) {
        await prefs.setString('active_profile_key', 'default');
      }
      await _refresh();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _selectProfile(Map<String, dynamic> profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('active_profile_key', profile['profile_key'].toString());
    await prefs.setString('active_profile_name', profile['display_name'].toString());
    if (mounted) {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(SnackBar(content: Text('Profil actif : ${profile['display_name']}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _surface,
      title: const Text('Choisir un profil'),
      content: SizedBox(
        width: 420,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator(color: _red)));
            if (snapshot.hasError) return Column(mainAxisSize: MainAxisSize.min, children: [
              Text(snapshot.error.toString()),
              TextButton(onPressed: _refresh, child: const Text('Réessayer')),
            ]);
            final raw = snapshot.data?['profiles'];
            final profiles = raw is List ? raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList() : <Map<String, dynamic>>[];
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final profile in profiles)
                  FutureBuilder<String>(
                    future: _getActiveProfileKey(),
                    builder: (context, activeSnapshot) {
                      final key = profile['profile_key'].toString();
                      final active = activeSnapshot.data == key;
                      return ListTile(
                        enabled: !_busy,
                        leading: CircleAvatar(backgroundColor: active ? _red : const Color(0xFF343434), child: Icon(profile['is_default'] == true ? Icons.person : Icons.face)),
                        title: Text((profile['display_name'] ?? 'Profil').toString()),
                        subtitle: Text(active ? 'Profil actuel' : (profile['is_default'] == true ? 'Principal' : 'Profil de cet appareil')),
                        onTap: () => _selectProfile(profile),
                        trailing: PopupMenuButton<String>(
                          enabled: !_busy,
                          onSelected: (action) {
                            if (action == 'rename') _renameProfile(profile);
                            if (action == 'delete') _deleteProfile(profile);
                          },
                          itemBuilder: (_) => [
                            const PopupMenuItem(value: 'rename', child: Text('Renommer')),
                            if (profile['is_default'] != true) const PopupMenuItem(value: 'delete', child: Text('Supprimer')),
                          ],
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 8),
                Align(alignment: Alignment.centerLeft, child: Text('Maximum : ${snapshot.data?['maxProfiles'] ?? 6} profils sur cet appareil.', style: const TextStyle(color: _muted, fontSize: 12))),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : _refresh, child: const Text('Actualiser')),
        FilledButton.icon(onPressed: _busy ? null : _createProfile, icon: const Icon(Icons.add), label: const Text('Ajouter')),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer')),
      ],
    );
  }
}

class _AppSettingsDialog extends StatefulWidget {
  const _AppSettingsDialog();
  @override
  State<_AppSettingsDialog> createState() => _AppSettingsDialogState();
}

class _AppSettingsDialogState extends State<_AppSettingsDialog> {
  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      final saved = prefs.getInt('player_controls_hide_delay') ?? 4;
      if (mounted && {3, 4, 6, 8}.contains(saved)) _playerControlsHideDelaySeconds.value = saved;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _surface,
      title: const Text('Paramètres de l’application'),
      content: ValueListenableBuilder<int>(
        valueListenable: _playerControlsHideDelaySeconds,
        builder: (context, seconds, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Lecteur vidéo', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text('Délai avant le masquage automatique des commandes pendant la lecture.', style: TextStyle(color: _muted)),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: seconds,
              decoration: const InputDecoration(labelText: 'Masquer les commandes après'),
              items: const [
                DropdownMenuItem(value: 3, child: Text('3 secondes')),
                DropdownMenuItem(value: 4, child: Text('4 secondes')),
                DropdownMenuItem(value: 6, child: Text('6 secondes')),
                DropdownMenuItem(value: 8, child: Text('8 secondes')),
              ],
              onChanged: (value) async {
                if (value == null) return;
                _playerControlsHideDelaySeconds.value = value;
                final prefs = await SharedPreferences.getInstance();
                await prefs.setInt('player_controls_hide_delay', value);
              },
            ),
            const SizedBox(height: 14),
            const Text('La qualité vidéo, les pistes audio et les sous-titres dépendent des options réellement proposées par le flux.', style: TextStyle(color: _muted, fontSize: 12)),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer'))],
    );
  }
}

class IptvPlaylistPage extends StatefulWidget {
  const IptvPlaylistPage({super.key});
  @override
  State<IptvPlaylistPage> createState() => _IptvPlaylistPageState();
}

class _IptvPlaylistPageState extends State<IptvPlaylistPage> {
  static const _storageKey = 'ultimate_stream_iptv_channels_v1';
  final TextEditingController _search = TextEditingController();
  List<Map<String, String>> _channels = [];
  String _group = 'Tous';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _channels = decoded.whereType<Map>().map((item) =>
            item.map((key, value) => MapEntry(key.toString(), value.toString()))).toList();
        }
      }
    } catch (_) {
      _error = 'La playlist enregistrée est illisible. Vous pouvez en importer une nouvelle.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _importPlaylist() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['m3u', 'm3u8'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.single;
      final bytes = file.bytes ?? (file.path != null ? await File(file.path!).readAsBytes() : null);
      if (bytes == null || bytes.isEmpty) throw Exception('Le fichier est vide ou inaccessible.');
      if (bytes.length > 5 * 1024 * 1024) throw Exception('La playlist dépasse la limite de 5 Mo.');
      final text = utf8.decode(bytes, allowMalformed: true);
      final parsed = parseM3uPlaylist(text);
      if (parsed.isEmpty) throw Exception('Aucune chaîne valide trouvée dans ce fichier M3U.');
      final named = parsed.map((channel) => {
        ...channel,
        'playlist': file.name,
      }).toList();
      final prefs = await SharedPreferences.getInstance();
      final combined = [..._channels, ...named];
      final unique = <String, Map<String, String>>{};
      for (final channel in combined) {
        unique['${channel['url']}'] = channel;
      }
      final next = unique.values.take(10000).toList();
      await prefs.setString(_storageKey, jsonEncode(next));
      if (!mounted) return;
      setState(() {
        _channels = next;
        _group = 'Tous';
        _error = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${parsed.length} chaînes importées depuis ${file.name}.')));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))));
    }
  }

  Future<void> _clearPlaylist() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Effacer les chaînes ?'),
        content: const Text('Toutes les chaînes importées sur cet appareil seront supprimées.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Effacer')),
        ],
      ),
    );
    if (confirmed != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    if (mounted) setState(() { _channels = []; _group = 'Tous'; });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groups = <String>{'Tous', ..._channels.map((item) => item['group'] ?? '').where((value) => value.isNotEmpty)}.toList()
      ..sort((a, b) => a == 'Tous' ? -1 : b == 'Tous' ? 1 : a.compareTo(b));
    final query = _search.text.trim().toLowerCase();
    final filtered = _channels.where((channel) {
      final matchesGroup = _group == 'Tous' || channel['group'] == _group;
      final matchesQuery = query.isEmpty ||
        (channel['title'] ?? '').toLowerCase().contains(query) ||
        (channel['group'] ?? '').toLowerCase().contains(query);
      return matchesGroup && matchesQuery;
    }).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Playlists IPTV'),
        actions: [
          IconButton(tooltip: 'Importer une playlist M3U', onPressed: _importPlaylist, icon: const Icon(Icons.playlist_add_rounded)),
          if (_channels.isNotEmpty) IconButton(tooltip: 'Effacer les chaînes', onPressed: _clearPlaylist, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: _loading
        ? const Center(child: CircularProgressIndicator(color: _red))
        : Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(children: [
                Expanded(child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Rechercher une chaîne…',
                    filled: true,
                    fillColor: _surface,
                    border: OutlineInputBorder(borderSide: BorderSide.none),
                  ),
                )),
                const SizedBox(width: 10),
                IconButton.filled(onPressed: _importPlaylist, tooltip: 'Importer M3U', icon: const Icon(Icons.add)),
              ]),
            ),
            if (_channels.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(children: [
                  Expanded(child: Text('${_channels.length} chaînes enregistrées sur cet appareil', style: const TextStyle(color: _muted, fontSize: 12))),
                  DropdownButton<String>(
                    value: groups.contains(_group) ? _group : 'Tous',
                    items: groups.map((group) => DropdownMenuItem(value: group, child: Text(group, overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (value) => setState(() => _group = value ?? 'Tous'),
                  ),
                ]),
              ),
            Expanded(
              child: _channels.isEmpty
                ? Center(child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.live_tv_outlined, size: 56, color: _red),
                      const SizedBox(height: 14),
                      const Text('Aucune playlist importée', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      const Text('Importez un fichier .m3u ou .m3u8 depuis votre appareil. Les chaînes seront conservées localement.', textAlign: TextAlign.center, style: TextStyle(color: _muted, height: 1.5)),
                      const SizedBox(height: 16),
                      FilledButton.icon(onPressed: _importPlaylist, icon: const Icon(Icons.upload_file), label: const Text('Importer une playlist')),
                    ]),
                  ))
                : filtered.isEmpty
                  ? const Center(child: Text('Aucune chaîne ne correspond à votre recherche.', style: TextStyle(color: _muted)))
                  : FocusTraversalGroup(
                      policy: OrderedTraversalPolicy(),
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.white12),
                        itemBuilder: (context, index) {
                          final channel = filtered[index];
                          final logo = channel['logo'] ?? '';
                          return ListTile(
                            autofocus: index == 0,
                            leading: SizedBox(
                              width: 52, height: 42,
                              child: logo.startsWith('https://')
                                ? CachedNetworkImage(imageUrl: logo, fit: BoxFit.contain, errorWidget: (_, __, ___) => const Icon(Icons.live_tv))
                                : const Icon(Icons.live_tv, color: _red, size: 30),
                            ),
                            title: Text(channel['title'] ?? 'Chaîne', maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text([
                              if ((channel['group'] ?? '').isNotEmpty) channel['group']!,
                              if ((channel['playlist'] ?? '').isNotEmpty) channel['playlist']!,
                            ].join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis),
                            trailing: const Icon(Icons.play_circle_outline_rounded, color: _red),
                            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                              builder: (_) => _DirectSourcePlayerPage(url: channel['url']!, title: channel['title'] ?? 'Chaîne IPTV'),
                            )),
                          );
                        },
                      ),
                    ),
            ),
          ]),
    );
  }
}

), '');
  final suffix = profileKey == null ? '' : '/${Uri.encodeComponent(profileKey)}';
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.openUrl(method, Uri.parse('$base/api/app/profiles$suffix'));
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set('X-Installation-Id', await _getInstallationId());
    request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    if (data != null) {
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(data));
    }
    final response = await request.close().timeout(const Duration(seconds: 20));
    final decoded = jsonDecode(await response.transform(utf8.decoder).join());
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(decoded is Map ? decoded['error'] ?? 'Gestion des profils impossible.' : 'Gestion des profils impossible.');
    }
    return decoded is Map ? Map<String, dynamic>.from(decoded) : <String, dynamic>{};
  } finally {
    client.close(force: true);
  }
}

Future<Map<String, dynamic>> _favoriteRequest(String method, {Map<String, dynamic>? data, String? itemId, String? type}) async {
  if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) throw Exception('Configuration de l’API Ultimate Stream absente.');
  final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
  final uri = Uri.parse('$base/api/app/favorites').replace(queryParameters: method == 'DELETE' ? {'itemId': itemId ?? '', 'type': type ?? ''} : null);
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.openUrl(method, uri);
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    if (data != null) { request.headers.contentType = ContentType.json; request.write(jsonEncode(data)); }
    final response = await request.close().timeout(const Duration(seconds: 20));
    final decoded = jsonDecode(await response.transform(utf8.decoder).join());
    if (response.statusCode < 200 || response.statusCode >= 300) throw Exception(decoded is Map ? decoded['error'] ?? 'Erreur des favoris.' : 'Erreur des favoris.');
    if (decoded is! Map) return <String, dynamic>{};
    return Map<String, dynamic>.from(decoded);
  } finally { client.close(force: true); }
}

Future<List<Map<String, dynamic>>> _loadFavorites() async {
  final response = await _favoriteRequest('GET');
  final raw = response['items'];
  return raw is List ? raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList() : <Map<String, dynamic>>[];
}

Future<Map<String, dynamic>> _fetchAppJson(String path) async {
  if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) {
    throw Exception("L’API Ultimate Stream n’est pas configurée.");
  }
  final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.getUrl(Uri.parse('$base$path'));
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    final response = await request.close().timeout(const Duration(seconds: 20));
    final body = await response.transform(utf8.decoder).join();
    final decoded = jsonDecode(body);
    if (response.statusCode != 200) {
      throw Exception(decoded is Map ? decoded['error'] ?? 'Erreur de service.' : 'Erreur de service.');
    }
    if (decoded is! Map) throw Exception('Réponse du service invalide.');
    return Map<String, dynamic>.from(decoded);
  } finally {
    client.close(force: true);
  }
}


class _AddonsSettingsDialog extends StatefulWidget {
  const _AddonsSettingsDialog();
  @override
  State<_AddonsSettingsDialog> createState() => _AddonsSettingsDialogState();
}

class _AddonsSettingsDialogState extends State<_AddonsSettingsDialog> {
  late Future<Map<String, dynamic>> _future = _fetchAppJson('/api/app/sources');
  final Set<String> _busy = {};

  Future<void> _toggle(String sourceId, bool enabled) async {
    setState(() => _busy.add(sourceId));
    try {
      final result = await _postAppJson('/api/app/sources/preferences', {
        'sourceId': sourceId, 'enabled': enabled,
      });
      if (result['enabled'] == enabled) {
        setState(() => _future = _fetchAppJson('/api/app/sources'));
      }
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _busy.remove(sourceId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _surface,
      title: const Text('Paramètres · Add-ons'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 460,
            child: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator(color: _red)));
            }
            if (snapshot.hasError) return Text('Impossible de charger les add-ons : ${snapshot.error}');
            final raw = snapshot.data?['sources'];
            final sources = raw is List ? raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : <Map<String, dynamic>>[];
            if (sources.isEmpty) {
              return const Text('Aucun add-on installé pour le moment. Les extensions autorisées seront ajoutées depuis le panneau d’administration, puis apparaîtront ici.');
            }
            return SizedBox(
              height: 360,
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: sources.length,
                separatorBuilder: (_, __) => const Divider(color: Colors.white12),
                itemBuilder: (context, index) {
                  final source = sources[index];
                  final id = (source['sourceId'] ?? '').toString();
                  final enabled = source['enabled'] == true;
                  return SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text((source['name'] ?? id).toString()),
                    subtitle: Text('Version ${source['version'] ?? '—'} · ${source['status'] ?? 'installé'}'),
                    value: enabled,
                    activeThumbColor: _red,
                    onChanged: _busy.contains(id) ? null : (value) => _toggle(id, value),
                  );
                },
              ),
            );
            },
          ),
          ),
          const SizedBox(height: 12),
          const Text('This product uses the TMDB API but is not endorsed or certified by TMDB.', style: TextStyle(color: _muted, fontSize: 11)),
        ],
      ),
      actions: [
        TextButton(onPressed: () => setState(() => _future = _fetchAppJson('/api/app/sources')), child: const Text('Actualiser')),
        FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer')),
      ],
    );
  }
}

Future<Map<String, dynamic>> _postAppJson(String path, Map<String, dynamic> data) async {
  if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) throw Exception('Configuration de l’API absente.');
  final base = _apiBaseUrl.endsWith('/') ? _apiBaseUrl.substring(0, _apiBaseUrl.length - 1) : _apiBaseUrl;
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.postUrl(Uri.parse('$base$path'));
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.contentType = ContentType.json;
    request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    request.write(jsonEncode(data));
    final response = await request.close().timeout(const Duration(seconds: 20));
    final decoded = jsonDecode(await response.transform(utf8.decoder).join());
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(decoded is Map ? decoded['error'] ?? 'Enregistrement impossible.' : 'Enregistrement impossible.');
    }
    return decoded is Map ? Map<String, dynamic>.from(decoded) : <String, dynamic>{};
  } finally { client.close(force: true); }
}

void _openDetailsPage(BuildContext context, Map<String, dynamic> item) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _UnifiedDetailsSheet(item: item)));
}

class _UnifiedDetailsSheet extends StatefulWidget {
  const _UnifiedDetailsSheet({required this.item});
  final Map<String, dynamic> item;
  @override
  State<_UnifiedDetailsSheet> createState() => _UnifiedDetailsSheetState();
}

class _UnifiedDetailsSheetState extends State<_UnifiedDetailsSheet> {
  late Future<Map<String, dynamic>> _future;
  bool _starting = false;
  bool _savingFavorite = false;
  final Map<int, Future<List<Map<String, dynamic>>>> _episodeFutures = {};

  Future<void> _saveToList(Map<String, dynamic> details) async {
    if (_savingFavorite) return;
    final rawId = details['tmdbId'] ?? widget.item['tmdbId'] ?? details['id'] ?? widget.item['id'];
    final itemId = rawId is num ? rawId.toInt().toString() : int.tryParse(rawId?.toString() ?? '')?.toString();
    final type = (widget.item['mediaType'] ?? details['mediaType']) == 'movie' || widget.item['type'] == 'movie' ? 'movie' : 'show';
    if (itemId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Identifiant du titre indisponible : impossible de l’ajouter à Ma liste.')));
      return;
    }
    setState(() => _savingFavorite = true);
    try {
      await _favoriteRequest('POST', data: {
        'itemId': itemId,
        'type': type,
        'title': (details['title'] ?? widget.item['title'] ?? 'Sans titre').toString(),
        'summary': (details['overview'] ?? details['summary'] ?? widget.item['summary'] ?? '').toString(),
        'year': (details['year'] ?? widget.item['year'] ?? '').toString(),
        'posterUrl': (details['posterUrl'] ?? widget.item['posterUrl'] ?? '').toString(),
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ajouté à Ma liste.')));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ajout impossible : $error')));
    } finally {
      if (mounted) setState(() => _savingFavorite = false);
    }
  }
  @override
  void initState() {
    super.initState();
    final id = widget.item['tmdbId'];
    final type = widget.item['mediaType'] == 'movie' ? 'movie' : 'tv';
    _future = id is num
        ? _fetchAppJson('/api/app/metadata/details?id=$id&type=$type')
        : Future.value(widget.item);
  }

  Future<List<Map<String, dynamic>>> _loadSeasonEpisodes(int seasonNumber) async {
    final id = widget.item['tmdbId'];
    if (id is! num) return [];
    final data = await _fetchAppJson('/api/app/metadata/season?id=$id&season=$seasonNumber');
    final raw = data['episodes'];
    return raw is List ? raw.whereType<Map>().map((episode) => Map<String, dynamic>.from(episode)).toList() : <Map<String, dynamic>>[];
  }

  Future<void> _play({int? seasonNumber, int? episodeNumber, String? episodeTitle}) async {
    setState(() => _starting = true);
    try {
      final tmdbId = widget.item['tmdbId'];
      if (tmdbId is! num) throw Exception('Identifiant TMDB indisponible pour ce titre.');
      final mediaType = widget.item['mediaType'] == 'movie' ? 'movie' : 'series';
      final episodeQuery = seasonNumber != null && episodeNumber != null
          ? '&season=$seasonNumber&episode=$episodeNumber'
          : '';
      final data = await _fetchAppJson('/api/app/source-playback-options?tmdbId=${tmdbId.toInt()}&type=$mediaType$episodeQuery');
      final raw = data['options'];
      final options = raw is List
          ? raw.whereType<Map>().map((entry) => Map<String, dynamic>.from(entry)).toList()
          : <Map<String, dynamic>>[];
      if (!mounted) return;
      if (options.isEmpty) {
        throw Exception('Aucun flux autorisé trouvé dans les add-ons activés.');
      }
      Map<String, dynamic>? selected;
      if (options.length == 1) {
        selected = options.first;
      } else {
        selected = await showDialog<Map<String, dynamic>>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: _surface,
            title: const Text('Choisir une source vidéo'),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final option in options)
                    ListTile(
                      leading: const Icon(Icons.play_circle_outline, color: _red),
                      title: Text((option['sourceName'] ?? 'Add-on').toString()),
                      subtitle: Text([
                        (option['quality'] ?? '').toString(),
                        (option['language'] ?? '').toString(),
                        (option['format'] ?? '').toString().toUpperCase(),
                      ].where((value) => value.isNotEmpty).join(' · ').isEmpty
                          ? 'Flux vidéo disponible'
                          : [
                              (option['quality'] ?? '').toString(),
                              (option['language'] ?? '').toString(),
                              (option['format'] ?? '').toString().toUpperCase(),
                            ].where((value) => value.isNotEmpty).join(' · ')),
                      onTap: () => Navigator.pop(dialogContext, option),
                    ),
                ],
              ),
            ),
          ),
        );
      }
      if (selected == null || !mounted) return;
      Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(
        builder: (_) => _DirectSourcePlayerPage(
          url: (selected!['url'] ?? '').toString(),
          title: (episodeTitle ?? widget.item['title'] ?? 'Lecture').toString(),
        ),
      ));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lecture indisponible : $error')));
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final backdrop = (item['backdropUrl'] ?? item['posterUrl'] ?? '').toString();
    final isSeries = item['mediaType'] != 'movie' && item['type'] == 'show';
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snapshot) {
            final details = snapshot.data ?? item;
            final title = (details['title'] ?? item['title'] ?? '').toString();
            final overview = (details['overview'] ?? details['summary'] ?? item['summary'] ?? 'Aucun résumé disponible.').toString();
            final cast = details['cast'] is List ? details['cast'] as List : const [];
            final seasons = details['seasons'] is List ? details['seasons'] as List : const [];
            final width = MediaQuery.of(context).size.width;
            final wide = width >= 850;
            final heroHeight = wide ? 570.0 : 510.0;
            return ListView(
              padding: EdgeInsets.zero,
              children: [
                SizedBox(
                  height: heroHeight,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (backdrop.isNotEmpty)
                        CachedNetworkImage(
                          imageUrl: backdrop,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          errorWidget: (_, __, ___) => const ColoredBox(color: _surface),
                        )
                      else
                        const ColoredBox(color: _surface),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: .58),
                              Colors.black.withValues(alpha: .12),
                              _background.withValues(alpha: .92),
                              _background,
                            ],
                            stops: const [0, .30, .78, 1],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        left: 12,
                        right: 12,
                        child: Row(
                          children: [
                            Material(
                              color: Colors.black.withValues(alpha: .48),
                              shape: const CircleBorder(),
                              child: IconButton(
                                tooltip: 'Retour',
                                onPressed: () => Navigator.of(context).maybePop(),
                                icon: const Icon(Icons.arrow_back_rounded),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text('ULTIMATE STREAM', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.8, fontSize: 13)),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1180),
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(wide ? 42 : 22, 20, wide ? 42 : 22, 28),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.circular(4)),
                                    child: Text(isSeries ? 'SÉRIE' : 'FILM', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    title,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: wide ? 48 : 34, height: 1.04, fontWeight: FontWeight.w900, letterSpacing: -.6, shadows: const [Shadow(color: Colors.black87, blurRadius: 18)]),
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 9,
                                    runSpacing: 8,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      if ((details['year'] ?? item['year'] ?? '').toString().isNotEmpty)
                                        _detailMeta(Icons.calendar_today_outlined, (details['year'] ?? item['year']).toString()),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  ConstrainedBox(
                                    constraints: BoxConstraints(maxWidth: wide ? 680 : 560),
                                    child: Text(overview, maxLines: wide ? 4 : 3, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white.withValues(alpha: .92), fontSize: wide ? 15 : 14, height: 1.55)),
                                  ),
                                  const SizedBox(height: 22),
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 10,
                                    children: [
                                      FilledButton.icon(
                                        style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 15), textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                                        onPressed: _starting ? null : _play,
                                        icon: _starting ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.play_arrow_rounded, size: 25),
                                        label: Text(_starting ? 'Recherche d’une source…' : 'Lecture'),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: _savingFavorite ? null : () => _saveToList(details),
                                        icon: _savingFavorite
                                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                                            : const Icon(Icons.bookmark_add_outlined),
                                        label: Text(_savingFavorite ? 'Ajout…' : 'Ma liste'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.white,
                                          side: const BorderSide(color: Colors.white54),
                                          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (snapshot.connectionState == ConnectionState.waiting) ...[
                                    const SizedBox(height: 16),
                                    const LinearProgressIndicator(color: _red),
                                  ],
                                  if (snapshot.hasError)
                                    Padding(padding: const EdgeInsets.only(top: 10), child: Text('Certaines informations ne sont pas disponibles pour le moment.', style: TextStyle(color: Colors.white.withValues(alpha: .7), fontSize: 12))),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(wide ? 42 : 20, 8, wide ? 42 : 20, 42),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (cast.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            const Text('Distribution', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 9,
                              runSpacing: 9,
                              children: [
                                for (final person in cast.take(12))
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                                    decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white.withValues(alpha: .06))),
                                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                                      Text((person['name'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
                                      if ((person['character'] ?? '').toString().isNotEmpty)
                                        Text((person['character'] ?? '').toString(), style: const TextStyle(color: _muted, fontSize: 12)),
                                    ]),
                                  ),
                              ],
                            ),
                          ],
                          if (seasons.isNotEmpty) ...[
                            const SizedBox(height: 30),
                            const Text('Épisodes et saisons', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 10),
                            for (final season in seasons)
                              Builder(builder: (context) {
                                final seasonNumber = (season['seasonNumber'] as num?)?.toInt() ?? 0;
                                final future = _episodeFutures[seasonNumber];
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(10)),
                                  child: ExpansionTile(
                                    shape: const RoundedRectangleBorder(),
                                    collapsedShape: const RoundedRectangleBorder(),
                                    title: Text((season['name'] ?? 'Saison').toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
                                    subtitle: Text('${season['episodeCount'] ?? 0} épisodes', style: const TextStyle(color: _muted)),
                                    onExpansionChanged: (expanded) {
                                      if (expanded && !_episodeFutures.containsKey(seasonNumber)) {
                                        setState(() => _episodeFutures[seasonNumber] = _loadSeasonEpisodes(seasonNumber));
                                      }
                                    },
                                    children: [
                                      if (future == null)
                                        const ListTile(title: Text('Ouvrez cette saison pour charger les épisodes.'))
                                      else
                                        FutureBuilder<List<Map<String, dynamic>>>(
                                          future: future,
                                          builder: (context, episodeSnapshot) {
                                            if (episodeSnapshot.connectionState != ConnectionState.done) return const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator(color: _red)));
                                            final episodes = episodeSnapshot.data ?? [];
                                            if (episodes.isEmpty) return const ListTile(title: Text('Aucun épisode disponible.'));
                                            return Column(children: [
                                              for (final episode in episodes)
                                                ListTile(
                                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                                                  leading: ClipRRect(
                                                    borderRadius: BorderRadius.circular(6),
                                                    child: episode['stillUrl'] == null
                                                        ? Container(width: 104, height: 60, color: _background, child: const Icon(Icons.play_circle_outline))
                                                        : CachedNetworkImage(imageUrl: episode['stillUrl'].toString(), width: 104, height: 60, fit: BoxFit.cover),
                                                  ),
                                                  title: Text('${episode['episodeNumber'] ?? ''}. ${episode['title'] ?? 'Épisode'}', style: const TextStyle(fontWeight: FontWeight.w700)),
                                                  subtitle: Text((episode['overview'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted)),
                                                  trailing: IconButton(icon: const Icon(Icons.play_circle_fill_rounded, color: _red, size: 30), onPressed: () => _play(seasonNumber: seasonNumber, episodeNumber: (episode['episodeNumber'] as num?)?.toInt(), episodeTitle: (episode['title'] ?? 'Épisode').toString())),
                                                ),
                                            ]);
                                          },
                                        ),
                                    ],
                                  ),
                                );
                              }),
                          ],
                          if (cast.isEmpty && seasons.isEmpty)
                            const Text('Les informations complémentaires ne sont pas disponibles.', style: TextStyle(color: _muted)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _detailMeta(IconData icon, String label) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 15, color: Colors.white70),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
    ]);
  }

}

class _DirectSourcePlayerPage extends StatefulWidget {
  const _DirectSourcePlayerPage({required this.url, required this.title});
  final String url;
  final String title;

  @override
  State<_DirectSourcePlayerPage> createState() => _DirectSourcePlayerPageState();
}

class _DirectSourcePlayerPageState extends State<_DirectSourcePlayerPage> {
  late final Player _player = Player(
    configuration: const PlayerConfiguration(
      bufferSize: 64 * 1024 * 1024,
      protocolWhitelist: [
        'http', 'https', 'tcp', 'tls', 'crypto',
        'rtmp', 'rtmps', 'rtsp', 'udp', 'rtp', 'srt', 'rist',
      ],
    ),
  );
  late final VideoController _controller = VideoController(_player);
  String? _error;
  bool _opening = true;
  bool _controlsVisible = true;
  double _speed = 1.0;
  int _attempt = 0;
  Timer? _hideControlsTimer;
  bool _isSeekingPlayback = false;
  Duration _pendingSeekPosition = Duration.zero;

  @override
  void initState() {
    super.initState();
    _enterFullscreen();
    _openSource();
  }

  Future<void> _enterFullscreen() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  Future<void> _restoreSystemUi() async {
    _hideControlsTimer?.cancel();
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  String _streamTypeLabel() {
    final uri = Uri.tryParse(widget.url);
    final path = (uri?.path ?? '').toLowerCase();
    final extension = path.contains('.') ? path.split('.').last : '';
    const labels = <String, String>{
      'm3u8': 'HLS / M3U8', 'm3u': 'Playlist M3U', 'ts': 'MPEG-TS',
      'mpd': 'MPEG-DASH', 'mp4': 'MP4', 'm4v': 'M4V',
      'mkv': 'Matroska', 'mov': 'QuickTime', 'webm': 'WebM',
      'flv': 'FLV', 'avi': 'AVI', 'mp3': 'Audio MP3',
      'aac': 'Audio AAC', 'm4a': 'Audio M4A', 'ogg': 'Audio OGG',
      'opus': 'Audio Opus',
    };
    if (labels.containsKey(extension)) return labels[extension]!;
    switch (uri?.scheme.toLowerCase()) {
      case 'rtmp':
      case 'rtmps': return 'RTMP';
      case 'rtsp': return 'RTSP';
      case 'udp':
      case 'rtp': return 'Transport UDP/RTP';
      case 'srt': return 'SRT';
      case 'rist': return 'RIST';
      default: return 'Flux réseau automatique';
    }
  }

  bool _isSupportedNetworkUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null || !uri.hasAuthority || uri.host.isEmpty) return false;
    return const {
      'http', 'https', 'rtmp', 'rtmps', 'rtsp', 'udp', 'rtp', 'srt', 'rist',
    }.contains(uri.scheme.toLowerCase());
  }

  Future<void> _openSource() async {
    if (!_isSupportedNetworkUrl(widget.url)) {
      if (mounted) {
        setState(() {
          _opening = false;
          _error = 'Adresse de flux invalide ou protocole réseau non pris en charge.';
          _controlsVisible = true;
        });
      }
      return;
    }
    final attempt = ++_attempt;
    if (mounted) setState(() { _opening = true; _error = null; _controlsVisible = true; });
    try {
      // Stop the previous session before retrying or switching the source.
      await _player.stop();
      if (!mounted || attempt != _attempt) return;
      await _player.open(Media(widget.url.trim())).timeout(
        const Duration(seconds: 35),
        onTimeout: () => throw TimeoutException('Le flux ne répond pas après 35 secondes.'),
      );
      if (mounted && attempt == _attempt) {
        setState(() => _opening = false);
        _scheduleControlsHide();
      }
    } catch (error) {
      if (attempt == _attempt) {
        try {
          await _player.stop();
        } catch (_) {
          // Keep the original playback error for the user.
        }
      }
      if (mounted && attempt == _attempt) {
        final message = error is TimeoutException
            ? 'Le flux ne répond pas après 35 secondes. Vérifie la source ou réessaie.'
            : error.toString();
        setState(() { _opening = false; _error = message; _controlsVisible = true; });
      }
    }
  }

  String _formatPlaybackTime(Duration value) {
    final totalSeconds = value.inSeconds < 0 ? 0 : value.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$mm:$ss' : '$mm:$ss';
  }

  void _beginPlaybackSeek(double value) {
    _hideControlsTimer?.cancel();
    setState(() {
      _isSeekingPlayback = true;
      _pendingSeekPosition = Duration(milliseconds: value.round());
      _controlsVisible = true;
    });
  }

  void _updatePlaybackSeek(double value) {
    setState(() {
      _pendingSeekPosition = Duration(milliseconds: value.round());
    });
  }

  Future<void> _finishPlaybackSeek(double value) async {
    final target = Duration(milliseconds: value.round());
    setState(() {
      _pendingSeekPosition = target;
      _isSeekingPlayback = false;
    });
    try {
      await _player.seek(target);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cette source ne permet pas de déplacer la lecture.')),
        );
      }
    }
    _scheduleControlsHide();
  }

  Widget _playbackTimeline() {
    return StreamBuilder<Duration>(
      stream: _player.stream.duration,
      initialData: _player.state.duration,
      builder: (context, durationSnapshot) {
        final duration = durationSnapshot.data ?? Duration.zero;
        if (duration <= Duration.zero) return const SizedBox.shrink();
        return StreamBuilder<Duration>(
          stream: _player.stream.position,
          initialData: _player.state.position,
          builder: (context, positionSnapshot) {
            final livePosition = positionSnapshot.data ?? Duration.zero;
            final position = _isSeekingPlayback ? _pendingSeekPosition : livePosition;
            final maxMs = duration.inMilliseconds.toDouble();
            final value = position.inMilliseconds.toDouble().clamp(0.0, maxMs);
            return Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: _red,
                      inactiveTrackColor: Colors.white30,
                      thumbColor: _red,
                      overlayColor: _red.withValues(alpha: 0.18),
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                    ),
                    child: Slider(
                      min: 0,
                      max: maxMs,
                      value: value,
                      onChangeStart: _beginPlaybackSeek,
                      onChanged: _updatePlaybackSeek,
                      onChangeEnd: _finishPlaybackSeek,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_formatPlaybackTime(position),
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                      Text(_formatPlaybackTime(duration),
                        style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _scheduleControlsHide() {
    _hideControlsTimer?.cancel();
    if (!_controlsVisible || _opening || _error != null) return;
    _hideControlsTimer = Timer(Duration(seconds: _playerControlsHideDelaySeconds.value), () {
      if (mounted && _player.state.playing) setState(() => _controlsVisible = false);
    });
  }

  void _showControls() {
    if (!_controlsVisible) {
      setState(() => _controlsVisible = true);
    }
    _scheduleControlsHide();
  }

  Future<void> _togglePlayback() async {
    if (_player.state.playing) {
      await _player.pause();
      _hideControlsTimer?.cancel();
      if (mounted) setState(() => _controlsVisible = true);
    } else {
      await _player.play();
      _showControls();
    }
  }

  Future<void> _chooseSpeed() async {
    const speeds = <double>[0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0];
    final selected = await showModalBottomSheet<double>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(padding: EdgeInsets.all(18), child: Text('Vitesse de lecture', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          for (final speed in speeds)
            ListTile(
              leading: Icon(speed == _speed ? Icons.check_circle : Icons.speed, color: speed == _speed ? _red : Colors.white70),
              title: Text(speed == 1.0 ? 'Normale' : '$speed×'),
              onTap: () => Navigator.pop(context, speed),
            ),
        ],
      )),
    );
    if (selected == null || !mounted) return;
    await _player.setRate(selected);
    if (mounted) setState(() => _speed = selected);
    _showControls();
  }

  String _trackLabel(dynamic track, String fallback) {
    final title = (track.title ?? '').toString().trim();
    final language = (track.language ?? '').toString().trim();
    if (title.isNotEmpty) return title;
    if (language.isNotEmpty) return language.toUpperCase();
    if (track.id == 'auto') return fallback;
    if (track.id == 'no') return 'Désactivé';
    return 'Piste ${track.id}';
  }

  Future<void> _chooseAudioTrack() async {
    final tracks = _player.state.tracks.audio;
    if (!mounted) return;
    if (tracks.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aucune autre langue audio proposée par cette source.')));
      _showControls();
      return;
    }
    final selected = await showModalBottomSheet<AudioTrack>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(padding: EdgeInsets.all(18), child: Text('Langue audio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          for (final track in tracks)
            ListTile(
              leading: const Icon(Icons.volume_up_rounded),
              title: Text(_trackLabel(track, 'Automatique')),
              onTap: () => Navigator.pop(context, track),
            ),
        ],
      )),
    );
    if (selected != null) await _player.setAudioTrack(selected);
    _showControls();
  }

  Future<void> _chooseSubtitleTrack() async {
    final tracks = _player.state.tracks.subtitle.toList();
    if (!tracks.any((track) => track.id == 'no')) tracks.insert(0, SubtitleTrack.no());
    if (!mounted) return;
    final selected = await showModalBottomSheet<SubtitleTrack>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(padding: EdgeInsets.all(18), child: Text('Sous-titres', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          for (final track in tracks)
            ListTile(
              leading: Icon(track.id == 'no' ? Icons.closed_caption_disabled : Icons.closed_caption, color: track.id == 'no' ? Colors.white70 : _red),
              title: Text(track.id == 'no' ? 'Désactivés' : _trackLabel(track, 'Automatique')),
              trailing: _player.state.track.subtitle.id == track.id ? const Icon(Icons.check_circle, color: _red) : null,
              onTap: () => Navigator.pop(context, track),
            ),
        ],
      )),
    );
    if (selected != null) await _player.setSubtitleTrack(selected);
    _showControls();
  }

  @override
  void dispose() {
    _attempt++;
    _hideControlsTimer?.cancel();
    _player.dispose();
    _restoreSystemUi();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLive = RegExp(r'\\b(live|direct)\\b', caseSensitive: false).hasMatch(widget.title);
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _showControls,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Video(
              controller: _controller,
              controls: (state) => const SizedBox.shrink(),
            ),
            if (_opening)
              const ColoredBox(
                color: Color(0x88000000),
                child: Center(child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(width: 40, height: 40, child: CircularProgressIndicator(color: _red, strokeWidth: 3)),
                    SizedBox(height: 14),
                    Text('Connexion au flux…', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                  ],
                )),
              ),
            if (_error != null)
              ColoredBox(
                color: const Color(0xDD000000),
                child: Center(child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.wifi_off_rounded, color: _red, size: 46),
                    const SizedBox(height: 12),
                    const Text('Lecture indisponible', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 18),
                    FilledButton.icon(onPressed: _openSource, icon: const Icon(Icons.refresh_rounded), label: const Text('Réessayer')),
                  ]),
                )),
              ),
            if (_controlsVisible && _error == null)
              DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xB8000000), Colors.transparent, Colors.transparent, Color(0xD9000000)], stops: [0, 0.28, 0.58, 1]),
                ),
                child: SafeArea(child: Column(children: [
                  Row(children: [
                    IconButton(
                      tooltip: 'Retour',
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800))),
                    if (isLive)
                      Container(margin: const EdgeInsets.only(right: 14), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.circular(5)), child: const Text('● LIVE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900))),
                    if (!isLive)
                      Padding(padding: const EdgeInsets.only(right: 14), child: Text(_streamTypeLabel(), style: const TextStyle(color: Colors.white70, fontSize: 11))),
                  ]),
                  const Spacer(),
                  Center(
                    child: StreamBuilder<bool>(
                      stream: _player.stream.playing,
                      initialData: _player.state.playing,
                      builder: (context, snapshot) => IconButton(
                        iconSize: 68,
                        onPressed: _togglePlayback,
                        icon: Icon(snapshot.data == true ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded, color: Colors.white),
                      ),
                    ),
                  ),
                  const Spacer(),
                  _playbackTimeline(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _fullscreenAction(Icons.audiotrack_rounded, 'Audio', _chooseAudioTrack),
                        _fullscreenAction(Icons.closed_caption_rounded, 'Sous-titres', _chooseSubtitleTrack),
                        _fullscreenAction(Icons.speed_rounded, _speed == 1 ? 'Vitesse' : '$_speed×', _chooseSpeed),
                        _fullscreenAction(Icons.refresh_rounded, 'Recharger', _openSource),
                      ],
                    ),
                  ),
                ])),
              ),
            if (!_opening && _error == null)
              StreamBuilder<bool>(
                stream: _player.stream.buffering,
                initialData: false,
                builder: (context, snapshot) => snapshot.data == true
                    ? const Stack(
                        children: [
                          Align(
                            alignment: Alignment.topCenter,
                            child: LinearProgressIndicator(
                              minHeight: 3,
                              color: _red,
                              backgroundColor: Colors.white12,
                            ),
                          ),
                          Center(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Color(0xB8000000),
                                borderRadius: BorderRadius.all(Radius.circular(12)),
                              ),
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 19,
                                      height: 19,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: _red,
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'Reconnexion au flux…',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _fullscreenAction(IconData icon, String label, VoidCallback onPressed) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 19, color: Colors.white),
      label: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
      style: TextButton.styleFrom(backgroundColor: Colors.black45, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
    );
  }
}

class _WelcomeHero extends StatelessWidget {
  const _WelcomeHero();
  @override Widget build(BuildContext context) => Container(width: double.infinity, height: 340, margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF64151C), Color(0xFF211012), Color(0xFF090909)])),
    child: const Padding(padding: EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('ULTIMATE STREAM', style: TextStyle(color: _red, fontWeight: FontWeight.w900, letterSpacing: 2)), SizedBox(height: 12),
      Text('Tout votre divertissement.\nAu même endroit.', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, height: 1.05)),
      SizedBox(height: 12), Text('Films et séries de votre bibliothèque personnelle.', style: TextStyle(color: Colors.white70)),
    ])));
}

class _StreamingHero extends StatelessWidget {
  const _StreamingHero({
    required this.item,
    required this.imageUrl,
    required this.onDetails,
    required this.onExplore,
  });

  final Map<String, dynamic> item;
  final String? imageUrl;
  final VoidCallback onDetails;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 850;
    final heroHeight = wide ? 560.0 : 470.0;
    final posterUrl = (item['posterUrl'] ?? '').toString();
    final imageHeaders = posterUrl.isNotEmpty && imageUrl == posterUrl
        ? null
        : {'Authorization': 'Bearer $_apiKey'};
    final title = (item['title'] ?? 'À découvrir').toString();
    final summary = (item['summary'] ?? '').toString();
    final year = (item['year'] ?? '').toString();
    final type = (item['type'] ?? item['mediaType'] ?? '').toString();
    final metadata = [
      if (year.isNotEmpty) year,
      if (type == 'movie' || type == 'film') 'Film',
      if (type == 'show' || type == 'tv') 'Série',
    ];

    return SizedBox(
      height: heroHeight,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl != null)
            CachedNetworkImage(
              imageUrl: imageUrl!,
              httpHeaders: imageHeaders,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorWidget: (_, __, ___) =>
                  const ColoredBox(color: _surface),
            )
          else
            const ColoredBox(color: _surface),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x99000000),
                  Color(0x16000000),
                  Color(0xF5080808),
                ],
                stops: [0, 0.42, 1],
              ),
            ),
          ),
          Positioned(
            left: wide ? 56 : 22,
            right: wide ? 56 : 22,
            bottom: wide ? 54 : 30,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 4,
                        height: 16,
                        decoration: BoxDecoration(
                          color: _red,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 9),
                      const Text(
                        'ULTIMATE STREAM  •  À LA UNE',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: wide ? 46 : 32,
                      height: 1.02,
                      fontWeight: FontWeight.w900,
                      shadows: const [
                        Shadow(color: Colors.black, blurRadius: 16),
                      ],
                    ),
                  ),
                  if (metadata.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      metadata.join('  •  '),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  if (summary.isNotEmpty) ...[
                    const SizedBox(height: 9),
                    Text(
                      summary,
                      maxLines: wide ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        height: 1.4,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: onDetails,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Voir le titre'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 13,
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: onExplore,
                        icon: const Icon(Icons.grid_view_rounded),
                        label: const Text('Explorer'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white54),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 13,
                          ),
                        ),
                      ),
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

class _PosterRail extends StatelessWidget {
  const _PosterRail({
    required this.title,
    required this.items,
    required this.imageFor,
    required this.onTap,
  });

  final String title;
  final List<Map<String, dynamic>> items;
  final String? Function(Map<String, dynamic>) imageFor;
  final ValueChanged<Map<String, dynamic>> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text(
              title,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 205,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 11),
              itemBuilder: (context, index) {
                final item = items[index];
                final image = imageFor(item);
                final posterUrl = (item['posterUrl'] ?? '').toString();
                return SizedBox(
                  width: 128,
                  child: InkWell(
                    onTap: () => onTap(item),
                    borderRadius: BorderRadius.circular(7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(7),
                            child: SizedBox(
                              width: double.infinity,
                              child: image == null
                                  ? Container(
                                      color: _surface,
                                      child: const Icon(
                                        Icons.movie_outlined,
                                        color: _muted,
                                      ),
                                    )
                                  : CachedNetworkImage(
                                      imageUrl: image,
                                      httpHeaders: posterUrl.isNotEmpty
                                          ? null
                                          : {'Authorization': 'Bearer $_apiKey'},
                                      fit: BoxFit.cover,
                                      placeholder: (_, __) =>
                                          Container(color: _surface),
                                      errorWidget: (_, __, ___) =>
                                          Container(color: _surface),
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          (item['title'] ?? '').toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ExploreCard extends StatelessWidget {
  const _ExploreCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 292,
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Ink(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colors,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, size: 30, color: Colors.white),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key, required this.title, required this.subtitle, required this.icon, required this.message});
  final String title;
  final String subtitle;
  final IconData icon;
  final String message;
  @override State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  late Future<List<Map<String, dynamic>>> _favorites;
  @override void initState() { super.initState(); _favorites = _loadFavorites(); }
  Future<void> _refresh() async { final next = _loadFavorites(); setState(() => _favorites = next); await next; }
  @override Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _favorites, builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator(color: _red));
      }
      if (snapshot.hasError) {
        return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.cloud_off_outlined, size: 48, color: _red),
        const SizedBox(height: 12),
        Text(snapshot.error.toString().replaceFirst('Exception: ', ''), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Réessayer')),
        ]));
      }
      final items = snapshot.data ?? [];
      if (items.isEmpty) {
        return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(widget.icon, size: 58, color: _red),
        const SizedBox(height: 16),
        Text(widget.title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text('Votre liste est vide. Ajoutez un film ou une série depuis sa fiche.', style: TextStyle(color: _muted), textAlign: TextAlign.center),
        ]));
      }
      return RefreshIndicator(color: _red, onRefresh: _refresh, child: ListView.separated(
        padding: const EdgeInsets.all(16), itemCount: items.length,
        separatorBuilder: (_, __) => const Divider(color: Color(0xFF303030)),
        itemBuilder: (context, index) {
          final item = items[index];
          return ListTile(
            leading: SizedBox(width: 54, height: 76, child: (item['poster_url'] ?? '').toString().isEmpty
              ? const Icon(Icons.bookmark, color: _red)
              : CachedNetworkImage(
                  imageUrl: (item['poster_url'] ?? '').toString(), fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => const Icon(Icons.bookmark, color: _red),
                )),
            title: Text((item['title'] ?? 'Sans titre').toString()),
            subtitle: Text((item['year'] ?? '').toString()),
            trailing: IconButton(
              tooltip: 'Retirer de Ma liste',
              icon: const Icon(Icons.bookmark_remove_outlined),
              onPressed: () async {
                try {
                  await _favoriteRequest('DELETE', itemId: (item['item_id'] ?? '').toString(), type: (item['item_type'] ?? '').toString());
                  await _refresh();
                } catch (error) {
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
                }
              },
            ),
            onTap: () => _openDetailsPage(context, {
              'id': item['item_id'],
              'tmdbId': int.tryParse((item['item_id'] ?? '').toString()),
              'mediaType': item['item_type'] == 'movie' ? 'movie' : 'tv',
              'type': item['item_type'],
              'title': item['title'],
              'year': item['year'],
              'summary': item['summary'],
              'posterUrl': item['poster_url'],
            }),
          );
        },
      ));
    });
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'U',
          style: TextStyle(
            color: _red,
            fontSize: 32,
            fontWeight: FontWeight.w900,
            height: 1,
          ),
        ),
        if (!compact) ...[
          const SizedBox(width: 7),
          const Text(
            'ULTIMATE STREAM',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.7,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }
}


class SportsPage extends StatefulWidget {
  const SportsPage({super.key});
  @override
  State<SportsPage> createState() => _SportsPageState();
}

class _SportsPageState extends State<SportsPage> {
  int _section = 0;
  String _genre = '';
  late Future<Map<String, dynamic>> _catalog;

  static const _sections = ['En direct', 'Résumés', 'Découvrir'];
  static const _sports = [
    'Football', 'Cricket', 'Basketball', 'Motorsport', 'Moto', 'Esports', 'Tennis', 'Baseball',
    'Hockey', 'Rugby', 'American Football', 'MMA', 'Golf', 'Darts',
    'Premier League', 'Championship', 'Serie A', 'LaLiga', 'Bundesliga',
    'Ligue 1', 'FA Cup', 'Champions League', 'Europa League',
    'UEFA Nations League', 'DFB Cup',
  ];

  @override
  void initState() {
    super.initState();
    _catalog = _loadCatalog();
  }

  Future<Map<String, dynamic>> _loadCatalog() {
    final query = <String, String>{'section': ['live', 'highlights', 'discover'][_section]};
    if (_genre.isNotEmpty) query['genre'] = _genre;
    final path = Uri(path: '/api/app/sports/catalog', queryParameters: query).toString();
    return _fetchAppJson(path);
  }

  void _selectSection(int index) {
    setState(() {
      _section = index;
      _genre = '';
      _catalog = _loadCatalog();
    });
  }

  Future<void> _filterGenre(String genre) async {
    setState(() {
      _genre = _genre == genre ? '' : genre;
      _catalog = _loadCatalog();
    });
  }

  Future<void> _openSportsItem(Map<String, dynamic> item) async {
    try {
      final sourceId = (item['sourceId'] ?? '').toString();
      final itemId = (item['sourceItemId'] ?? '').toString();
      final mediaType = (item['mediaType'] ?? '').toString();
      final query = Uri(queryParameters: {'sourceId': sourceId, 'itemId': itemId, 'type': mediaType}).query;
      final result = await _fetchAppJson('/api/app/sports/streams?$query');
      final raw = result['streams'];
      final streams = raw is List ? raw.whereType<Map>().map((entry) => Map<String, dynamic>.from(entry)).toList() : <Map<String, dynamic>>[];
      if (!mounted) return;
      if (streams.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aucun flux HTTPS direct disponible pour cet événement.')));
        return;
      }
      Map<String, dynamic>? selected = streams.first;
      if (streams.length > 1) {
        selected = await showModalBottomSheet<Map<String, dynamic>>(
          context: context,
          backgroundColor: _surface,
          builder: (context) => SafeArea(child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(padding: EdgeInsets.all(18), child: Text('Choisir une source', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
              for (final stream in streams)
                ListTile(
                  leading: const Icon(Icons.play_circle_outline, color: _red),
                  title: Text((stream['title'] ?? 'Flux vidéo').toString()),
                  subtitle: Text([stream['quality'], stream['language']].where((value) => value != null && value.toString().isNotEmpty).join(' · ')),
                  onTap: () => Navigator.pop(context, stream),
                ),
            ],
          )),
        );
      }
      if (selected == null || !mounted) return;
      final mediaUrl = (selected['url'] ?? '').toString();
      if (!mediaUrl.startsWith('https://')) throw Exception('URL vidéo HTTPS invalide.');
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _DirectSourcePlayerPage(
        url: mediaUrl,
        title: (item['title'] ?? 'Ultimate Sports').toString(),
      )));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lecture indisponible : $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return RefreshIndicator(
      color: _red,
      onRefresh: () async => setState(() => _catalog = _loadCatalog()),
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('sports-page'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(compact ? 16 : 34, 24, compact ? 16 : 34, 36),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(compact ? 20 : 30),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(colors: [Color(0xFF351014), Color(0xFF171717), Color(0xFF101820)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(children: [Icon(Icons.sports_soccer_rounded, color: _red, size: 25), SizedBox(width: 9), Text('ULTIMATE SPORTS', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w800, letterSpacing: 1.5))]),
              const SizedBox(height: 14),
              Text('Le sport, en direct et en vidéo', style: TextStyle(fontSize: compact ? 25 : 34, fontWeight: FontWeight.w900, color: Colors.white)),
              const SizedBox(height: 8),
              const Text('Matchs, chaînes sportives, résumés et temps forts réunis dans un seul espace.', style: TextStyle(color: Colors.white70, height: 1.5)),
            ]),
          ),
          const SizedBox(height: 22),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < _sections.length; i++)
              ChoiceChip(
                label: Text(_sections[i]), selected: _section == i,
                onSelected: (_) => _selectSection(i),
                selectedColor: _red.withValues(alpha: .24),
                side: BorderSide(color: _section == i ? _red : Colors.white12),
                labelStyle: TextStyle(color: Colors.white, fontWeight: _section == i ? FontWeight.w800 : FontWeight.w500),
              ),
          ]),
          if (_section != 0) ...[
            const SizedBox(height: 18),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final sport in _sports)
                FilterChip(
                  label: Text(sport), selected: _genre == sport,
                  onSelected: (_) => _filterGenre(sport),
                  selectedColor: _red.withValues(alpha: .24),
                  checkmarkColor: Colors.white,
                ),
            ]),
          ],
          const SizedBox(height: 24),
          Row(children: [
            Icon(_section == 0 ? Icons.sensors_rounded : _section == 1 ? Icons.video_library_outlined : Icons.explore_outlined, color: _red),
            const SizedBox(width: 10),
            Expanded(child: Text(_genre.isNotEmpty ? _genre : _sections[_section], style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800))),
            IconButton(tooltip: 'Actualiser', onPressed: () => setState(() => _catalog = _loadCatalog()), icon: const Icon(Icons.refresh)),
          ]),
          const SizedBox(height: 12),
          FutureBuilder<Map<String, dynamic>>(
            future: _catalog,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(42), child: Center(child: CircularProgressIndicator(color: _red)));
              if (snapshot.hasError) return _sportsMessage(Icons.cloud_off_outlined, 'Impossible de charger les événements sportifs.', snapshot.error.toString());
              final raw = snapshot.data?['items'];
              final items = raw is List ? raw.whereType<Map>().map((entry) => Map<String, dynamic>.from(entry)).toList() : <Map<String, dynamic>>[];
              if (items.isEmpty) return _sportsMessage(Icons.sports_outlined, 'Aucun contenu dans cette section.', 'Vérifie que les add-ons sportifs sont installés et activés dans le panneau d’administration puis dans Paramètres → Add-ons.');
              final width = MediaQuery.sizeOf(context).width;
              final columns = width >= 1200 ? 5 : width >= 850 ? 4 : width >= 560 ? 3 : 2;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: columns, crossAxisSpacing: 12, mainAxisSpacing: 16, childAspectRatio: _section == 1 ? 1.18 : .82),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final poster = (item['backdropUrl'] ?? item['posterUrl'] ?? '').toString();
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _openSportsItem(item),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: Stack(fit: StackFit.expand, children: [
                          if (poster.isNotEmpty) CachedNetworkImage(imageUrl: poster, fit: BoxFit.cover, errorWidget: (_, __, ___) => const ColoredBox(color: _surface, child: Icon(Icons.sports, color: _muted)))
                          else const ColoredBox(color: _surface, child: Icon(Icons.sports, color: _muted, size: 34)),
                          if (_section == 0) const Positioned(left: 8, top: 8, child: DecoratedBox(decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.all(Radius.circular(4))), child: Padding(padding: EdgeInsets.symmetric(horizontal: 7, vertical: 4), child: Text('SPORT', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900))))),
                          const Positioned(right: 7, bottom: 7, child: CircleAvatar(radius: 16, backgroundColor: Color(0xCC000000), child: Icon(Icons.play_arrow_rounded, color: Colors.white))),
                        ]),
                      )),
                      const SizedBox(height: 8),
                      Text((item['title'] ?? 'Événement sportif').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                      const SizedBox(height: 3),
                      Text((item['sourceName'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted, fontSize: 11)),
                    ]),
                  );
                },
              );
            },
          ),
        ]),
      ),
    );
  }

  Widget _sportsMessage(IconData icon, String title, String message) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white10)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 30, color: Colors.white70),
      const SizedBox(height: 12),
      Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 7),
      Text(message, style: const TextStyle(color: _muted, height: 1.5)),
    ]),
  );
}

class SourceCatalogPage extends StatefulWidget {
  const SourceCatalogPage({super.key, required this.title, required this.type, required this.emptyMessage});
  final String title;
  final String type;
  final String emptyMessage;
  @override
  State<SourceCatalogPage> createState() => _SourceCatalogPageState();
}

class _SourceCatalogPageState extends State<SourceCatalogPage> {
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _items = [];
  int _page = 0;
  int _totalPages = 1;
  bool _loading = true;
  bool _loadingMore = false;
  Object? _error;
  bool _hasLoaded = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadFirstPage();
  }

  @override
  void didUpdateWidget(covariant SourceCatalogPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.type != widget.type) _loadFirstPage();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _loadingMore || _loading) return;
    if (_scrollController.position.extentAfter < 700) _loadNextPage();
  }

  Future<Map<String, dynamic>> _requestPage(int page) async {
    if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) throw const _CatalogConfigurationException();
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.parse('$base/api/app/unified-catalog').replace(queryParameters: {'type': widget.type, 'page': '$page'});
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
    try {
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
      final response = await request.close().timeout(const Duration(seconds: 35));
      final body = await response.transform(utf8.decoder).join();
      dynamic decoded;
      try { decoded = jsonDecode(body); } catch (_) {
        throw Exception('Réponse invalide du catalogue TMDB (HTTP ${response.statusCode}).');
      }
      if (response.statusCode != 200) {
        final message = decoded is Map ? (decoded['error'] ?? decoded['message']) : null;
        throw Exception(message?.toString() ?? 'Catalogue TMDB indisponible (HTTP ${response.statusCode}).');
      }
      if (decoded is! Map || decoded['items'] is! List) throw Exception('Réponse du catalogue TMDB sans liste de titres.');
      return Map<String, dynamic>.from(decoded);
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _loadFirstPage() async {
    setState(() { _loading = true; _loadingMore = false; _error = null; _items.clear(); _page = 0; _totalPages = 1; _hasLoaded = false; });
    try {
      final result = await _requestPage(1);
      if (!mounted) return;
      final raw = result['items'] as List;
      setState(() {
        _items.addAll(raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)));
        _page = (result['page'] as num?)?.toInt() ?? 1;
        _totalPages = (result['totalPages'] as num?)?.toInt() ?? 1;
        _loading = false;
        _hasLoaded = true;
      });
    } catch (error) {
      if (mounted) setState(() { _error = error; _loading = false; _hasLoaded = true; });
    }
  }

  Future<void> _loadNextPage() async {
    if (_loadingMore || _loading || _page >= _totalPages) return;
    setState(() => _loadingMore = true);
    try {
      final result = await _requestPage(_page + 1);
      if (!mounted) return;
      final existing = _items.map((item) => item['metadataId']?.toString()).whereType<String>().toSet();
      final raw = result['items'] as List;
      final incoming = raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item))
          .where((item) => !existing.contains(item['metadataId']?.toString())).toList();
      setState(() {
        _items.addAll(incoming);
        _page = (result['page'] as num?)?.toInt() ?? _page + 1;
        _totalPages = (result['totalPages'] as num?)?.toInt() ?? _totalPages;
        _loadingMore = false;
      });
    } catch (error) {
      if (mounted) setState(() { _loadingMore = false; _error = error; });
    }
  }

  void _refresh() => _loadFirstPage();

  @override
  Widget build(BuildContext context) {
    if (_loading && _items.isEmpty) return const Center(child: CircularProgressIndicator(color: _red));
    if (_error != null && _items.isEmpty) {
      final missingConfig = _error is _CatalogConfigurationException;
      return Center(child: Padding(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(missingConfig ? Icons.settings_outlined : Icons.cloud_off_outlined, size: 54, color: _red),
            const SizedBox(height: 18),
            Text(widget.title, style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(missingConfig ? widget.emptyMessage : _error.toString().replaceFirst('Exception: ', ''),
              textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, height: 1.5)),
            if (!missingConfig) ...[const SizedBox(height: 18), FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Réessayer'))],
          ],
        )),
      ));
    }
    if (_hasLoaded && _items.isEmpty) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.movie_filter_outlined, size: 52, color: _muted),
        const SizedBox(height: 14),
        Text('Aucun contenu trouvé', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 28), child: Text(
          'Le catalogue TMDB n’a renvoyé aucun titre. Les add-ons servent à trouver les flux vidéo après avoir choisi un film ou une série.',
          textAlign: TextAlign.center, style: TextStyle(color: _muted))),
        const SizedBox(height: 16),
        FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Actualiser')),
      ]));
    }
    return RefreshIndicator(
      onRefresh: _loadFirstPage,
      color: _red,
      child: GridView.builder(
        key: PageStorageKey<String>('catalog-${widget.type}'),
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 190, mainAxisExtent: 285, crossAxisSpacing: 14, mainAxisSpacing: 18),
        itemCount: _items.length + (_loadingMore || _page < _totalPages ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= _items.length) {
            if (_error != null) return Center(child: TextButton.icon(onPressed: _loadNextPage, icon: const Icon(Icons.refresh), label: const Text('Réessayer')));
            return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(color: _red)));
          }
          final item = _items[index];
          final title = (item['title'] ?? 'Sans titre').toString();
          final year = item['year']?.toString() ?? '';
          final poster = (item['posterUrl'] ?? '').toString();
          return InkWell(
            onTap: () => _openDetailsPage(context, item),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: SizedBox(width: double.infinity, child: poster.isEmpty
                  ? Container(color: _surface, child: const Icon(Icons.movie_outlined, size: 42, color: _muted))
                  : CachedNetworkImage(imageUrl: poster, fit: BoxFit.cover, fadeInDuration: Duration.zero,
                      placeholder: (_, __) => Container(color: _surface),
                      errorWidget: (_, __, ___) => Container(color: _surface, child: const Icon(Icons.broken_image_outlined, color: _muted, size: 38))),
              ))),
              const SizedBox(height: 8),
              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
              if (year.isNotEmpty) Text(year, style: const TextStyle(color: _muted, fontSize: 12)),
            ]),
          );
        },
      ),
    );
  }
}

class _CatalogConfigurationException implements Exception {
  const _CatalogConfigurationException();
}

class _SearchDialog extends StatefulWidget {
  const _SearchDialog({required this.onOpenDetails});
  final ValueChanged<Map<String, dynamic>> onOpenDetails;
  @override
  State<_SearchDialog> createState() => _SearchDialogState();
}

class _SearchDialogState extends State<_SearchDialog> {
  final TextEditingController _controller = TextEditingController();
  late final Future<List<Map<String, dynamic>>> _catalogue = _loadCatalogue();

  Future<List<Map<String, dynamic>>> _loadType(String type) async {
    if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) return [];
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.getUrl(Uri.parse('$base/api/app/unified-catalog?type=$type'));
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
      final response = await request.close().timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return [];
      final decoded = jsonDecode(await response.transform(utf8.decoder).join());
      final raw = decoded is Map ? decoded['items'] : null;
      if (raw is! List) return [];
      return raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
    } catch (_) {
      return [];
    } finally {
      client.close(force: true);
    }
  }

  Future<List<Map<String, dynamic>>> _loadCatalogue() async {
    final results = await Future.wait([_loadType('movie'), _loadType('show')]);
    return [...results[0], ...results[1]];
  }

  String? _image(Map<String, dynamic> item) {
    final poster = (item['posterUrl'] ?? '').toString();
    return poster.isEmpty ? null : poster;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 700;
    return Dialog(
      backgroundColor: const Color(0xFF151515),
      insetPadding: EdgeInsets.symmetric(horizontal: wide ? 48 : 12, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 760, maxHeight: MediaQuery.sizeOf(context).height * 0.82),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(child: Text('Rechercher', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900))),
                  IconButton(tooltip: 'Fermer', onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Films, séries, titres…',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _controller.text.isEmpty
                      ? null
                      : IconButton(tooltip: 'Effacer', onPressed: () { _controller.clear(); setState(() {}); }, icon: const Icon(Icons.close)),
                  filled: true,
                  fillColor: const Color(0xFF252525),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: _catalogue,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: _red));
                    }
                    if (snapshot.hasError || snapshot.data == null || snapshot.data!.isEmpty) {
                      return const Center(
                        child: Text('Aucun catalogue disponible. Activez un add-on compatible.', textAlign: TextAlign.center, style: TextStyle(color: _muted)),
                      );
                    }
                    final query = _controller.text.trim().toLowerCase();
                    if (query.isEmpty) {
                      return const Center(child: Text('Saisissez un titre pour rechercher dans les add-ons.', style: TextStyle(color: _muted)));
                    }
                    final results = snapshot.data!.where((item) {
                      final title = (item['title'] ?? '').toString().toLowerCase();
                      final summary = (item['summary'] ?? '').toString().toLowerCase();
                      return title.contains(query) || summary.contains(query);
                    }).take(60).toList();
                    if (results.isEmpty) {
                      return const Center(child: Text('Aucun résultat trouvé.', style: TextStyle(color: _muted)));
                    }
                    return ListView.separated(
                      itemCount: results.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFF303030)),
                      itemBuilder: (context, index) {
                        final item = results[index];
                        final image = _image(item);
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(vertical: 5),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: SizedBox(
                              width: 48,
                              height: 68,
                              child: image == null
                                  ? const ColoredBox(color: _surface, child: Icon(Icons.movie_outlined, color: _muted))
                                  : CachedNetworkImage(imageUrl: image, fit: BoxFit.cover, errorWidget: (_, __, ___) => const ColoredBox(color: _surface)),
                            ),
                          ),
                          title: Text((item['title'] ?? 'Sans titre').toString(), maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text([
                            if ((item['year'] ?? '').toString().isNotEmpty) item['year'].toString(),
                            (item['type'] ?? '').toString() == 'show' ? 'Série' : 'Film',
                          ].join(' • '), style: const TextStyle(color: _muted)),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => widget.onOpenDetails(item),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _AppSettingsDialog extends StatefulWidget {
  const _AppSettingsDialog();
  @override
  State<_AppSettingsDialog> createState() => _AppSettingsDialogState();
}

class _AppSettingsDialogState extends State<_AppSettingsDialog> {
  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      final saved = prefs.getInt('player_controls_hide_delay') ?? 4;
      if (mounted && {3, 4, 6, 8}.contains(saved)) _playerControlsHideDelaySeconds.value = saved;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _surface,
      title: const Text('Paramètres de l’application'),
      content: ValueListenableBuilder<int>(
        valueListenable: _playerControlsHideDelaySeconds,
        builder: (context, seconds, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Lecteur vidéo', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text('Délai avant le masquage automatique des commandes pendant la lecture.', style: TextStyle(color: _muted)),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: seconds,
              decoration: const InputDecoration(labelText: 'Masquer les commandes après'),
              items: const [
                DropdownMenuItem(value: 3, child: Text('3 secondes')),
                DropdownMenuItem(value: 4, child: Text('4 secondes')),
                DropdownMenuItem(value: 6, child: Text('6 secondes')),
                DropdownMenuItem(value: 8, child: Text('8 secondes')),
              ],
              onChanged: (value) async {
                if (value == null) return;
                _playerControlsHideDelaySeconds.value = value;
                final prefs = await SharedPreferences.getInstance();
                await prefs.setInt('player_controls_hide_delay', value);
              },
            ),
            const SizedBox(height: 14),
            const Text('La qualité vidéo, les pistes audio et les sous-titres dépendent des options réellement proposées par le flux.', style: TextStyle(color: _muted, fontSize: 12)),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer'))],
    );
  }
}

class IptvPlaylistPage extends StatefulWidget {
  const IptvPlaylistPage({super.key});
  @override
  State<IptvPlaylistPage> createState() => _IptvPlaylistPageState();
}

class _IptvPlaylistPageState extends State<IptvPlaylistPage> {
  static const _storageKey = 'ultimate_stream_iptv_channels_v1';
  final TextEditingController _search = TextEditingController();
  List<Map<String, String>> _channels = [];
  String _group = 'Tous';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _channels = decoded.whereType<Map>().map((item) =>
            item.map((key, value) => MapEntry(key.toString(), value.toString()))).toList();
        }
      }
    } catch (_) {
      _error = 'La playlist enregistrée est illisible. Vous pouvez en importer une nouvelle.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _importPlaylist() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['m3u', 'm3u8'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.single;
      final bytes = file.bytes ?? (file.path != null ? await File(file.path!).readAsBytes() : null);
      if (bytes == null || bytes.isEmpty) throw Exception('Le fichier est vide ou inaccessible.');
      if (bytes.length > 5 * 1024 * 1024) throw Exception('La playlist dépasse la limite de 5 Mo.');
      final text = utf8.decode(bytes, allowMalformed: true);
      final parsed = parseM3uPlaylist(text);
      if (parsed.isEmpty) throw Exception('Aucune chaîne valide trouvée dans ce fichier M3U.');
      final named = parsed.map((channel) => {
        ...channel,
        'playlist': file.name,
      }).toList();
      final prefs = await SharedPreferences.getInstance();
      final combined = [..._channels, ...named];
      final unique = <String, Map<String, String>>{};
      for (final channel in combined) {
        unique['${channel['url']}'] = channel;
      }
      final next = unique.values.take(10000).toList();
      await prefs.setString(_storageKey, jsonEncode(next));
      if (!mounted) return;
      setState(() {
        _channels = next;
        _group = 'Tous';
        _error = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${parsed.length} chaînes importées depuis ${file.name}.')));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))));
    }
  }

  Future<void> _clearPlaylist() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Effacer les chaînes ?'),
        content: const Text('Toutes les chaînes importées sur cet appareil seront supprimées.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Effacer')),
        ],
      ),
    );
    if (confirmed != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    if (mounted) setState(() { _channels = []; _group = 'Tous'; });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groups = <String>{'Tous', ..._channels.map((item) => item['group'] ?? '').where((value) => value.isNotEmpty)}.toList()
      ..sort((a, b) => a == 'Tous' ? -1 : b == 'Tous' ? 1 : a.compareTo(b));
    final query = _search.text.trim().toLowerCase();
    final filtered = _channels.where((channel) {
      final matchesGroup = _group == 'Tous' || channel['group'] == _group;
      final matchesQuery = query.isEmpty ||
        (channel['title'] ?? '').toLowerCase().contains(query) ||
        (channel['group'] ?? '').toLowerCase().contains(query);
      return matchesGroup && matchesQuery;
    }).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Playlists IPTV'),
        actions: [
          IconButton(tooltip: 'Importer une playlist M3U', onPressed: _importPlaylist, icon: const Icon(Icons.playlist_add_rounded)),
          if (_channels.isNotEmpty) IconButton(tooltip: 'Effacer les chaînes', onPressed: _clearPlaylist, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: _loading
        ? const Center(child: CircularProgressIndicator(color: _red))
        : Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(children: [
                Expanded(child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Rechercher une chaîne…',
                    filled: true,
                    fillColor: _surface,
                    border: OutlineInputBorder(borderSide: BorderSide.none),
                  ),
                )),
                const SizedBox(width: 10),
                IconButton.filled(onPressed: _importPlaylist, tooltip: 'Importer M3U', icon: const Icon(Icons.add)),
              ]),
            ),
            if (_channels.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(children: [
                  Expanded(child: Text('${_channels.length} chaînes enregistrées sur cet appareil', style: const TextStyle(color: _muted, fontSize: 12))),
                  DropdownButton<String>(
                    value: groups.contains(_group) ? _group : 'Tous',
                    items: groups.map((group) => DropdownMenuItem(value: group, child: Text(group, overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (value) => setState(() => _group = value ?? 'Tous'),
                  ),
                ]),
              ),
            Expanded(
              child: _channels.isEmpty
                ? Center(child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.live_tv_outlined, size: 56, color: _red),
                      const SizedBox(height: 14),
                      const Text('Aucune playlist importée', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      const Text('Importez un fichier .m3u ou .m3u8 depuis votre appareil. Les chaînes seront conservées localement.', textAlign: TextAlign.center, style: TextStyle(color: _muted, height: 1.5)),
                      const SizedBox(height: 16),
                      FilledButton.icon(onPressed: _importPlaylist, icon: const Icon(Icons.upload_file), label: const Text('Importer une playlist')),
                    ]),
                  ))
                : filtered.isEmpty
                  ? const Center(child: Text('Aucune chaîne ne correspond à votre recherche.', style: TextStyle(color: _muted)))
                  : FocusTraversalGroup(
                      policy: OrderedTraversalPolicy(),
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.white12),
                        itemBuilder: (context, index) {
                          final channel = filtered[index];
                          final logo = channel['logo'] ?? '';
                          return ListTile(
                            autofocus: index == 0,
                            leading: SizedBox(
                              width: 52, height: 42,
                              child: logo.startsWith('https://')
                                ? CachedNetworkImage(imageUrl: logo, fit: BoxFit.contain, errorWidget: (_, __, ___) => const Icon(Icons.live_tv))
                                : const Icon(Icons.live_tv, color: _red, size: 30),
                            ),
                            title: Text(channel['title'] ?? 'Chaîne', maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text([
                              if ((channel['group'] ?? '').isNotEmpty) channel['group']!,
                              if ((channel['playlist'] ?? '').isNotEmpty) channel['playlist']!,
                            ].join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis),
                            trailing: const Icon(Icons.play_circle_outline_rounded, color: _red),
                            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                              builder: (_) => _DirectSourcePlayerPage(url: channel['url']!, title: channel['title'] ?? 'Chaîne IPTV'),
                            )),
                          );
                        },
                      ),
                    ),
            ),
          ]),
    );
  }
}

).hasMatch(widget.historyItemId!) &&
      (widget.historyType == 'movie' || widget.historyType == 'show');

  Future<void> _restoreWatchPosition() async {
    if (!_hasWatchHistory) return;
    try {
      final result = await _watchStateRequest('GET');
      final raw = result['items'];
      if (raw is! List) return;
      final matches = raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).where((item) =>
        item['item_id']?.toString() == widget.historyItemId && item['item_type'] == widget.historyType && item['completed'] != true).toList();
      if (matches.isEmpty) return;
      final savedMs = (matches.first['position_ms'] as num?)?.toInt() ?? 0;
      final durationMs = (matches.first['duration_ms'] as num?)?.toInt() ?? 0;
      if (savedMs < 30000 || durationMs <= 0 || savedMs >= durationMs - 30000) return;
      await _player.seek(Duration(milliseconds: savedMs));
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reprise de la lecture à votre dernière position.')));
    } catch (_) {
      // Resume is best-effort; playback must continue if history is unavailable.
    }
  }

  void _startHistoryTracking() {
    if (!_hasWatchHistory || _historySaveTimer != null) return;
    _historySaveTimer = Timer.periodic(const Duration(seconds: 15), (_) => unawaited(_saveWatchState()));
  }

  Future<void> _saveWatchState() async {
    if (!_hasWatchHistory || _historySaveInProgress || _opening || _error != null) return;
    final position = _player.state.position;
    final duration = _player.state.duration;
    if (position <= Duration.zero || duration <= Duration.zero) return;
    _historySaveInProgress = true;
    try {
      await _watchStateRequest('POST', data: {
        'itemId': widget.historyItemId,
        'type': widget.historyType,
        'title': widget.title,
        'summary': widget.historySummary,
        'year': widget.historyYear,
        'posterUrl': widget.historyPosterUrl,
        'positionMs': position.inMilliseconds,
        'durationMs': duration.inMilliseconds,
      });
    } catch (_) {
      // A transient history failure must never interrupt the stream.
    } finally {
      _historySaveInProgress = false;
    }
  }
  String _formatPlaybackTime(Duration value) {
    final totalSeconds = value.inSeconds < 0 ? 0 : value.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$mm:$ss' : '$mm:$ss';
  }

  void _beginPlaybackSeek(double value) {
    _hideControlsTimer?.cancel();
    setState(() {
      _isSeekingPlayback = true;
      _pendingSeekPosition = Duration(milliseconds: value.round());
      _controlsVisible = true;
    });
  }

  void _updatePlaybackSeek(double value) {
    setState(() {
      _pendingSeekPosition = Duration(milliseconds: value.round());
    });
  }

  Future<void> _finishPlaybackSeek(double value) async {
    final target = Duration(milliseconds: value.round());
    setState(() {
      _pendingSeekPosition = target;
      _isSeekingPlayback = false;
    });
    try {
      await _player.seek(target);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cette source ne permet pas de déplacer la lecture.')),
        );
      }
    }
    _scheduleControlsHide();
  }

  Widget _playbackTimeline() {
    return StreamBuilder<Duration>(
      stream: _player.stream.duration,
      initialData: _player.state.duration,
      builder: (context, durationSnapshot) {
        final duration = durationSnapshot.data ?? Duration.zero;
        if (duration <= Duration.zero) return const SizedBox.shrink();
        return StreamBuilder<Duration>(
          stream: _player.stream.position,
          initialData: _player.state.position,
          builder: (context, positionSnapshot) {
            final livePosition = positionSnapshot.data ?? Duration.zero;
            final position = _isSeekingPlayback ? _pendingSeekPosition : livePosition;
            final maxMs = duration.inMilliseconds.toDouble();
            final value = position.inMilliseconds.toDouble().clamp(0.0, maxMs);
            return Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: _red,
                      inactiveTrackColor: Colors.white30,
                      thumbColor: _red,
                      overlayColor: _red.withValues(alpha: 0.18),
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                    ),
                    child: Slider(
                      min: 0,
                      max: maxMs,
                      value: value,
                      onChangeStart: _beginPlaybackSeek,
                      onChanged: _updatePlaybackSeek,
                      onChangeEnd: _finishPlaybackSeek,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_formatPlaybackTime(position),
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                      Text(_formatPlaybackTime(duration),
                        style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _scheduleControlsHide() {
    _hideControlsTimer?.cancel();
    if (!_controlsVisible || _opening || _error != null) return;
    _hideControlsTimer = Timer(Duration(seconds: _playerControlsHideDelaySeconds.value), () {
      if (mounted && _player.state.playing) setState(() => _controlsVisible = false);
    });
  }

  void _showControls() {
    if (!_controlsVisible) {
      setState(() => _controlsVisible = true);
    }
    _scheduleControlsHide();
  }

  Future<void> _togglePlayback() async {
    if (_player.state.playing) {
      await _player.pause();
      _hideControlsTimer?.cancel();
      if (mounted) setState(() => _controlsVisible = true);
    } else {
      await _player.play();
      _showControls();
    }
  }

  Future<void> _chooseSpeed() async {
    const speeds = <double>[0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0];
    final selected = await showModalBottomSheet<double>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(padding: EdgeInsets.all(18), child: Text('Vitesse de lecture', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          for (final speed in speeds)
            ListTile(
              leading: Icon(speed == _speed ? Icons.check_circle : Icons.speed, color: speed == _speed ? _red : Colors.white70),
              title: Text(speed == 1.0 ? 'Normale' : '$speed×'),
              onTap: () => Navigator.pop(context, speed),
            ),
        ],
      )),
    );
    if (selected == null || !mounted) return;
    await _player.setRate(selected);
    if (mounted) setState(() => _speed = selected);
    _showControls();
  }

  String _trackLabel(dynamic track, String fallback) {
    final title = (track.title ?? '').toString().trim();
    final language = (track.language ?? '').toString().trim();
    if (title.isNotEmpty) return title;
    if (language.isNotEmpty) return language.toUpperCase();
    if (track.id == 'auto') return fallback;
    if (track.id == 'no') return 'Désactivé';
    return 'Piste ${track.id}';
  }

  Future<void> _chooseAudioTrack() async {
    final tracks = _player.state.tracks.audio;
    if (!mounted) return;
    if (tracks.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aucune autre langue audio proposée par cette source.')));
      _showControls();
      return;
    }
    final selected = await showModalBottomSheet<AudioTrack>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(padding: EdgeInsets.all(18), child: Text('Langue audio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          for (final track in tracks)
            ListTile(
              leading: const Icon(Icons.volume_up_rounded),
              title: Text(_trackLabel(track, 'Automatique')),
              onTap: () => Navigator.pop(context, track),
            ),
        ],
      )),
    );
    if (selected != null) await _player.setAudioTrack(selected);
    _showControls();
  }

  Future<void> _chooseSubtitleTrack() async {
    final tracks = _player.state.tracks.subtitle.toList();
    if (!tracks.any((track) => track.id == 'no')) tracks.insert(0, SubtitleTrack.no());
    if (!mounted) return;
    final selected = await showModalBottomSheet<SubtitleTrack>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(padding: EdgeInsets.all(18), child: Text('Sous-titres', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          for (final track in tracks)
            ListTile(
              leading: Icon(track.id == 'no' ? Icons.closed_caption_disabled : Icons.closed_caption, color: track.id == 'no' ? Colors.white70 : _red),
              title: Text(track.id == 'no' ? 'Désactivés' : _trackLabel(track, 'Automatique')),
              trailing: _player.state.track.subtitle.id == track.id ? const Icon(Icons.check_circle, color: _red) : null,
              onTap: () => Navigator.pop(context, track),
            ),
        ],
      )),
    );
    if (selected != null) await _player.setSubtitleTrack(selected);
    _showControls();
  }

  @override
  void dispose() {
    _attempt++;
    _hideControlsTimer?.cancel();
    _player.dispose();
    _restoreSystemUi();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLive = RegExp(r'\\b(live|direct)\\b', caseSensitive: false).hasMatch(widget.title);
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _showControls,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Video(
              controller: _controller,
              controls: (state) => const SizedBox.shrink(),
            ),
            if (_opening)
              const ColoredBox(
                color: Color(0x88000000),
                child: Center(child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(width: 40, height: 40, child: CircularProgressIndicator(color: _red, strokeWidth: 3)),
                    SizedBox(height: 14),
                    Text('Connexion au flux…', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                  ],
                )),
              ),
            if (_error != null)
              ColoredBox(
                color: const Color(0xDD000000),
                child: Center(child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.wifi_off_rounded, color: _red, size: 46),
                    const SizedBox(height: 12),
                    const Text('Lecture indisponible', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 18),
                    FilledButton.icon(onPressed: _openSource, icon: const Icon(Icons.refresh_rounded), label: const Text('Réessayer')),
                  ]),
                )),
              ),
            if (_controlsVisible && _error == null)
              DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xB8000000), Colors.transparent, Colors.transparent, Color(0xD9000000)], stops: [0, 0.28, 0.58, 1]),
                ),
                child: SafeArea(child: Column(children: [
                  Row(children: [
                    IconButton(
                      tooltip: 'Retour',
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800))),
                    if (isLive)
                      Container(margin: const EdgeInsets.only(right: 14), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.circular(5)), child: const Text('● LIVE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900))),
                    if (!isLive)
                      Padding(padding: const EdgeInsets.only(right: 14), child: Text(_streamTypeLabel(), style: const TextStyle(color: Colors.white70, fontSize: 11))),
                  ]),
                  const Spacer(),
                  Center(
                    child: StreamBuilder<bool>(
                      stream: _player.stream.playing,
                      initialData: _player.state.playing,
                      builder: (context, snapshot) => IconButton(
                        iconSize: 68,
                        onPressed: _togglePlayback,
                        icon: Icon(snapshot.data == true ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded, color: Colors.white),
                      ),
                    ),
                  ),
                  const Spacer(),
                  _playbackTimeline(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _fullscreenAction(Icons.audiotrack_rounded, 'Audio', _chooseAudioTrack),
                        _fullscreenAction(Icons.closed_caption_rounded, 'Sous-titres', _chooseSubtitleTrack),
                        _fullscreenAction(Icons.speed_rounded, _speed == 1 ? 'Vitesse' : '$_speed×', _chooseSpeed),
                        _fullscreenAction(Icons.refresh_rounded, 'Recharger', _openSource),
                      ],
                    ),
                  ),
                ])),
              ),
            if (!_opening && _error == null)
              StreamBuilder<bool>(
                stream: _player.stream.buffering,
                initialData: false,
                builder: (context, snapshot) => snapshot.data == true
                    ? const Stack(
                        children: [
                          Align(
                            alignment: Alignment.topCenter,
                            child: LinearProgressIndicator(
                              minHeight: 3,
                              color: _red,
                              backgroundColor: Colors.white12,
                            ),
                          ),
                          Center(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Color(0xB8000000),
                                borderRadius: BorderRadius.all(Radius.circular(12)),
                              ),
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 19,
                                      height: 19,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: _red,
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'Reconnexion au flux…',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _fullscreenAction(IconData icon, String label, VoidCallback onPressed) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 19, color: Colors.white),
      label: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
      style: TextButton.styleFrom(backgroundColor: Colors.black45, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
    );
  }
}

class _WelcomeHero extends StatelessWidget {
  const _WelcomeHero();
  @override Widget build(BuildContext context) => Container(width: double.infinity, height: 340, margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF64151C), Color(0xFF211012), Color(0xFF090909)])),
    child: const Padding(padding: EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('ULTIMATE STREAM', style: TextStyle(color: _red, fontWeight: FontWeight.w900, letterSpacing: 2)), SizedBox(height: 12),
      Text('Tout votre divertissement.\nAu même endroit.', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, height: 1.05)),
      SizedBox(height: 12), Text('Films et séries de votre bibliothèque personnelle.', style: TextStyle(color: Colors.white70)),
    ])));
}

class _StreamingHero extends StatelessWidget {
  const _StreamingHero({
    required this.item,
    required this.imageUrl,
    required this.onDetails,
    required this.onExplore,
  });

  final Map<String, dynamic> item;
  final String? imageUrl;
  final VoidCallback onDetails;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 850;
    final heroHeight = wide ? 560.0 : 470.0;
    final posterUrl = (item['posterUrl'] ?? '').toString();
    final imageHeaders = posterUrl.isNotEmpty && imageUrl == posterUrl
        ? null
        : {'Authorization': 'Bearer $_apiKey'};
    final title = (item['title'] ?? 'À découvrir').toString();
    final summary = (item['summary'] ?? '').toString();
    final year = (item['year'] ?? '').toString();
    final type = (item['type'] ?? item['mediaType'] ?? '').toString();
    final metadata = [
      if (year.isNotEmpty) year,
      if (type == 'movie' || type == 'film') 'Film',
      if (type == 'show' || type == 'tv') 'Série',
    ];

    return SizedBox(
      height: heroHeight,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl != null)
            CachedNetworkImage(
              imageUrl: imageUrl!,
              httpHeaders: imageHeaders,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorWidget: (_, __, ___) =>
                  const ColoredBox(color: _surface),
            )
          else
            const ColoredBox(color: _surface),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x99000000),
                  Color(0x16000000),
                  Color(0xF5080808),
                ],
                stops: [0, 0.42, 1],
              ),
            ),
          ),
          Positioned(
            left: wide ? 56 : 22,
            right: wide ? 56 : 22,
            bottom: wide ? 54 : 30,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 4,
                        height: 16,
                        decoration: BoxDecoration(
                          color: _red,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 9),
                      const Text(
                        'ULTIMATE STREAM  •  À LA UNE',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: wide ? 46 : 32,
                      height: 1.02,
                      fontWeight: FontWeight.w900,
                      shadows: const [
                        Shadow(color: Colors.black, blurRadius: 16),
                      ],
                    ),
                  ),
                  if (metadata.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      metadata.join('  •  '),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  if (summary.isNotEmpty) ...[
                    const SizedBox(height: 9),
                    Text(
                      summary,
                      maxLines: wide ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        height: 1.4,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: onDetails,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Voir le titre'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 13,
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: onExplore,
                        icon: const Icon(Icons.grid_view_rounded),
                        label: const Text('Explorer'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white54),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 13,
                          ),
                        ),
                      ),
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

class _PosterRail extends StatelessWidget {
  const _PosterRail({
    required this.title,
    required this.items,
    required this.imageFor,
    required this.onTap,
  });

  final String title;
  final List<Map<String, dynamic>> items;
  final String? Function(Map<String, dynamic>) imageFor;
  final ValueChanged<Map<String, dynamic>> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text(
              title,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 205,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 11),
              itemBuilder: (context, index) {
                final item = items[index];
                final image = imageFor(item);
                final posterUrl = (item['posterUrl'] ?? '').toString();
                return SizedBox(
                  width: 128,
                  child: InkWell(
                    onTap: () => onTap(item),
                    borderRadius: BorderRadius.circular(7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(7),
                            child: SizedBox(
                              width: double.infinity,
                              child: image == null
                                  ? Container(
                                      color: _surface,
                                      child: const Icon(
                                        Icons.movie_outlined,
                                        color: _muted,
                                      ),
                                    )
                                  : CachedNetworkImage(
                                      imageUrl: image,
                                      httpHeaders: posterUrl.isNotEmpty
                                          ? null
                                          : {'Authorization': 'Bearer $_apiKey'},
                                      fit: BoxFit.cover,
                                      placeholder: (_, __) =>
                                          Container(color: _surface),
                                      errorWidget: (_, __, ___) =>
                                          Container(color: _surface),
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          (item['title'] ?? '').toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ExploreCard extends StatelessWidget {
  const _ExploreCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 292,
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Ink(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colors,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, size: 30, color: Colors.white),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key, required this.title, required this.subtitle, required this.icon, required this.message});
  final String title;
  final String subtitle;
  final IconData icon;
  final String message;
  @override State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  late Future<List<Map<String, dynamic>>> _favorites;
  @override void initState() { super.initState(); _favorites = _loadFavorites(); }
  Future<void> _refresh() async { final next = _loadFavorites(); setState(() => _favorites = next); await next; }
  @override Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _favorites, builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator(color: _red));
      }
      if (snapshot.hasError) {
        return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.cloud_off_outlined, size: 48, color: _red),
        const SizedBox(height: 12),
        Text(snapshot.error.toString().replaceFirst('Exception: ', ''), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Réessayer')),
        ]));
      }
      final items = snapshot.data ?? [];
      if (items.isEmpty) {
        return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(widget.icon, size: 58, color: _red),
        const SizedBox(height: 16),
        Text(widget.title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text('Votre liste est vide. Ajoutez un film ou une série depuis sa fiche.', style: TextStyle(color: _muted), textAlign: TextAlign.center),
        ]));
      }
      return RefreshIndicator(color: _red, onRefresh: _refresh, child: ListView.separated(
        padding: const EdgeInsets.all(16), itemCount: items.length,
        separatorBuilder: (_, __) => const Divider(color: Color(0xFF303030)),
        itemBuilder: (context, index) {
          final item = items[index];
          return ListTile(
            leading: SizedBox(width: 54, height: 76, child: (item['poster_url'] ?? '').toString().isEmpty
              ? const Icon(Icons.bookmark, color: _red)
              : CachedNetworkImage(
                  imageUrl: (item['poster_url'] ?? '').toString(), fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => const Icon(Icons.bookmark, color: _red),
                )),
            title: Text((item['title'] ?? 'Sans titre').toString()),
            subtitle: Text((item['year'] ?? '').toString()),
            trailing: IconButton(
              tooltip: 'Retirer de Ma liste',
              icon: const Icon(Icons.bookmark_remove_outlined),
              onPressed: () async {
                try {
                  await _favoriteRequest('DELETE', itemId: (item['item_id'] ?? '').toString(), type: (item['item_type'] ?? '').toString());
                  await _refresh();
                } catch (error) {
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
                }
              },
            ),
            onTap: () => _openDetailsPage(context, {
              'id': item['item_id'],
              'tmdbId': int.tryParse((item['item_id'] ?? '').toString()),
              'mediaType': item['item_type'] == 'movie' ? 'movie' : 'tv',
              'type': item['item_type'],
              'title': item['title'],
              'year': item['year'],
              'summary': item['summary'],
              'posterUrl': item['poster_url'],
            }),
          );
        },
      ));
    });
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'U',
          style: TextStyle(
            color: _red,
            fontSize: 32,
            fontWeight: FontWeight.w900,
            height: 1,
          ),
        ),
        if (!compact) ...[
          const SizedBox(width: 7),
          const Text(
            'ULTIMATE STREAM',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.7,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }
}


class SportsPage extends StatefulWidget {
  const SportsPage({super.key});
  @override
  State<SportsPage> createState() => _SportsPageState();
}

class _SportsPageState extends State<SportsPage> {
  int _section = 0;
  String _genre = '';
  late Future<Map<String, dynamic>> _catalog;

  static const _sections = ['En direct', 'Résumés', 'Découvrir'];
  static const _sports = [
    'Football', 'Cricket', 'Basketball', 'Motorsport', 'Moto', 'Esports', 'Tennis', 'Baseball',
    'Hockey', 'Rugby', 'American Football', 'MMA', 'Golf', 'Darts',
    'Premier League', 'Championship', 'Serie A', 'LaLiga', 'Bundesliga',
    'Ligue 1', 'FA Cup', 'Champions League', 'Europa League',
    'UEFA Nations League', 'DFB Cup',
  ];

  @override
  void initState() {
    super.initState();
    _catalog = _loadCatalog();
  }

  Future<Map<String, dynamic>> _loadCatalog() {
    final query = <String, String>{'section': ['live', 'highlights', 'discover'][_section]};
    if (_genre.isNotEmpty) query['genre'] = _genre;
    final path = Uri(path: '/api/app/sports/catalog', queryParameters: query).toString();
    return _fetchAppJson(path);
  }

  void _selectSection(int index) {
    setState(() {
      _section = index;
      _genre = '';
      _catalog = _loadCatalog();
    });
  }

  Future<void> _filterGenre(String genre) async {
    setState(() {
      _genre = _genre == genre ? '' : genre;
      _catalog = _loadCatalog();
    });
  }

  Future<void> _openSportsItem(Map<String, dynamic> item) async {
    try {
      final sourceId = (item['sourceId'] ?? '').toString();
      final itemId = (item['sourceItemId'] ?? '').toString();
      final mediaType = (item['mediaType'] ?? '').toString();
      final query = Uri(queryParameters: {'sourceId': sourceId, 'itemId': itemId, 'type': mediaType}).query;
      final result = await _fetchAppJson('/api/app/sports/streams?$query');
      final raw = result['streams'];
      final streams = raw is List ? raw.whereType<Map>().map((entry) => Map<String, dynamic>.from(entry)).toList() : <Map<String, dynamic>>[];
      if (!mounted) return;
      if (streams.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aucun flux HTTPS direct disponible pour cet événement.')));
        return;
      }
      Map<String, dynamic>? selected = streams.first;
      if (streams.length > 1) {
        selected = await showModalBottomSheet<Map<String, dynamic>>(
          context: context,
          backgroundColor: _surface,
          builder: (context) => SafeArea(child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(padding: EdgeInsets.all(18), child: Text('Choisir une source', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
              for (final stream in streams)
                ListTile(
                  leading: const Icon(Icons.play_circle_outline, color: _red),
                  title: Text((stream['title'] ?? 'Flux vidéo').toString()),
                  subtitle: Text([stream['quality'], stream['language']].where((value) => value != null && value.toString().isNotEmpty).join(' · ')),
                  onTap: () => Navigator.pop(context, stream),
                ),
            ],
          )),
        );
      }
      if (selected == null || !mounted) return;
      final mediaUrl = (selected['url'] ?? '').toString();
      if (!mediaUrl.startsWith('https://')) throw Exception('URL vidéo HTTPS invalide.');
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _DirectSourcePlayerPage(
        url: mediaUrl,
        title: (item['title'] ?? 'Ultimate Sports').toString(),
      )));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lecture indisponible : $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return RefreshIndicator(
      color: _red,
      onRefresh: () async => setState(() => _catalog = _loadCatalog()),
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('sports-page'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(compact ? 16 : 34, 24, compact ? 16 : 34, 36),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(compact ? 20 : 30),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(colors: [Color(0xFF351014), Color(0xFF171717), Color(0xFF101820)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(children: [Icon(Icons.sports_soccer_rounded, color: _red, size: 25), SizedBox(width: 9), Text('ULTIMATE SPORTS', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w800, letterSpacing: 1.5))]),
              const SizedBox(height: 14),
              Text('Le sport, en direct et en vidéo', style: TextStyle(fontSize: compact ? 25 : 34, fontWeight: FontWeight.w900, color: Colors.white)),
              const SizedBox(height: 8),
              const Text('Matchs, chaînes sportives, résumés et temps forts réunis dans un seul espace.', style: TextStyle(color: Colors.white70, height: 1.5)),
            ]),
          ),
          const SizedBox(height: 22),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < _sections.length; i++)
              ChoiceChip(
                label: Text(_sections[i]), selected: _section == i,
                onSelected: (_) => _selectSection(i),
                selectedColor: _red.withValues(alpha: .24),
                side: BorderSide(color: _section == i ? _red : Colors.white12),
                labelStyle: TextStyle(color: Colors.white, fontWeight: _section == i ? FontWeight.w800 : FontWeight.w500),
              ),
          ]),
          if (_section != 0) ...[
            const SizedBox(height: 18),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final sport in _sports)
                FilterChip(
                  label: Text(sport), selected: _genre == sport,
                  onSelected: (_) => _filterGenre(sport),
                  selectedColor: _red.withValues(alpha: .24),
                  checkmarkColor: Colors.white,
                ),
            ]),
          ],
          const SizedBox(height: 24),
          Row(children: [
            Icon(_section == 0 ? Icons.sensors_rounded : _section == 1 ? Icons.video_library_outlined : Icons.explore_outlined, color: _red),
            const SizedBox(width: 10),
            Expanded(child: Text(_genre.isNotEmpty ? _genre : _sections[_section], style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800))),
            IconButton(tooltip: 'Actualiser', onPressed: () => setState(() => _catalog = _loadCatalog()), icon: const Icon(Icons.refresh)),
          ]),
          const SizedBox(height: 12),
          FutureBuilder<Map<String, dynamic>>(
            future: _catalog,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(42), child: Center(child: CircularProgressIndicator(color: _red)));
              if (snapshot.hasError) return _sportsMessage(Icons.cloud_off_outlined, 'Impossible de charger les événements sportifs.', snapshot.error.toString());
              final raw = snapshot.data?['items'];
              final items = raw is List ? raw.whereType<Map>().map((entry) => Map<String, dynamic>.from(entry)).toList() : <Map<String, dynamic>>[];
              if (items.isEmpty) return _sportsMessage(Icons.sports_outlined, 'Aucun contenu dans cette section.', 'Vérifie que les add-ons sportifs sont installés et activés dans le panneau d’administration puis dans Paramètres → Add-ons.');
              final width = MediaQuery.sizeOf(context).width;
              final columns = width >= 1200 ? 5 : width >= 850 ? 4 : width >= 560 ? 3 : 2;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: columns, crossAxisSpacing: 12, mainAxisSpacing: 16, childAspectRatio: _section == 1 ? 1.18 : .82),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final poster = (item['backdropUrl'] ?? item['posterUrl'] ?? '').toString();
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _openSportsItem(item),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: Stack(fit: StackFit.expand, children: [
                          if (poster.isNotEmpty) CachedNetworkImage(imageUrl: poster, fit: BoxFit.cover, errorWidget: (_, __, ___) => const ColoredBox(color: _surface, child: Icon(Icons.sports, color: _muted)))
                          else const ColoredBox(color: _surface, child: Icon(Icons.sports, color: _muted, size: 34)),
                          if (_section == 0) const Positioned(left: 8, top: 8, child: DecoratedBox(decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.all(Radius.circular(4))), child: Padding(padding: EdgeInsets.symmetric(horizontal: 7, vertical: 4), child: Text('SPORT', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900))))),
                          const Positioned(right: 7, bottom: 7, child: CircleAvatar(radius: 16, backgroundColor: Color(0xCC000000), child: Icon(Icons.play_arrow_rounded, color: Colors.white))),
                        ]),
                      )),
                      const SizedBox(height: 8),
                      Text((item['title'] ?? 'Événement sportif').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                      const SizedBox(height: 3),
                      Text((item['sourceName'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted, fontSize: 11)),
                    ]),
                  );
                },
              );
            },
          ),
        ]),
      ),
    );
  }

  Widget _sportsMessage(IconData icon, String title, String message) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white10)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 30, color: Colors.white70),
      const SizedBox(height: 12),
      Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 7),
      Text(message, style: const TextStyle(color: _muted, height: 1.5)),
    ]),
  );
}

class SourceCatalogPage extends StatefulWidget {
  const SourceCatalogPage({super.key, required this.title, required this.type, required this.emptyMessage});
  final String title;
  final String type;
  final String emptyMessage;
  @override
  State<SourceCatalogPage> createState() => _SourceCatalogPageState();
}

class _SourceCatalogPageState extends State<SourceCatalogPage> {
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _items = [];
  int _page = 0;
  int _totalPages = 1;
  bool _loading = true;
  bool _loadingMore = false;
  Object? _error;
  bool _hasLoaded = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadFirstPage();
  }

  @override
  void didUpdateWidget(covariant SourceCatalogPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.type != widget.type) _loadFirstPage();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _loadingMore || _loading) return;
    if (_scrollController.position.extentAfter < 700) _loadNextPage();
  }

  Future<Map<String, dynamic>> _requestPage(int page) async {
    if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) throw const _CatalogConfigurationException();
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.parse('$base/api/app/unified-catalog').replace(queryParameters: {'type': widget.type, 'page': '$page'});
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
    try {
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
      final response = await request.close().timeout(const Duration(seconds: 35));
      final body = await response.transform(utf8.decoder).join();
      dynamic decoded;
      try { decoded = jsonDecode(body); } catch (_) {
        throw Exception('Réponse invalide du catalogue TMDB (HTTP ${response.statusCode}).');
      }
      if (response.statusCode != 200) {
        final message = decoded is Map ? (decoded['error'] ?? decoded['message']) : null;
        throw Exception(message?.toString() ?? 'Catalogue TMDB indisponible (HTTP ${response.statusCode}).');
      }
      if (decoded is! Map || decoded['items'] is! List) throw Exception('Réponse du catalogue TMDB sans liste de titres.');
      return Map<String, dynamic>.from(decoded);
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _loadFirstPage() async {
    setState(() { _loading = true; _loadingMore = false; _error = null; _items.clear(); _page = 0; _totalPages = 1; _hasLoaded = false; });
    try {
      final result = await _requestPage(1);
      if (!mounted) return;
      final raw = result['items'] as List;
      setState(() {
        _items.addAll(raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)));
        _page = (result['page'] as num?)?.toInt() ?? 1;
        _totalPages = (result['totalPages'] as num?)?.toInt() ?? 1;
        _loading = false;
        _hasLoaded = true;
      });
    } catch (error) {
      if (mounted) setState(() { _error = error; _loading = false; _hasLoaded = true; });
    }
  }

  Future<void> _loadNextPage() async {
    if (_loadingMore || _loading || _page >= _totalPages) return;
    setState(() => _loadingMore = true);
    try {
      final result = await _requestPage(_page + 1);
      if (!mounted) return;
      final existing = _items.map((item) => item['metadataId']?.toString()).whereType<String>().toSet();
      final raw = result['items'] as List;
      final incoming = raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item))
          .where((item) => !existing.contains(item['metadataId']?.toString())).toList();
      setState(() {
        _items.addAll(incoming);
        _page = (result['page'] as num?)?.toInt() ?? _page + 1;
        _totalPages = (result['totalPages'] as num?)?.toInt() ?? _totalPages;
        _loadingMore = false;
      });
    } catch (error) {
      if (mounted) setState(() { _loadingMore = false; _error = error; });
    }
  }

  void _refresh() => _loadFirstPage();

  @override
  Widget build(BuildContext context) {
    if (_loading && _items.isEmpty) return const Center(child: CircularProgressIndicator(color: _red));
    if (_error != null && _items.isEmpty) {
      final missingConfig = _error is _CatalogConfigurationException;
      return Center(child: Padding(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(missingConfig ? Icons.settings_outlined : Icons.cloud_off_outlined, size: 54, color: _red),
            const SizedBox(height: 18),
            Text(widget.title, style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(missingConfig ? widget.emptyMessage : _error.toString().replaceFirst('Exception: ', ''),
              textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, height: 1.5)),
            if (!missingConfig) ...[const SizedBox(height: 18), FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Réessayer'))],
          ],
        )),
      ));
    }
    if (_hasLoaded && _items.isEmpty) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.movie_filter_outlined, size: 52, color: _muted),
        const SizedBox(height: 14),
        Text('Aucun contenu trouvé', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 28), child: Text(
          'Le catalogue TMDB n’a renvoyé aucun titre. Les add-ons servent à trouver les flux vidéo après avoir choisi un film ou une série.',
          textAlign: TextAlign.center, style: TextStyle(color: _muted))),
        const SizedBox(height: 16),
        FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Actualiser')),
      ]));
    }
    return RefreshIndicator(
      onRefresh: _loadFirstPage,
      color: _red,
      child: GridView.builder(
        key: PageStorageKey<String>('catalog-${widget.type}'),
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 190, mainAxisExtent: 285, crossAxisSpacing: 14, mainAxisSpacing: 18),
        itemCount: _items.length + (_loadingMore || _page < _totalPages ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= _items.length) {
            if (_error != null) return Center(child: TextButton.icon(onPressed: _loadNextPage, icon: const Icon(Icons.refresh), label: const Text('Réessayer')));
            return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(color: _red)));
          }
          final item = _items[index];
          final title = (item['title'] ?? 'Sans titre').toString();
          final year = item['year']?.toString() ?? '';
          final poster = (item['posterUrl'] ?? '').toString();
          return InkWell(
            onTap: () => _openDetailsPage(context, item),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: SizedBox(width: double.infinity, child: poster.isEmpty
                  ? Container(color: _surface, child: const Icon(Icons.movie_outlined, size: 42, color: _muted))
                  : CachedNetworkImage(imageUrl: poster, fit: BoxFit.cover, fadeInDuration: Duration.zero,
                      placeholder: (_, __) => Container(color: _surface),
                      errorWidget: (_, __, ___) => Container(color: _surface, child: const Icon(Icons.broken_image_outlined, color: _muted, size: 38))),
              ))),
              const SizedBox(height: 8),
              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
              if (year.isNotEmpty) Text(year, style: const TextStyle(color: _muted, fontSize: 12)),
            ]),
          );
        },
      ),
    );
  }
}

class _CatalogConfigurationException implements Exception {
  const _CatalogConfigurationException();
}

class _SearchDialog extends StatefulWidget {
  const _SearchDialog({required this.onOpenDetails});
  final ValueChanged<Map<String, dynamic>> onOpenDetails;
  @override
  State<_SearchDialog> createState() => _SearchDialogState();
}

class _SearchDialogState extends State<_SearchDialog> {
  final TextEditingController _controller = TextEditingController();
  late final Future<List<Map<String, dynamic>>> _catalogue = _loadCatalogue();

  Future<List<Map<String, dynamic>>> _loadType(String type) async {
    if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) return [];
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.getUrl(Uri.parse('$base/api/app/unified-catalog?type=$type'));
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
      final response = await request.close().timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return [];
      final decoded = jsonDecode(await response.transform(utf8.decoder).join());
      final raw = decoded is Map ? decoded['items'] : null;
      if (raw is! List) return [];
      return raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
    } catch (_) {
      return [];
    } finally {
      client.close(force: true);
    }
  }

  Future<List<Map<String, dynamic>>> _loadCatalogue() async {
    final results = await Future.wait([_loadType('movie'), _loadType('show')]);
    return [...results[0], ...results[1]];
  }

  String? _image(Map<String, dynamic> item) {
    final poster = (item['posterUrl'] ?? '').toString();
    return poster.isEmpty ? null : poster;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 700;
    return Dialog(
      backgroundColor: const Color(0xFF151515),
      insetPadding: EdgeInsets.symmetric(horizontal: wide ? 48 : 12, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 760, maxHeight: MediaQuery.sizeOf(context).height * 0.82),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(child: Text('Rechercher', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900))),
                  IconButton(tooltip: 'Fermer', onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Films, séries, titres…',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _controller.text.isEmpty
                      ? null
                      : IconButton(tooltip: 'Effacer', onPressed: () { _controller.clear(); setState(() {}); }, icon: const Icon(Icons.close)),
                  filled: true,
                  fillColor: const Color(0xFF252525),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: _catalogue,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: _red));
                    }
                    if (snapshot.hasError || snapshot.data == null || snapshot.data!.isEmpty) {
                      return const Center(
                        child: Text('Aucun catalogue disponible. Activez un add-on compatible.', textAlign: TextAlign.center, style: TextStyle(color: _muted)),
                      );
                    }
                    final query = _controller.text.trim().toLowerCase();
                    if (query.isEmpty) {
                      return const Center(child: Text('Saisissez un titre pour rechercher dans les add-ons.', style: TextStyle(color: _muted)));
                    }
                    final results = snapshot.data!.where((item) {
                      final title = (item['title'] ?? '').toString().toLowerCase();
                      final summary = (item['summary'] ?? '').toString().toLowerCase();
                      return title.contains(query) || summary.contains(query);
                    }).take(60).toList();
                    if (results.isEmpty) {
                      return const Center(child: Text('Aucun résultat trouvé.', style: TextStyle(color: _muted)));
                    }
                    return ListView.separated(
                      itemCount: results.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFF303030)),
                      itemBuilder: (context, index) {
                        final item = results[index];
                        final image = _image(item);
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(vertical: 5),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: SizedBox(
                              width: 48,
                              height: 68,
                              child: image == null
                                  ? const ColoredBox(color: _surface, child: Icon(Icons.movie_outlined, color: _muted))
                                  : CachedNetworkImage(imageUrl: image, fit: BoxFit.cover, errorWidget: (_, __, ___) => const ColoredBox(color: _surface)),
                            ),
                          ),
                          title: Text((item['title'] ?? 'Sans titre').toString(), maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text([
                            if ((item['year'] ?? '').toString().isNotEmpty) item['year'].toString(),
                            (item['type'] ?? '').toString() == 'show' ? 'Série' : 'Film',
                          ].join(' • '), style: const TextStyle(color: _muted)),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => widget.onOpenDetails(item),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}



class _ProfileManagerDialog extends StatefulWidget {
  const _ProfileManagerDialog();
  @override
  State<_ProfileManagerDialog> createState() => _ProfileManagerDialogState();
}

class _ProfileManagerDialogState extends State<_ProfileManagerDialog> {
  late Future<Map<String, dynamic>> _future = _profileRequest('GET');
  bool _busy = false;

  Future<void> _refresh() async {
    setState(() => _future = _profileRequest('GET'));
    await _future;
  }

  Future<void> _createProfile() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Nouveau profil'),
        content: TextField(controller: controller, autofocus: true, maxLength: 32, decoration: const InputDecoration(labelText: 'Nom du profil')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Créer')),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty) return;
    setState(() => _busy = true);
    try {
      await _profileRequest('POST', data: {'displayName': name});
      await _refresh();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _renameProfile(Map<String, dynamic> profile) async {
    final controller = TextEditingController(text: (profile['display_name'] ?? '').toString());
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Renommer le profil'),
        content: TextField(controller: controller, autofocus: true, maxLength: 32, decoration: const InputDecoration(labelText: 'Nom du profil')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Enregistrer')),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty) return;
    setState(() => _busy = true);
    try {
      await _profileRequest('PATCH', profileKey: profile['profile_key'].toString(), data: {'displayName': name});
      await _refresh();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteProfile(Map<String, dynamic> profile) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Supprimer ce profil ?'),
        content: Text('Le profil « ${profile['display_name']} », ses favoris et son historique seront supprimés de cet appareil.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _busy = true);
    try {
      await _profileRequest('DELETE', profileKey: profile['profile_key'].toString());
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getString('active_profile_key') == profile['profile_key']) {
        await prefs.setString('active_profile_key', 'default');
      }
      await _refresh();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _selectProfile(Map<String, dynamic> profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('active_profile_key', profile['profile_key'].toString());
    await prefs.setString('active_profile_name', profile['display_name'].toString());
    if (mounted) {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(SnackBar(content: Text('Profil actif : ${profile['display_name']}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _surface,
      title: const Text('Choisir un profil'),
      content: SizedBox(
        width: 420,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator(color: _red)));
            if (snapshot.hasError) return Column(mainAxisSize: MainAxisSize.min, children: [
              Text(snapshot.error.toString()),
              TextButton(onPressed: _refresh, child: const Text('Réessayer')),
            ]);
            final raw = snapshot.data?['profiles'];
            final profiles = raw is List ? raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList() : <Map<String, dynamic>>[];
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final profile in profiles)
                  FutureBuilder<String>(
                    future: _getActiveProfileKey(),
                    builder: (context, activeSnapshot) {
                      final key = profile['profile_key'].toString();
                      final active = activeSnapshot.data == key;
                      return ListTile(
                        enabled: !_busy,
                        leading: CircleAvatar(backgroundColor: active ? _red : const Color(0xFF343434), child: Icon(profile['is_default'] == true ? Icons.person : Icons.face)),
                        title: Text((profile['display_name'] ?? 'Profil').toString()),
                        subtitle: Text(active ? 'Profil actuel' : (profile['is_default'] == true ? 'Principal' : 'Profil de cet appareil')),
                        onTap: () => _selectProfile(profile),
                        trailing: PopupMenuButton<String>(
                          enabled: !_busy,
                          onSelected: (action) {
                            if (action == 'rename') _renameProfile(profile);
                            if (action == 'delete') _deleteProfile(profile);
                          },
                          itemBuilder: (_) => [
                            const PopupMenuItem(value: 'rename', child: Text('Renommer')),
                            if (profile['is_default'] != true) const PopupMenuItem(value: 'delete', child: Text('Supprimer')),
                          ],
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 8),
                Align(alignment: Alignment.centerLeft, child: Text('Maximum : ${snapshot.data?['maxProfiles'] ?? 6} profils sur cet appareil.', style: const TextStyle(color: _muted, fontSize: 12))),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : _refresh, child: const Text('Actualiser')),
        FilledButton.icon(onPressed: _busy ? null : _createProfile, icon: const Icon(Icons.add), label: const Text('Ajouter')),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer')),
      ],
    );
  }
}

class _AppSettingsDialog extends StatefulWidget {
  const _AppSettingsDialog();
  @override
  State<_AppSettingsDialog> createState() => _AppSettingsDialogState();
}

class _AppSettingsDialogState extends State<_AppSettingsDialog> {
  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      final saved = prefs.getInt('player_controls_hide_delay') ?? 4;
      if (mounted && {3, 4, 6, 8}.contains(saved)) _playerControlsHideDelaySeconds.value = saved;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _surface,
      title: const Text('Paramètres de l’application'),
      content: ValueListenableBuilder<int>(
        valueListenable: _playerControlsHideDelaySeconds,
        builder: (context, seconds, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Lecteur vidéo', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text('Délai avant le masquage automatique des commandes pendant la lecture.', style: TextStyle(color: _muted)),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: seconds,
              decoration: const InputDecoration(labelText: 'Masquer les commandes après'),
              items: const [
                DropdownMenuItem(value: 3, child: Text('3 secondes')),
                DropdownMenuItem(value: 4, child: Text('4 secondes')),
                DropdownMenuItem(value: 6, child: Text('6 secondes')),
                DropdownMenuItem(value: 8, child: Text('8 secondes')),
              ],
              onChanged: (value) async {
                if (value == null) return;
                _playerControlsHideDelaySeconds.value = value;
                final prefs = await SharedPreferences.getInstance();
                await prefs.setInt('player_controls_hide_delay', value);
              },
            ),
            const SizedBox(height: 14),
            const Text('La qualité vidéo, les pistes audio et les sous-titres dépendent des options réellement proposées par le flux.', style: TextStyle(color: _muted, fontSize: 12)),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer'))],
    );
  }
}

class IptvPlaylistPage extends StatefulWidget {
  const IptvPlaylistPage({super.key});
  @override
  State<IptvPlaylistPage> createState() => _IptvPlaylistPageState();
}

class _IptvPlaylistPageState extends State<IptvPlaylistPage> {
  static const _storageKey = 'ultimate_stream_iptv_channels_v1';
  final TextEditingController _search = TextEditingController();
  List<Map<String, String>> _channels = [];
  String _group = 'Tous';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _channels = decoded.whereType<Map>().map((item) =>
            item.map((key, value) => MapEntry(key.toString(), value.toString()))).toList();
        }
      }
    } catch (_) {
      _error = 'La playlist enregistrée est illisible. Vous pouvez en importer une nouvelle.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _importPlaylist() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['m3u', 'm3u8'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.single;
      final bytes = file.bytes ?? (file.path != null ? await File(file.path!).readAsBytes() : null);
      if (bytes == null || bytes.isEmpty) throw Exception('Le fichier est vide ou inaccessible.');
      if (bytes.length > 5 * 1024 * 1024) throw Exception('La playlist dépasse la limite de 5 Mo.');
      final text = utf8.decode(bytes, allowMalformed: true);
      final parsed = parseM3uPlaylist(text);
      if (parsed.isEmpty) throw Exception('Aucune chaîne valide trouvée dans ce fichier M3U.');
      final named = parsed.map((channel) => {
        ...channel,
        'playlist': file.name,
      }).toList();
      final prefs = await SharedPreferences.getInstance();
      final combined = [..._channels, ...named];
      final unique = <String, Map<String, String>>{};
      for (final channel in combined) {
        unique['${channel['url']}'] = channel;
      }
      final next = unique.values.take(10000).toList();
      await prefs.setString(_storageKey, jsonEncode(next));
      if (!mounted) return;
      setState(() {
        _channels = next;
        _group = 'Tous';
        _error = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${parsed.length} chaînes importées depuis ${file.name}.')));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))));
    }
  }

  Future<void> _clearPlaylist() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Effacer les chaînes ?'),
        content: const Text('Toutes les chaînes importées sur cet appareil seront supprimées.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Effacer')),
        ],
      ),
    );
    if (confirmed != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    if (mounted) setState(() { _channels = []; _group = 'Tous'; });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groups = <String>{'Tous', ..._channels.map((item) => item['group'] ?? '').where((value) => value.isNotEmpty)}.toList()
      ..sort((a, b) => a == 'Tous' ? -1 : b == 'Tous' ? 1 : a.compareTo(b));
    final query = _search.text.trim().toLowerCase();
    final filtered = _channels.where((channel) {
      final matchesGroup = _group == 'Tous' || channel['group'] == _group;
      final matchesQuery = query.isEmpty ||
        (channel['title'] ?? '').toLowerCase().contains(query) ||
        (channel['group'] ?? '').toLowerCase().contains(query);
      return matchesGroup && matchesQuery;
    }).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Playlists IPTV'),
        actions: [
          IconButton(tooltip: 'Importer une playlist M3U', onPressed: _importPlaylist, icon: const Icon(Icons.playlist_add_rounded)),
          if (_channels.isNotEmpty) IconButton(tooltip: 'Effacer les chaînes', onPressed: _clearPlaylist, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: _loading
        ? const Center(child: CircularProgressIndicator(color: _red))
        : Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(children: [
                Expanded(child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Rechercher une chaîne…',
                    filled: true,
                    fillColor: _surface,
                    border: OutlineInputBorder(borderSide: BorderSide.none),
                  ),
                )),
                const SizedBox(width: 10),
                IconButton.filled(onPressed: _importPlaylist, tooltip: 'Importer M3U', icon: const Icon(Icons.add)),
              ]),
            ),
            if (_channels.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(children: [
                  Expanded(child: Text('${_channels.length} chaînes enregistrées sur cet appareil', style: const TextStyle(color: _muted, fontSize: 12))),
                  DropdownButton<String>(
                    value: groups.contains(_group) ? _group : 'Tous',
                    items: groups.map((group) => DropdownMenuItem(value: group, child: Text(group, overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (value) => setState(() => _group = value ?? 'Tous'),
                  ),
                ]),
              ),
            Expanded(
              child: _channels.isEmpty
                ? Center(child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.live_tv_outlined, size: 56, color: _red),
                      const SizedBox(height: 14),
                      const Text('Aucune playlist importée', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      const Text('Importez un fichier .m3u ou .m3u8 depuis votre appareil. Les chaînes seront conservées localement.', textAlign: TextAlign.center, style: TextStyle(color: _muted, height: 1.5)),
                      const SizedBox(height: 16),
                      FilledButton.icon(onPressed: _importPlaylist, icon: const Icon(Icons.upload_file), label: const Text('Importer une playlist')),
                    ]),
                  ))
                : filtered.isEmpty
                  ? const Center(child: Text('Aucune chaîne ne correspond à votre recherche.', style: TextStyle(color: _muted)))
                  : FocusTraversalGroup(
                      policy: OrderedTraversalPolicy(),
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.white12),
                        itemBuilder: (context, index) {
                          final channel = filtered[index];
                          final logo = channel['logo'] ?? '';
                          return ListTile(
                            autofocus: index == 0,
                            leading: SizedBox(
                              width: 52, height: 42,
                              child: logo.startsWith('https://')
                                ? CachedNetworkImage(imageUrl: logo, fit: BoxFit.contain, errorWidget: (_, __, ___) => const Icon(Icons.live_tv))
                                : const Icon(Icons.live_tv, color: _red, size: 30),
                            ),
                            title: Text(channel['title'] ?? 'Chaîne', maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text([
                              if ((channel['group'] ?? '').isNotEmpty) channel['group']!,
                              if ((channel['playlist'] ?? '').isNotEmpty) channel['playlist']!,
                            ].join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis),
                            trailing: const Icon(Icons.play_circle_outline_rounded, color: _red),
                            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                              builder: (_) => _DirectSourcePlayerPage(url: channel['url']!, title: channel['title'] ?? 'Chaîne IPTV'),
                            )),
                          );
                        },
                      ),
                    ),
            ),
          ]),
    );
  }
}

), '');
  final suffix = profileKey == null ? '' : '/${Uri.encodeComponent(profileKey)}';
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.openUrl(method, Uri.parse('$base/api/app/profiles$suffix'));
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set('X-Installation-Id', await _getInstallationId());
    request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    if (data != null) {
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(data));
    }
    final response = await request.close().timeout(const Duration(seconds: 20));
    final decoded = jsonDecode(await response.transform(utf8.decoder).join());
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(decoded is Map ? decoded['error'] ?? 'Gestion des profils impossible.' : 'Gestion des profils impossible.');
    }
    return decoded is Map ? Map<String, dynamic>.from(decoded) : <String, dynamic>{};
  } finally {
    client.close(force: true);
  }
}

Future<Map<String, dynamic>> _favoriteRequest(String method, {Map<String, dynamic>? data, String? itemId, String? type}) async {
  if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) throw Exception('Configuration de l’API Ultimate Stream absente.');
  final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
  final uri = Uri.parse('$base/api/app/favorites').replace(queryParameters: method == 'DELETE' ? {'itemId': itemId ?? '', 'type': type ?? ''} : null);
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.openUrl(method, uri);
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    if (data != null) { request.headers.contentType = ContentType.json; request.write(jsonEncode(data)); }
    final response = await request.close().timeout(const Duration(seconds: 20));
    final decoded = jsonDecode(await response.transform(utf8.decoder).join());
    if (response.statusCode < 200 || response.statusCode >= 300) throw Exception(decoded is Map ? decoded['error'] ?? 'Erreur des favoris.' : 'Erreur des favoris.');
    if (decoded is! Map) return <String, dynamic>{};
    return Map<String, dynamic>.from(decoded);
  } finally { client.close(force: true); }
}

Future<List<Map<String, dynamic>>> _loadFavorites() async {
  final response = await _favoriteRequest('GET');
  final raw = response['items'];
  return raw is List ? raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList() : <Map<String, dynamic>>[];
}

Future<Map<String, dynamic>> _fetchAppJson(String path) async {
  if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) {
    throw Exception("L’API Ultimate Stream n’est pas configurée.");
  }
  final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.getUrl(Uri.parse('$base$path'));
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    final response = await request.close().timeout(const Duration(seconds: 20));
    final body = await response.transform(utf8.decoder).join();
    final decoded = jsonDecode(body);
    if (response.statusCode != 200) {
      throw Exception(decoded is Map ? decoded['error'] ?? 'Erreur de service.' : 'Erreur de service.');
    }
    if (decoded is! Map) throw Exception('Réponse du service invalide.');
    return Map<String, dynamic>.from(decoded);
  } finally {
    client.close(force: true);
  }
}


class _AddonsSettingsDialog extends StatefulWidget {
  const _AddonsSettingsDialog();
  @override
  State<_AddonsSettingsDialog> createState() => _AddonsSettingsDialogState();
}

class _AddonsSettingsDialogState extends State<_AddonsSettingsDialog> {
  late Future<Map<String, dynamic>> _future = _fetchAppJson('/api/app/sources');
  final Set<String> _busy = {};

  Future<void> _toggle(String sourceId, bool enabled) async {
    setState(() => _busy.add(sourceId));
    try {
      final result = await _postAppJson('/api/app/sources/preferences', {
        'sourceId': sourceId, 'enabled': enabled,
      });
      if (result['enabled'] == enabled) {
        setState(() => _future = _fetchAppJson('/api/app/sources'));
      }
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _busy.remove(sourceId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _surface,
      title: const Text('Paramètres · Add-ons'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 460,
            child: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator(color: _red)));
            }
            if (snapshot.hasError) return Text('Impossible de charger les add-ons : ${snapshot.error}');
            final raw = snapshot.data?['sources'];
            final sources = raw is List ? raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : <Map<String, dynamic>>[];
            if (sources.isEmpty) {
              return const Text('Aucun add-on installé pour le moment. Les extensions autorisées seront ajoutées depuis le panneau d’administration, puis apparaîtront ici.');
            }
            return SizedBox(
              height: 360,
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: sources.length,
                separatorBuilder: (_, __) => const Divider(color: Colors.white12),
                itemBuilder: (context, index) {
                  final source = sources[index];
                  final id = (source['sourceId'] ?? '').toString();
                  final enabled = source['enabled'] == true;
                  return SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text((source['name'] ?? id).toString()),
                    subtitle: Text('Version ${source['version'] ?? '—'} · ${source['status'] ?? 'installé'}'),
                    value: enabled,
                    activeThumbColor: _red,
                    onChanged: _busy.contains(id) ? null : (value) => _toggle(id, value),
                  );
                },
              ),
            );
            },
          ),
          ),
          const SizedBox(height: 12),
          const Text('This product uses the TMDB API but is not endorsed or certified by TMDB.', style: TextStyle(color: _muted, fontSize: 11)),
        ],
      ),
      actions: [
        TextButton(onPressed: () => setState(() => _future = _fetchAppJson('/api/app/sources')), child: const Text('Actualiser')),
        FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer')),
      ],
    );
  }
}

Future<Map<String, dynamic>> _postAppJson(String path, Map<String, dynamic> data) async {
  if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) throw Exception('Configuration de l’API absente.');
  final base = _apiBaseUrl.endsWith('/') ? _apiBaseUrl.substring(0, _apiBaseUrl.length - 1) : _apiBaseUrl;
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.postUrl(Uri.parse('$base$path'));
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.contentType = ContentType.json;
    request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    request.write(jsonEncode(data));
    final response = await request.close().timeout(const Duration(seconds: 20));
    final decoded = jsonDecode(await response.transform(utf8.decoder).join());
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(decoded is Map ? decoded['error'] ?? 'Enregistrement impossible.' : 'Enregistrement impossible.');
    }
    return decoded is Map ? Map<String, dynamic>.from(decoded) : <String, dynamic>{};
  } finally { client.close(force: true); }
}

void _openDetailsPage(BuildContext context, Map<String, dynamic> item) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _UnifiedDetailsSheet(item: item)));
}

class _UnifiedDetailsSheet extends StatefulWidget {
  const _UnifiedDetailsSheet({required this.item});
  final Map<String, dynamic> item;
  @override
  State<_UnifiedDetailsSheet> createState() => _UnifiedDetailsSheetState();
}

class _UnifiedDetailsSheetState extends State<_UnifiedDetailsSheet> {
  late Future<Map<String, dynamic>> _future;
  bool _starting = false;
  bool _savingFavorite = false;
  final Map<int, Future<List<Map<String, dynamic>>>> _episodeFutures = {};

  Future<void> _saveToList(Map<String, dynamic> details) async {
    if (_savingFavorite) return;
    final rawId = details['tmdbId'] ?? widget.item['tmdbId'] ?? details['id'] ?? widget.item['id'];
    final itemId = rawId is num ? rawId.toInt().toString() : int.tryParse(rawId?.toString() ?? '')?.toString();
    final type = (widget.item['mediaType'] ?? details['mediaType']) == 'movie' || widget.item['type'] == 'movie' ? 'movie' : 'show';
    if (itemId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Identifiant du titre indisponible : impossible de l’ajouter à Ma liste.')));
      return;
    }
    setState(() => _savingFavorite = true);
    try {
      await _favoriteRequest('POST', data: {
        'itemId': itemId,
        'type': type,
        'title': (details['title'] ?? widget.item['title'] ?? 'Sans titre').toString(),
        'summary': (details['overview'] ?? details['summary'] ?? widget.item['summary'] ?? '').toString(),
        'year': (details['year'] ?? widget.item['year'] ?? '').toString(),
        'posterUrl': (details['posterUrl'] ?? widget.item['posterUrl'] ?? '').toString(),
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ajouté à Ma liste.')));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ajout impossible : $error')));
    } finally {
      if (mounted) setState(() => _savingFavorite = false);
    }
  }
  @override
  void initState() {
    super.initState();
    final id = widget.item['tmdbId'];
    final type = widget.item['mediaType'] == 'movie' ? 'movie' : 'tv';
    _future = id is num
        ? _fetchAppJson('/api/app/metadata/details?id=$id&type=$type')
        : Future.value(widget.item);
  }

  Future<List<Map<String, dynamic>>> _loadSeasonEpisodes(int seasonNumber) async {
    final id = widget.item['tmdbId'];
    if (id is! num) return [];
    final data = await _fetchAppJson('/api/app/metadata/season?id=$id&season=$seasonNumber');
    final raw = data['episodes'];
    return raw is List ? raw.whereType<Map>().map((episode) => Map<String, dynamic>.from(episode)).toList() : <Map<String, dynamic>>[];
  }

  Future<void> _play({int? seasonNumber, int? episodeNumber, String? episodeTitle}) async {
    setState(() => _starting = true);
    try {
      final tmdbId = widget.item['tmdbId'];
      if (tmdbId is! num) throw Exception('Identifiant TMDB indisponible pour ce titre.');
      final mediaType = widget.item['mediaType'] == 'movie' ? 'movie' : 'series';
      final episodeQuery = seasonNumber != null && episodeNumber != null
          ? '&season=$seasonNumber&episode=$episodeNumber'
          : '';
      final data = await _fetchAppJson('/api/app/source-playback-options?tmdbId=${tmdbId.toInt()}&type=$mediaType$episodeQuery');
      final raw = data['options'];
      final options = raw is List
          ? raw.whereType<Map>().map((entry) => Map<String, dynamic>.from(entry)).toList()
          : <Map<String, dynamic>>[];
      if (!mounted) return;
      if (options.isEmpty) {
        throw Exception('Aucun flux autorisé trouvé dans les add-ons activés.');
      }
      Map<String, dynamic>? selected;
      if (options.length == 1) {
        selected = options.first;
      } else {
        selected = await showDialog<Map<String, dynamic>>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: _surface,
            title: const Text('Choisir une source vidéo'),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final option in options)
                    ListTile(
                      leading: const Icon(Icons.play_circle_outline, color: _red),
                      title: Text((option['sourceName'] ?? 'Add-on').toString()),
                      subtitle: Text([
                        (option['quality'] ?? '').toString(),
                        (option['language'] ?? '').toString(),
                        (option['format'] ?? '').toString().toUpperCase(),
                      ].where((value) => value.isNotEmpty).join(' · ').isEmpty
                          ? 'Flux vidéo disponible'
                          : [
                              (option['quality'] ?? '').toString(),
                              (option['language'] ?? '').toString(),
                              (option['format'] ?? '').toString().toUpperCase(),
                            ].where((value) => value.isNotEmpty).join(' · ')),
                      onTap: () => Navigator.pop(dialogContext, option),
                    ),
                ],
              ),
            ),
          ),
        );
      }
      if (selected == null || !mounted) return;
      Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(
        builder: (_) => _DirectSourcePlayerPage(
          url: (selected!['url'] ?? '').toString(),
          title: (episodeTitle ?? widget.item['title'] ?? 'Lecture').toString(),
        ),
      ));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lecture indisponible : $error')));
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final backdrop = (item['backdropUrl'] ?? item['posterUrl'] ?? '').toString();
    final isSeries = item['mediaType'] != 'movie' && item['type'] == 'show';
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snapshot) {
            final details = snapshot.data ?? item;
            final title = (details['title'] ?? item['title'] ?? '').toString();
            final overview = (details['overview'] ?? details['summary'] ?? item['summary'] ?? 'Aucun résumé disponible.').toString();
            final cast = details['cast'] is List ? details['cast'] as List : const [];
            final seasons = details['seasons'] is List ? details['seasons'] as List : const [];
            final width = MediaQuery.of(context).size.width;
            final wide = width >= 850;
            final heroHeight = wide ? 570.0 : 510.0;
            return ListView(
              padding: EdgeInsets.zero,
              children: [
                SizedBox(
                  height: heroHeight,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (backdrop.isNotEmpty)
                        CachedNetworkImage(
                          imageUrl: backdrop,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          errorWidget: (_, __, ___) => const ColoredBox(color: _surface),
                        )
                      else
                        const ColoredBox(color: _surface),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: .58),
                              Colors.black.withValues(alpha: .12),
                              _background.withValues(alpha: .92),
                              _background,
                            ],
                            stops: const [0, .30, .78, 1],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        left: 12,
                        right: 12,
                        child: Row(
                          children: [
                            Material(
                              color: Colors.black.withValues(alpha: .48),
                              shape: const CircleBorder(),
                              child: IconButton(
                                tooltip: 'Retour',
                                onPressed: () => Navigator.of(context).maybePop(),
                                icon: const Icon(Icons.arrow_back_rounded),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text('ULTIMATE STREAM', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.8, fontSize: 13)),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1180),
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(wide ? 42 : 22, 20, wide ? 42 : 22, 28),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.circular(4)),
                                    child: Text(isSeries ? 'SÉRIE' : 'FILM', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    title,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: wide ? 48 : 34, height: 1.04, fontWeight: FontWeight.w900, letterSpacing: -.6, shadows: const [Shadow(color: Colors.black87, blurRadius: 18)]),
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 9,
                                    runSpacing: 8,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      if ((details['year'] ?? item['year'] ?? '').toString().isNotEmpty)
                                        _detailMeta(Icons.calendar_today_outlined, (details['year'] ?? item['year']).toString()),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  ConstrainedBox(
                                    constraints: BoxConstraints(maxWidth: wide ? 680 : 560),
                                    child: Text(overview, maxLines: wide ? 4 : 3, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white.withValues(alpha: .92), fontSize: wide ? 15 : 14, height: 1.55)),
                                  ),
                                  const SizedBox(height: 22),
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 10,
                                    children: [
                                      FilledButton.icon(
                                        style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 15), textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                                        onPressed: _starting ? null : _play,
                                        icon: _starting ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.play_arrow_rounded, size: 25),
                                        label: Text(_starting ? 'Recherche d’une source…' : 'Lecture'),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: _savingFavorite ? null : () => _saveToList(details),
                                        icon: _savingFavorite
                                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                                            : const Icon(Icons.bookmark_add_outlined),
                                        label: Text(_savingFavorite ? 'Ajout…' : 'Ma liste'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.white,
                                          side: const BorderSide(color: Colors.white54),
                                          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (snapshot.connectionState == ConnectionState.waiting) ...[
                                    const SizedBox(height: 16),
                                    const LinearProgressIndicator(color: _red),
                                  ],
                                  if (snapshot.hasError)
                                    Padding(padding: const EdgeInsets.only(top: 10), child: Text('Certaines informations ne sont pas disponibles pour le moment.', style: TextStyle(color: Colors.white.withValues(alpha: .7), fontSize: 12))),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(wide ? 42 : 20, 8, wide ? 42 : 20, 42),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (cast.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            const Text('Distribution', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 9,
                              runSpacing: 9,
                              children: [
                                for (final person in cast.take(12))
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                                    decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white.withValues(alpha: .06))),
                                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                                      Text((person['name'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
                                      if ((person['character'] ?? '').toString().isNotEmpty)
                                        Text((person['character'] ?? '').toString(), style: const TextStyle(color: _muted, fontSize: 12)),
                                    ]),
                                  ),
                              ],
                            ),
                          ],
                          if (seasons.isNotEmpty) ...[
                            const SizedBox(height: 30),
                            const Text('Épisodes et saisons', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 10),
                            for (final season in seasons)
                              Builder(builder: (context) {
                                final seasonNumber = (season['seasonNumber'] as num?)?.toInt() ?? 0;
                                final future = _episodeFutures[seasonNumber];
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(10)),
                                  child: ExpansionTile(
                                    shape: const RoundedRectangleBorder(),
                                    collapsedShape: const RoundedRectangleBorder(),
                                    title: Text((season['name'] ?? 'Saison').toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
                                    subtitle: Text('${season['episodeCount'] ?? 0} épisodes', style: const TextStyle(color: _muted)),
                                    onExpansionChanged: (expanded) {
                                      if (expanded && !_episodeFutures.containsKey(seasonNumber)) {
                                        setState(() => _episodeFutures[seasonNumber] = _loadSeasonEpisodes(seasonNumber));
                                      }
                                    },
                                    children: [
                                      if (future == null)
                                        const ListTile(title: Text('Ouvrez cette saison pour charger les épisodes.'))
                                      else
                                        FutureBuilder<List<Map<String, dynamic>>>(
                                          future: future,
                                          builder: (context, episodeSnapshot) {
                                            if (episodeSnapshot.connectionState != ConnectionState.done) return const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator(color: _red)));
                                            final episodes = episodeSnapshot.data ?? [];
                                            if (episodes.isEmpty) return const ListTile(title: Text('Aucun épisode disponible.'));
                                            return Column(children: [
                                              for (final episode in episodes)
                                                ListTile(
                                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                                                  leading: ClipRRect(
                                                    borderRadius: BorderRadius.circular(6),
                                                    child: episode['stillUrl'] == null
                                                        ? Container(width: 104, height: 60, color: _background, child: const Icon(Icons.play_circle_outline))
                                                        : CachedNetworkImage(imageUrl: episode['stillUrl'].toString(), width: 104, height: 60, fit: BoxFit.cover),
                                                  ),
                                                  title: Text('${episode['episodeNumber'] ?? ''}. ${episode['title'] ?? 'Épisode'}', style: const TextStyle(fontWeight: FontWeight.w700)),
                                                  subtitle: Text((episode['overview'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted)),
                                                  trailing: IconButton(icon: const Icon(Icons.play_circle_fill_rounded, color: _red, size: 30), onPressed: () => _play(seasonNumber: seasonNumber, episodeNumber: (episode['episodeNumber'] as num?)?.toInt(), episodeTitle: (episode['title'] ?? 'Épisode').toString())),
                                                ),
                                            ]);
                                          },
                                        ),
                                    ],
                                  ),
                                );
                              }),
                          ],
                          if (cast.isEmpty && seasons.isEmpty)
                            const Text('Les informations complémentaires ne sont pas disponibles.', style: TextStyle(color: _muted)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _detailMeta(IconData icon, String label) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 15, color: Colors.white70),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
    ]);
  }

}

class _DirectSourcePlayerPage extends StatefulWidget {
  const _DirectSourcePlayerPage({required this.url, required this.title});
  final String url;
  final String title;

  @override
  State<_DirectSourcePlayerPage> createState() => _DirectSourcePlayerPageState();
}

class _DirectSourcePlayerPageState extends State<_DirectSourcePlayerPage> {
  late final Player _player = Player(
    configuration: const PlayerConfiguration(
      bufferSize: 64 * 1024 * 1024,
      protocolWhitelist: [
        'http', 'https', 'tcp', 'tls', 'crypto',
        'rtmp', 'rtmps', 'rtsp', 'udp', 'rtp', 'srt', 'rist',
      ],
    ),
  );
  late final VideoController _controller = VideoController(_player);
  String? _error;
  bool _opening = true;
  bool _controlsVisible = true;
  double _speed = 1.0;
  int _attempt = 0;
  Timer? _hideControlsTimer;
  bool _isSeekingPlayback = false;
  Duration _pendingSeekPosition = Duration.zero;

  @override
  void initState() {
    super.initState();
    _enterFullscreen();
    _openSource();
  }

  Future<void> _enterFullscreen() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  Future<void> _restoreSystemUi() async {
    _hideControlsTimer?.cancel();
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  String _streamTypeLabel() {
    final uri = Uri.tryParse(widget.url);
    final path = (uri?.path ?? '').toLowerCase();
    final extension = path.contains('.') ? path.split('.').last : '';
    const labels = <String, String>{
      'm3u8': 'HLS / M3U8', 'm3u': 'Playlist M3U', 'ts': 'MPEG-TS',
      'mpd': 'MPEG-DASH', 'mp4': 'MP4', 'm4v': 'M4V',
      'mkv': 'Matroska', 'mov': 'QuickTime', 'webm': 'WebM',
      'flv': 'FLV', 'avi': 'AVI', 'mp3': 'Audio MP3',
      'aac': 'Audio AAC', 'm4a': 'Audio M4A', 'ogg': 'Audio OGG',
      'opus': 'Audio Opus',
    };
    if (labels.containsKey(extension)) return labels[extension]!;
    switch (uri?.scheme.toLowerCase()) {
      case 'rtmp':
      case 'rtmps': return 'RTMP';
      case 'rtsp': return 'RTSP';
      case 'udp':
      case 'rtp': return 'Transport UDP/RTP';
      case 'srt': return 'SRT';
      case 'rist': return 'RIST';
      default: return 'Flux réseau automatique';
    }
  }

  bool _isSupportedNetworkUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null || !uri.hasAuthority || uri.host.isEmpty) return false;
    return const {
      'http', 'https', 'rtmp', 'rtmps', 'rtsp', 'udp', 'rtp', 'srt', 'rist',
    }.contains(uri.scheme.toLowerCase());
  }

  Future<void> _openSource() async {
    if (!_isSupportedNetworkUrl(widget.url)) {
      if (mounted) {
        setState(() {
          _opening = false;
          _error = 'Adresse de flux invalide ou protocole réseau non pris en charge.';
          _controlsVisible = true;
        });
      }
      return;
    }
    final attempt = ++_attempt;
    if (mounted) setState(() { _opening = true; _error = null; _controlsVisible = true; });
    try {
      // Stop the previous session before retrying or switching the source.
      await _player.stop();
      if (!mounted || attempt != _attempt) return;
      await _player.open(Media(widget.url.trim())).timeout(
        const Duration(seconds: 35),
        onTimeout: () => throw TimeoutException('Le flux ne répond pas après 35 secondes.'),
      );
      if (mounted && attempt == _attempt) {
        setState(() => _opening = false);
        _scheduleControlsHide();
      }
    } catch (error) {
      if (attempt == _attempt) {
        try {
          await _player.stop();
        } catch (_) {
          // Keep the original playback error for the user.
        }
      }
      if (mounted && attempt == _attempt) {
        final message = error is TimeoutException
            ? 'Le flux ne répond pas après 35 secondes. Vérifie la source ou réessaie.'
            : error.toString();
        setState(() { _opening = false; _error = message; _controlsVisible = true; });
      }
    }
  }

  String _formatPlaybackTime(Duration value) {
    final totalSeconds = value.inSeconds < 0 ? 0 : value.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$mm:$ss' : '$mm:$ss';
  }

  void _beginPlaybackSeek(double value) {
    _hideControlsTimer?.cancel();
    setState(() {
      _isSeekingPlayback = true;
      _pendingSeekPosition = Duration(milliseconds: value.round());
      _controlsVisible = true;
    });
  }

  void _updatePlaybackSeek(double value) {
    setState(() {
      _pendingSeekPosition = Duration(milliseconds: value.round());
    });
  }

  Future<void> _finishPlaybackSeek(double value) async {
    final target = Duration(milliseconds: value.round());
    setState(() {
      _pendingSeekPosition = target;
      _isSeekingPlayback = false;
    });
    try {
      await _player.seek(target);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cette source ne permet pas de déplacer la lecture.')),
        );
      }
    }
    _scheduleControlsHide();
  }

  Widget _playbackTimeline() {
    return StreamBuilder<Duration>(
      stream: _player.stream.duration,
      initialData: _player.state.duration,
      builder: (context, durationSnapshot) {
        final duration = durationSnapshot.data ?? Duration.zero;
        if (duration <= Duration.zero) return const SizedBox.shrink();
        return StreamBuilder<Duration>(
          stream: _player.stream.position,
          initialData: _player.state.position,
          builder: (context, positionSnapshot) {
            final livePosition = positionSnapshot.data ?? Duration.zero;
            final position = _isSeekingPlayback ? _pendingSeekPosition : livePosition;
            final maxMs = duration.inMilliseconds.toDouble();
            final value = position.inMilliseconds.toDouble().clamp(0.0, maxMs);
            return Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: _red,
                      inactiveTrackColor: Colors.white30,
                      thumbColor: _red,
                      overlayColor: _red.withValues(alpha: 0.18),
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                    ),
                    child: Slider(
                      min: 0,
                      max: maxMs,
                      value: value,
                      onChangeStart: _beginPlaybackSeek,
                      onChanged: _updatePlaybackSeek,
                      onChangeEnd: _finishPlaybackSeek,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_formatPlaybackTime(position),
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                      Text(_formatPlaybackTime(duration),
                        style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _scheduleControlsHide() {
    _hideControlsTimer?.cancel();
    if (!_controlsVisible || _opening || _error != null) return;
    _hideControlsTimer = Timer(Duration(seconds: _playerControlsHideDelaySeconds.value), () {
      if (mounted && _player.state.playing) setState(() => _controlsVisible = false);
    });
  }

  void _showControls() {
    if (!_controlsVisible) {
      setState(() => _controlsVisible = true);
    }
    _scheduleControlsHide();
  }

  Future<void> _togglePlayback() async {
    if (_player.state.playing) {
      await _player.pause();
      _hideControlsTimer?.cancel();
      if (mounted) setState(() => _controlsVisible = true);
    } else {
      await _player.play();
      _showControls();
    }
  }

  Future<void> _chooseSpeed() async {
    const speeds = <double>[0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0];
    final selected = await showModalBottomSheet<double>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(padding: EdgeInsets.all(18), child: Text('Vitesse de lecture', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          for (final speed in speeds)
            ListTile(
              leading: Icon(speed == _speed ? Icons.check_circle : Icons.speed, color: speed == _speed ? _red : Colors.white70),
              title: Text(speed == 1.0 ? 'Normale' : '$speed×'),
              onTap: () => Navigator.pop(context, speed),
            ),
        ],
      )),
    );
    if (selected == null || !mounted) return;
    await _player.setRate(selected);
    if (mounted) setState(() => _speed = selected);
    _showControls();
  }

  String _trackLabel(dynamic track, String fallback) {
    final title = (track.title ?? '').toString().trim();
    final language = (track.language ?? '').toString().trim();
    if (title.isNotEmpty) return title;
    if (language.isNotEmpty) return language.toUpperCase();
    if (track.id == 'auto') return fallback;
    if (track.id == 'no') return 'Désactivé';
    return 'Piste ${track.id}';
  }

  Future<void> _chooseAudioTrack() async {
    final tracks = _player.state.tracks.audio;
    if (!mounted) return;
    if (tracks.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aucune autre langue audio proposée par cette source.')));
      _showControls();
      return;
    }
    final selected = await showModalBottomSheet<AudioTrack>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(padding: EdgeInsets.all(18), child: Text('Langue audio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          for (final track in tracks)
            ListTile(
              leading: const Icon(Icons.volume_up_rounded),
              title: Text(_trackLabel(track, 'Automatique')),
              onTap: () => Navigator.pop(context, track),
            ),
        ],
      )),
    );
    if (selected != null) await _player.setAudioTrack(selected);
    _showControls();
  }

  Future<void> _chooseSubtitleTrack() async {
    final tracks = _player.state.tracks.subtitle.toList();
    if (!tracks.any((track) => track.id == 'no')) tracks.insert(0, SubtitleTrack.no());
    if (!mounted) return;
    final selected = await showModalBottomSheet<SubtitleTrack>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(padding: EdgeInsets.all(18), child: Text('Sous-titres', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          for (final track in tracks)
            ListTile(
              leading: Icon(track.id == 'no' ? Icons.closed_caption_disabled : Icons.closed_caption, color: track.id == 'no' ? Colors.white70 : _red),
              title: Text(track.id == 'no' ? 'Désactivés' : _trackLabel(track, 'Automatique')),
              trailing: _player.state.track.subtitle.id == track.id ? const Icon(Icons.check_circle, color: _red) : null,
              onTap: () => Navigator.pop(context, track),
            ),
        ],
      )),
    );
    if (selected != null) await _player.setSubtitleTrack(selected);
    _showControls();
  }

  @override
  void dispose() {
    _attempt++;
    _hideControlsTimer?.cancel();
    _player.dispose();
    _restoreSystemUi();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLive = RegExp(r'\\b(live|direct)\\b', caseSensitive: false).hasMatch(widget.title);
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _showControls,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Video(
              controller: _controller,
              controls: (state) => const SizedBox.shrink(),
            ),
            if (_opening)
              const ColoredBox(
                color: Color(0x88000000),
                child: Center(child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(width: 40, height: 40, child: CircularProgressIndicator(color: _red, strokeWidth: 3)),
                    SizedBox(height: 14),
                    Text('Connexion au flux…', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                  ],
                )),
              ),
            if (_error != null)
              ColoredBox(
                color: const Color(0xDD000000),
                child: Center(child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.wifi_off_rounded, color: _red, size: 46),
                    const SizedBox(height: 12),
                    const Text('Lecture indisponible', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 18),
                    FilledButton.icon(onPressed: _openSource, icon: const Icon(Icons.refresh_rounded), label: const Text('Réessayer')),
                  ]),
                )),
              ),
            if (_controlsVisible && _error == null)
              DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xB8000000), Colors.transparent, Colors.transparent, Color(0xD9000000)], stops: [0, 0.28, 0.58, 1]),
                ),
                child: SafeArea(child: Column(children: [
                  Row(children: [
                    IconButton(
                      tooltip: 'Retour',
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800))),
                    if (isLive)
                      Container(margin: const EdgeInsets.only(right: 14), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.circular(5)), child: const Text('● LIVE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900))),
                    if (!isLive)
                      Padding(padding: const EdgeInsets.only(right: 14), child: Text(_streamTypeLabel(), style: const TextStyle(color: Colors.white70, fontSize: 11))),
                  ]),
                  const Spacer(),
                  Center(
                    child: StreamBuilder<bool>(
                      stream: _player.stream.playing,
                      initialData: _player.state.playing,
                      builder: (context, snapshot) => IconButton(
                        iconSize: 68,
                        onPressed: _togglePlayback,
                        icon: Icon(snapshot.data == true ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded, color: Colors.white),
                      ),
                    ),
                  ),
                  const Spacer(),
                  _playbackTimeline(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _fullscreenAction(Icons.audiotrack_rounded, 'Audio', _chooseAudioTrack),
                        _fullscreenAction(Icons.closed_caption_rounded, 'Sous-titres', _chooseSubtitleTrack),
                        _fullscreenAction(Icons.speed_rounded, _speed == 1 ? 'Vitesse' : '$_speed×', _chooseSpeed),
                        _fullscreenAction(Icons.refresh_rounded, 'Recharger', _openSource),
                      ],
                    ),
                  ),
                ])),
              ),
            if (!_opening && _error == null)
              StreamBuilder<bool>(
                stream: _player.stream.buffering,
                initialData: false,
                builder: (context, snapshot) => snapshot.data == true
                    ? const Stack(
                        children: [
                          Align(
                            alignment: Alignment.topCenter,
                            child: LinearProgressIndicator(
                              minHeight: 3,
                              color: _red,
                              backgroundColor: Colors.white12,
                            ),
                          ),
                          Center(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Color(0xB8000000),
                                borderRadius: BorderRadius.all(Radius.circular(12)),
                              ),
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 19,
                                      height: 19,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: _red,
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'Reconnexion au flux…',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _fullscreenAction(IconData icon, String label, VoidCallback onPressed) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 19, color: Colors.white),
      label: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
      style: TextButton.styleFrom(backgroundColor: Colors.black45, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
    );
  }
}

class _WelcomeHero extends StatelessWidget {
  const _WelcomeHero();
  @override Widget build(BuildContext context) => Container(width: double.infinity, height: 340, margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF64151C), Color(0xFF211012), Color(0xFF090909)])),
    child: const Padding(padding: EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('ULTIMATE STREAM', style: TextStyle(color: _red, fontWeight: FontWeight.w900, letterSpacing: 2)), SizedBox(height: 12),
      Text('Tout votre divertissement.\nAu même endroit.', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, height: 1.05)),
      SizedBox(height: 12), Text('Films et séries de votre bibliothèque personnelle.', style: TextStyle(color: Colors.white70)),
    ])));
}

class _StreamingHero extends StatelessWidget {
  const _StreamingHero({
    required this.item,
    required this.imageUrl,
    required this.onDetails,
    required this.onExplore,
  });

  final Map<String, dynamic> item;
  final String? imageUrl;
  final VoidCallback onDetails;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 850;
    final heroHeight = wide ? 560.0 : 470.0;
    final posterUrl = (item['posterUrl'] ?? '').toString();
    final imageHeaders = posterUrl.isNotEmpty && imageUrl == posterUrl
        ? null
        : {'Authorization': 'Bearer $_apiKey'};
    final title = (item['title'] ?? 'À découvrir').toString();
    final summary = (item['summary'] ?? '').toString();
    final year = (item['year'] ?? '').toString();
    final type = (item['type'] ?? item['mediaType'] ?? '').toString();
    final metadata = [
      if (year.isNotEmpty) year,
      if (type == 'movie' || type == 'film') 'Film',
      if (type == 'show' || type == 'tv') 'Série',
    ];

    return SizedBox(
      height: heroHeight,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl != null)
            CachedNetworkImage(
              imageUrl: imageUrl!,
              httpHeaders: imageHeaders,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorWidget: (_, __, ___) =>
                  const ColoredBox(color: _surface),
            )
          else
            const ColoredBox(color: _surface),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x99000000),
                  Color(0x16000000),
                  Color(0xF5080808),
                ],
                stops: [0, 0.42, 1],
              ),
            ),
          ),
          Positioned(
            left: wide ? 56 : 22,
            right: wide ? 56 : 22,
            bottom: wide ? 54 : 30,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 4,
                        height: 16,
                        decoration: BoxDecoration(
                          color: _red,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 9),
                      const Text(
                        'ULTIMATE STREAM  •  À LA UNE',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: wide ? 46 : 32,
                      height: 1.02,
                      fontWeight: FontWeight.w900,
                      shadows: const [
                        Shadow(color: Colors.black, blurRadius: 16),
                      ],
                    ),
                  ),
                  if (metadata.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      metadata.join('  •  '),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  if (summary.isNotEmpty) ...[
                    const SizedBox(height: 9),
                    Text(
                      summary,
                      maxLines: wide ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        height: 1.4,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: onDetails,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Voir le titre'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 13,
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: onExplore,
                        icon: const Icon(Icons.grid_view_rounded),
                        label: const Text('Explorer'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white54),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 13,
                          ),
                        ),
                      ),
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

class _PosterRail extends StatelessWidget {
  const _PosterRail({
    required this.title,
    required this.items,
    required this.imageFor,
    required this.onTap,
  });

  final String title;
  final List<Map<String, dynamic>> items;
  final String? Function(Map<String, dynamic>) imageFor;
  final ValueChanged<Map<String, dynamic>> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text(
              title,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 205,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 11),
              itemBuilder: (context, index) {
                final item = items[index];
                final image = imageFor(item);
                final posterUrl = (item['posterUrl'] ?? '').toString();
                return SizedBox(
                  width: 128,
                  child: InkWell(
                    onTap: () => onTap(item),
                    borderRadius: BorderRadius.circular(7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(7),
                            child: SizedBox(
                              width: double.infinity,
                              child: image == null
                                  ? Container(
                                      color: _surface,
                                      child: const Icon(
                                        Icons.movie_outlined,
                                        color: _muted,
                                      ),
                                    )
                                  : CachedNetworkImage(
                                      imageUrl: image,
                                      httpHeaders: posterUrl.isNotEmpty
                                          ? null
                                          : {'Authorization': 'Bearer $_apiKey'},
                                      fit: BoxFit.cover,
                                      placeholder: (_, __) =>
                                          Container(color: _surface),
                                      errorWidget: (_, __, ___) =>
                                          Container(color: _surface),
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          (item['title'] ?? '').toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ExploreCard extends StatelessWidget {
  const _ExploreCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 292,
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Ink(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colors,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, size: 30, color: Colors.white),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key, required this.title, required this.subtitle, required this.icon, required this.message});
  final String title;
  final String subtitle;
  final IconData icon;
  final String message;
  @override State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  late Future<List<Map<String, dynamic>>> _favorites;
  @override void initState() { super.initState(); _favorites = _loadFavorites(); }
  Future<void> _refresh() async { final next = _loadFavorites(); setState(() => _favorites = next); await next; }
  @override Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _favorites, builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator(color: _red));
      }
      if (snapshot.hasError) {
        return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.cloud_off_outlined, size: 48, color: _red),
        const SizedBox(height: 12),
        Text(snapshot.error.toString().replaceFirst('Exception: ', ''), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Réessayer')),
        ]));
      }
      final items = snapshot.data ?? [];
      if (items.isEmpty) {
        return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(widget.icon, size: 58, color: _red),
        const SizedBox(height: 16),
        Text(widget.title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text('Votre liste est vide. Ajoutez un film ou une série depuis sa fiche.', style: TextStyle(color: _muted), textAlign: TextAlign.center),
        ]));
      }
      return RefreshIndicator(color: _red, onRefresh: _refresh, child: ListView.separated(
        padding: const EdgeInsets.all(16), itemCount: items.length,
        separatorBuilder: (_, __) => const Divider(color: Color(0xFF303030)),
        itemBuilder: (context, index) {
          final item = items[index];
          return ListTile(
            leading: SizedBox(width: 54, height: 76, child: (item['poster_url'] ?? '').toString().isEmpty
              ? const Icon(Icons.bookmark, color: _red)
              : CachedNetworkImage(
                  imageUrl: (item['poster_url'] ?? '').toString(), fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => const Icon(Icons.bookmark, color: _red),
                )),
            title: Text((item['title'] ?? 'Sans titre').toString()),
            subtitle: Text((item['year'] ?? '').toString()),
            trailing: IconButton(
              tooltip: 'Retirer de Ma liste',
              icon: const Icon(Icons.bookmark_remove_outlined),
              onPressed: () async {
                try {
                  await _favoriteRequest('DELETE', itemId: (item['item_id'] ?? '').toString(), type: (item['item_type'] ?? '').toString());
                  await _refresh();
                } catch (error) {
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
                }
              },
            ),
            onTap: () => _openDetailsPage(context, {
              'id': item['item_id'],
              'tmdbId': int.tryParse((item['item_id'] ?? '').toString()),
              'mediaType': item['item_type'] == 'movie' ? 'movie' : 'tv',
              'type': item['item_type'],
              'title': item['title'],
              'year': item['year'],
              'summary': item['summary'],
              'posterUrl': item['poster_url'],
            }),
          );
        },
      ));
    });
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'U',
          style: TextStyle(
            color: _red,
            fontSize: 32,
            fontWeight: FontWeight.w900,
            height: 1,
          ),
        ),
        if (!compact) ...[
          const SizedBox(width: 7),
          const Text(
            'ULTIMATE STREAM',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.7,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }
}


class SportsPage extends StatefulWidget {
  const SportsPage({super.key});
  @override
  State<SportsPage> createState() => _SportsPageState();
}

class _SportsPageState extends State<SportsPage> {
  int _section = 0;
  String _genre = '';
  late Future<Map<String, dynamic>> _catalog;

  static const _sections = ['En direct', 'Résumés', 'Découvrir'];
  static const _sports = [
    'Football', 'Cricket', 'Basketball', 'Motorsport', 'Moto', 'Esports', 'Tennis', 'Baseball',
    'Hockey', 'Rugby', 'American Football', 'MMA', 'Golf', 'Darts',
    'Premier League', 'Championship', 'Serie A', 'LaLiga', 'Bundesliga',
    'Ligue 1', 'FA Cup', 'Champions League', 'Europa League',
    'UEFA Nations League', 'DFB Cup',
  ];

  @override
  void initState() {
    super.initState();
    _catalog = _loadCatalog();
  }

  Future<Map<String, dynamic>> _loadCatalog() {
    final query = <String, String>{'section': ['live', 'highlights', 'discover'][_section]};
    if (_genre.isNotEmpty) query['genre'] = _genre;
    final path = Uri(path: '/api/app/sports/catalog', queryParameters: query).toString();
    return _fetchAppJson(path);
  }

  void _selectSection(int index) {
    setState(() {
      _section = index;
      _genre = '';
      _catalog = _loadCatalog();
    });
  }

  Future<void> _filterGenre(String genre) async {
    setState(() {
      _genre = _genre == genre ? '' : genre;
      _catalog = _loadCatalog();
    });
  }

  Future<void> _openSportsItem(Map<String, dynamic> item) async {
    try {
      final sourceId = (item['sourceId'] ?? '').toString();
      final itemId = (item['sourceItemId'] ?? '').toString();
      final mediaType = (item['mediaType'] ?? '').toString();
      final query = Uri(queryParameters: {'sourceId': sourceId, 'itemId': itemId, 'type': mediaType}).query;
      final result = await _fetchAppJson('/api/app/sports/streams?$query');
      final raw = result['streams'];
      final streams = raw is List ? raw.whereType<Map>().map((entry) => Map<String, dynamic>.from(entry)).toList() : <Map<String, dynamic>>[];
      if (!mounted) return;
      if (streams.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aucun flux HTTPS direct disponible pour cet événement.')));
        return;
      }
      Map<String, dynamic>? selected = streams.first;
      if (streams.length > 1) {
        selected = await showModalBottomSheet<Map<String, dynamic>>(
          context: context,
          backgroundColor: _surface,
          builder: (context) => SafeArea(child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(padding: EdgeInsets.all(18), child: Text('Choisir une source', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
              for (final stream in streams)
                ListTile(
                  leading: const Icon(Icons.play_circle_outline, color: _red),
                  title: Text((stream['title'] ?? 'Flux vidéo').toString()),
                  subtitle: Text([stream['quality'], stream['language']].where((value) => value != null && value.toString().isNotEmpty).join(' · ')),
                  onTap: () => Navigator.pop(context, stream),
                ),
            ],
          )),
        );
      }
      if (selected == null || !mounted) return;
      final mediaUrl = (selected['url'] ?? '').toString();
      if (!mediaUrl.startsWith('https://')) throw Exception('URL vidéo HTTPS invalide.');
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _DirectSourcePlayerPage(
        url: mediaUrl,
        title: (item['title'] ?? 'Ultimate Sports').toString(),
      )));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lecture indisponible : $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return RefreshIndicator(
      color: _red,
      onRefresh: () async => setState(() => _catalog = _loadCatalog()),
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('sports-page'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(compact ? 16 : 34, 24, compact ? 16 : 34, 36),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(compact ? 20 : 30),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(colors: [Color(0xFF351014), Color(0xFF171717), Color(0xFF101820)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(children: [Icon(Icons.sports_soccer_rounded, color: _red, size: 25), SizedBox(width: 9), Text('ULTIMATE SPORTS', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w800, letterSpacing: 1.5))]),
              const SizedBox(height: 14),
              Text('Le sport, en direct et en vidéo', style: TextStyle(fontSize: compact ? 25 : 34, fontWeight: FontWeight.w900, color: Colors.white)),
              const SizedBox(height: 8),
              const Text('Matchs, chaînes sportives, résumés et temps forts réunis dans un seul espace.', style: TextStyle(color: Colors.white70, height: 1.5)),
            ]),
          ),
          const SizedBox(height: 22),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < _sections.length; i++)
              ChoiceChip(
                label: Text(_sections[i]), selected: _section == i,
                onSelected: (_) => _selectSection(i),
                selectedColor: _red.withValues(alpha: .24),
                side: BorderSide(color: _section == i ? _red : Colors.white12),
                labelStyle: TextStyle(color: Colors.white, fontWeight: _section == i ? FontWeight.w800 : FontWeight.w500),
              ),
          ]),
          if (_section != 0) ...[
            const SizedBox(height: 18),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final sport in _sports)
                FilterChip(
                  label: Text(sport), selected: _genre == sport,
                  onSelected: (_) => _filterGenre(sport),
                  selectedColor: _red.withValues(alpha: .24),
                  checkmarkColor: Colors.white,
                ),
            ]),
          ],
          const SizedBox(height: 24),
          Row(children: [
            Icon(_section == 0 ? Icons.sensors_rounded : _section == 1 ? Icons.video_library_outlined : Icons.explore_outlined, color: _red),
            const SizedBox(width: 10),
            Expanded(child: Text(_genre.isNotEmpty ? _genre : _sections[_section], style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800))),
            IconButton(tooltip: 'Actualiser', onPressed: () => setState(() => _catalog = _loadCatalog()), icon: const Icon(Icons.refresh)),
          ]),
          const SizedBox(height: 12),
          FutureBuilder<Map<String, dynamic>>(
            future: _catalog,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(42), child: Center(child: CircularProgressIndicator(color: _red)));
              if (snapshot.hasError) return _sportsMessage(Icons.cloud_off_outlined, 'Impossible de charger les événements sportifs.', snapshot.error.toString());
              final raw = snapshot.data?['items'];
              final items = raw is List ? raw.whereType<Map>().map((entry) => Map<String, dynamic>.from(entry)).toList() : <Map<String, dynamic>>[];
              if (items.isEmpty) return _sportsMessage(Icons.sports_outlined, 'Aucun contenu dans cette section.', 'Vérifie que les add-ons sportifs sont installés et activés dans le panneau d’administration puis dans Paramètres → Add-ons.');
              final width = MediaQuery.sizeOf(context).width;
              final columns = width >= 1200 ? 5 : width >= 850 ? 4 : width >= 560 ? 3 : 2;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: columns, crossAxisSpacing: 12, mainAxisSpacing: 16, childAspectRatio: _section == 1 ? 1.18 : .82),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final poster = (item['backdropUrl'] ?? item['posterUrl'] ?? '').toString();
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _openSportsItem(item),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: Stack(fit: StackFit.expand, children: [
                          if (poster.isNotEmpty) CachedNetworkImage(imageUrl: poster, fit: BoxFit.cover, errorWidget: (_, __, ___) => const ColoredBox(color: _surface, child: Icon(Icons.sports, color: _muted)))
                          else const ColoredBox(color: _surface, child: Icon(Icons.sports, color: _muted, size: 34)),
                          if (_section == 0) const Positioned(left: 8, top: 8, child: DecoratedBox(decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.all(Radius.circular(4))), child: Padding(padding: EdgeInsets.symmetric(horizontal: 7, vertical: 4), child: Text('SPORT', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900))))),
                          const Positioned(right: 7, bottom: 7, child: CircleAvatar(radius: 16, backgroundColor: Color(0xCC000000), child: Icon(Icons.play_arrow_rounded, color: Colors.white))),
                        ]),
                      )),
                      const SizedBox(height: 8),
                      Text((item['title'] ?? 'Événement sportif').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                      const SizedBox(height: 3),
                      Text((item['sourceName'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted, fontSize: 11)),
                    ]),
                  );
                },
              );
            },
          ),
        ]),
      ),
    );
  }

  Widget _sportsMessage(IconData icon, String title, String message) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white10)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 30, color: Colors.white70),
      const SizedBox(height: 12),
      Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 7),
      Text(message, style: const TextStyle(color: _muted, height: 1.5)),
    ]),
  );
}

class SourceCatalogPage extends StatefulWidget {
  const SourceCatalogPage({super.key, required this.title, required this.type, required this.emptyMessage});
  final String title;
  final String type;
  final String emptyMessage;
  @override
  State<SourceCatalogPage> createState() => _SourceCatalogPageState();
}

class _SourceCatalogPageState extends State<SourceCatalogPage> {
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _items = [];
  int _page = 0;
  int _totalPages = 1;
  bool _loading = true;
  bool _loadingMore = false;
  Object? _error;
  bool _hasLoaded = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadFirstPage();
  }

  @override
  void didUpdateWidget(covariant SourceCatalogPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.type != widget.type) _loadFirstPage();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _loadingMore || _loading) return;
    if (_scrollController.position.extentAfter < 700) _loadNextPage();
  }

  Future<Map<String, dynamic>> _requestPage(int page) async {
    if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) throw const _CatalogConfigurationException();
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.parse('$base/api/app/unified-catalog').replace(queryParameters: {'type': widget.type, 'page': '$page'});
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
    try {
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
      final response = await request.close().timeout(const Duration(seconds: 35));
      final body = await response.transform(utf8.decoder).join();
      dynamic decoded;
      try { decoded = jsonDecode(body); } catch (_) {
        throw Exception('Réponse invalide du catalogue TMDB (HTTP ${response.statusCode}).');
      }
      if (response.statusCode != 200) {
        final message = decoded is Map ? (decoded['error'] ?? decoded['message']) : null;
        throw Exception(message?.toString() ?? 'Catalogue TMDB indisponible (HTTP ${response.statusCode}).');
      }
      if (decoded is! Map || decoded['items'] is! List) throw Exception('Réponse du catalogue TMDB sans liste de titres.');
      return Map<String, dynamic>.from(decoded);
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _loadFirstPage() async {
    setState(() { _loading = true; _loadingMore = false; _error = null; _items.clear(); _page = 0; _totalPages = 1; _hasLoaded = false; });
    try {
      final result = await _requestPage(1);
      if (!mounted) return;
      final raw = result['items'] as List;
      setState(() {
        _items.addAll(raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)));
        _page = (result['page'] as num?)?.toInt() ?? 1;
        _totalPages = (result['totalPages'] as num?)?.toInt() ?? 1;
        _loading = false;
        _hasLoaded = true;
      });
    } catch (error) {
      if (mounted) setState(() { _error = error; _loading = false; _hasLoaded = true; });
    }
  }

  Future<void> _loadNextPage() async {
    if (_loadingMore || _loading || _page >= _totalPages) return;
    setState(() => _loadingMore = true);
    try {
      final result = await _requestPage(_page + 1);
      if (!mounted) return;
      final existing = _items.map((item) => item['metadataId']?.toString()).whereType<String>().toSet();
      final raw = result['items'] as List;
      final incoming = raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item))
          .where((item) => !existing.contains(item['metadataId']?.toString())).toList();
      setState(() {
        _items.addAll(incoming);
        _page = (result['page'] as num?)?.toInt() ?? _page + 1;
        _totalPages = (result['totalPages'] as num?)?.toInt() ?? _totalPages;
        _loadingMore = false;
      });
    } catch (error) {
      if (mounted) setState(() { _loadingMore = false; _error = error; });
    }
  }

  void _refresh() => _loadFirstPage();

  @override
  Widget build(BuildContext context) {
    if (_loading && _items.isEmpty) return const Center(child: CircularProgressIndicator(color: _red));
    if (_error != null && _items.isEmpty) {
      final missingConfig = _error is _CatalogConfigurationException;
      return Center(child: Padding(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(missingConfig ? Icons.settings_outlined : Icons.cloud_off_outlined, size: 54, color: _red),
            const SizedBox(height: 18),
            Text(widget.title, style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(missingConfig ? widget.emptyMessage : _error.toString().replaceFirst('Exception: ', ''),
              textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, height: 1.5)),
            if (!missingConfig) ...[const SizedBox(height: 18), FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Réessayer'))],
          ],
        )),
      ));
    }
    if (_hasLoaded && _items.isEmpty) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.movie_filter_outlined, size: 52, color: _muted),
        const SizedBox(height: 14),
        Text('Aucun contenu trouvé', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 28), child: Text(
          'Le catalogue TMDB n’a renvoyé aucun titre. Les add-ons servent à trouver les flux vidéo après avoir choisi un film ou une série.',
          textAlign: TextAlign.center, style: TextStyle(color: _muted))),
        const SizedBox(height: 16),
        FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Actualiser')),
      ]));
    }
    return RefreshIndicator(
      onRefresh: _loadFirstPage,
      color: _red,
      child: GridView.builder(
        key: PageStorageKey<String>('catalog-${widget.type}'),
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 190, mainAxisExtent: 285, crossAxisSpacing: 14, mainAxisSpacing: 18),
        itemCount: _items.length + (_loadingMore || _page < _totalPages ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= _items.length) {
            if (_error != null) return Center(child: TextButton.icon(onPressed: _loadNextPage, icon: const Icon(Icons.refresh), label: const Text('Réessayer')));
            return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(color: _red)));
          }
          final item = _items[index];
          final title = (item['title'] ?? 'Sans titre').toString();
          final year = item['year']?.toString() ?? '';
          final poster = (item['posterUrl'] ?? '').toString();
          return InkWell(
            onTap: () => _openDetailsPage(context, item),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: SizedBox(width: double.infinity, child: poster.isEmpty
                  ? Container(color: _surface, child: const Icon(Icons.movie_outlined, size: 42, color: _muted))
                  : CachedNetworkImage(imageUrl: poster, fit: BoxFit.cover, fadeInDuration: Duration.zero,
                      placeholder: (_, __) => Container(color: _surface),
                      errorWidget: (_, __, ___) => Container(color: _surface, child: const Icon(Icons.broken_image_outlined, color: _muted, size: 38))),
              ))),
              const SizedBox(height: 8),
              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
              if (year.isNotEmpty) Text(year, style: const TextStyle(color: _muted, fontSize: 12)),
            ]),
          );
        },
      ),
    );
  }
}

class _CatalogConfigurationException implements Exception {
  const _CatalogConfigurationException();
}

class _SearchDialog extends StatefulWidget {
  const _SearchDialog({required this.onOpenDetails});
  final ValueChanged<Map<String, dynamic>> onOpenDetails;
  @override
  State<_SearchDialog> createState() => _SearchDialogState();
}

class _SearchDialogState extends State<_SearchDialog> {
  final TextEditingController _controller = TextEditingController();
  late final Future<List<Map<String, dynamic>>> _catalogue = _loadCatalogue();

  Future<List<Map<String, dynamic>>> _loadType(String type) async {
    if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) return [];
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.getUrl(Uri.parse('$base/api/app/unified-catalog?type=$type'));
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
      final response = await request.close().timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return [];
      final decoded = jsonDecode(await response.transform(utf8.decoder).join());
      final raw = decoded is Map ? decoded['items'] : null;
      if (raw is! List) return [];
      return raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
    } catch (_) {
      return [];
    } finally {
      client.close(force: true);
    }
  }

  Future<List<Map<String, dynamic>>> _loadCatalogue() async {
    final results = await Future.wait([_loadType('movie'), _loadType('show')]);
    return [...results[0], ...results[1]];
  }

  String? _image(Map<String, dynamic> item) {
    final poster = (item['posterUrl'] ?? '').toString();
    return poster.isEmpty ? null : poster;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 700;
    return Dialog(
      backgroundColor: const Color(0xFF151515),
      insetPadding: EdgeInsets.symmetric(horizontal: wide ? 48 : 12, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 760, maxHeight: MediaQuery.sizeOf(context).height * 0.82),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(child: Text('Rechercher', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900))),
                  IconButton(tooltip: 'Fermer', onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Films, séries, titres…',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _controller.text.isEmpty
                      ? null
                      : IconButton(tooltip: 'Effacer', onPressed: () { _controller.clear(); setState(() {}); }, icon: const Icon(Icons.close)),
                  filled: true,
                  fillColor: const Color(0xFF252525),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: _catalogue,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: _red));
                    }
                    if (snapshot.hasError || snapshot.data == null || snapshot.data!.isEmpty) {
                      return const Center(
                        child: Text('Aucun catalogue disponible. Activez un add-on compatible.', textAlign: TextAlign.center, style: TextStyle(color: _muted)),
                      );
                    }
                    final query = _controller.text.trim().toLowerCase();
                    if (query.isEmpty) {
                      return const Center(child: Text('Saisissez un titre pour rechercher dans les add-ons.', style: TextStyle(color: _muted)));
                    }
                    final results = snapshot.data!.where((item) {
                      final title = (item['title'] ?? '').toString().toLowerCase();
                      final summary = (item['summary'] ?? '').toString().toLowerCase();
                      return title.contains(query) || summary.contains(query);
                    }).take(60).toList();
                    if (results.isEmpty) {
                      return const Center(child: Text('Aucun résultat trouvé.', style: TextStyle(color: _muted)));
                    }
                    return ListView.separated(
                      itemCount: results.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFF303030)),
                      itemBuilder: (context, index) {
                        final item = results[index];
                        final image = _image(item);
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(vertical: 5),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: SizedBox(
                              width: 48,
                              height: 68,
                              child: image == null
                                  ? const ColoredBox(color: _surface, child: Icon(Icons.movie_outlined, color: _muted))
                                  : CachedNetworkImage(imageUrl: image, fit: BoxFit.cover, errorWidget: (_, __, ___) => const ColoredBox(color: _surface)),
                            ),
                          ),
                          title: Text((item['title'] ?? 'Sans titre').toString(), maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text([
                            if ((item['year'] ?? '').toString().isNotEmpty) item['year'].toString(),
                            (item['type'] ?? '').toString() == 'show' ? 'Série' : 'Film',
                          ].join(' • '), style: const TextStyle(color: _muted)),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => widget.onOpenDetails(item),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _AppSettingsDialog extends StatefulWidget {
  const _AppSettingsDialog();
  @override
  State<_AppSettingsDialog> createState() => _AppSettingsDialogState();
}

class _AppSettingsDialogState extends State<_AppSettingsDialog> {
  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      final saved = prefs.getInt('player_controls_hide_delay') ?? 4;
      if (mounted && {3, 4, 6, 8}.contains(saved)) _playerControlsHideDelaySeconds.value = saved;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _surface,
      title: const Text('Paramètres de l’application'),
      content: ValueListenableBuilder<int>(
        valueListenable: _playerControlsHideDelaySeconds,
        builder: (context, seconds, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Lecteur vidéo', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text('Délai avant le masquage automatique des commandes pendant la lecture.', style: TextStyle(color: _muted)),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: seconds,
              decoration: const InputDecoration(labelText: 'Masquer les commandes après'),
              items: const [
                DropdownMenuItem(value: 3, child: Text('3 secondes')),
                DropdownMenuItem(value: 4, child: Text('4 secondes')),
                DropdownMenuItem(value: 6, child: Text('6 secondes')),
                DropdownMenuItem(value: 8, child: Text('8 secondes')),
              ],
              onChanged: (value) async {
                if (value == null) return;
                _playerControlsHideDelaySeconds.value = value;
                final prefs = await SharedPreferences.getInstance();
                await prefs.setInt('player_controls_hide_delay', value);
              },
            ),
            const SizedBox(height: 14),
            const Text('La qualité vidéo, les pistes audio et les sous-titres dépendent des options réellement proposées par le flux.', style: TextStyle(color: _muted, fontSize: 12)),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer'))],
    );
  }
}

class IptvPlaylistPage extends StatefulWidget {
  const IptvPlaylistPage({super.key});
  @override
  State<IptvPlaylistPage> createState() => _IptvPlaylistPageState();
}

class _IptvPlaylistPageState extends State<IptvPlaylistPage> {
  static const _storageKey = 'ultimate_stream_iptv_channels_v1';
  final TextEditingController _search = TextEditingController();
  List<Map<String, String>> _channels = [];
  String _group = 'Tous';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _channels = decoded.whereType<Map>().map((item) =>
            item.map((key, value) => MapEntry(key.toString(), value.toString()))).toList();
        }
      }
    } catch (_) {
      _error = 'La playlist enregistrée est illisible. Vous pouvez en importer une nouvelle.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _importPlaylist() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['m3u', 'm3u8'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.single;
      final bytes = file.bytes ?? (file.path != null ? await File(file.path!).readAsBytes() : null);
      if (bytes == null || bytes.isEmpty) throw Exception('Le fichier est vide ou inaccessible.');
      if (bytes.length > 5 * 1024 * 1024) throw Exception('La playlist dépasse la limite de 5 Mo.');
      final text = utf8.decode(bytes, allowMalformed: true);
      final parsed = parseM3uPlaylist(text);
      if (parsed.isEmpty) throw Exception('Aucune chaîne valide trouvée dans ce fichier M3U.');
      final named = parsed.map((channel) => {
        ...channel,
        'playlist': file.name,
      }).toList();
      final prefs = await SharedPreferences.getInstance();
      final combined = [..._channels, ...named];
      final unique = <String, Map<String, String>>{};
      for (final channel in combined) {
        unique['${channel['url']}'] = channel;
      }
      final next = unique.values.take(10000).toList();
      await prefs.setString(_storageKey, jsonEncode(next));
      if (!mounted) return;
      setState(() {
        _channels = next;
        _group = 'Tous';
        _error = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${parsed.length} chaînes importées depuis ${file.name}.')));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))));
    }
  }

  Future<void> _clearPlaylist() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Effacer les chaînes ?'),
        content: const Text('Toutes les chaînes importées sur cet appareil seront supprimées.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Effacer')),
        ],
      ),
    );
    if (confirmed != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    if (mounted) setState(() { _channels = []; _group = 'Tous'; });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groups = <String>{'Tous', ..._channels.map((item) => item['group'] ?? '').where((value) => value.isNotEmpty)}.toList()
      ..sort((a, b) => a == 'Tous' ? -1 : b == 'Tous' ? 1 : a.compareTo(b));
    final query = _search.text.trim().toLowerCase();
    final filtered = _channels.where((channel) {
      final matchesGroup = _group == 'Tous' || channel['group'] == _group;
      final matchesQuery = query.isEmpty ||
        (channel['title'] ?? '').toLowerCase().contains(query) ||
        (channel['group'] ?? '').toLowerCase().contains(query);
      return matchesGroup && matchesQuery;
    }).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Playlists IPTV'),
        actions: [
          IconButton(tooltip: 'Importer une playlist M3U', onPressed: _importPlaylist, icon: const Icon(Icons.playlist_add_rounded)),
          if (_channels.isNotEmpty) IconButton(tooltip: 'Effacer les chaînes', onPressed: _clearPlaylist, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: _loading
        ? const Center(child: CircularProgressIndicator(color: _red))
        : Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(children: [
                Expanded(child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Rechercher une chaîne…',
                    filled: true,
                    fillColor: _surface,
                    border: OutlineInputBorder(borderSide: BorderSide.none),
                  ),
                )),
                const SizedBox(width: 10),
                IconButton.filled(onPressed: _importPlaylist, tooltip: 'Importer M3U', icon: const Icon(Icons.add)),
              ]),
            ),
            if (_channels.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(children: [
                  Expanded(child: Text('${_channels.length} chaînes enregistrées sur cet appareil', style: const TextStyle(color: _muted, fontSize: 12))),
                  DropdownButton<String>(
                    value: groups.contains(_group) ? _group : 'Tous',
                    items: groups.map((group) => DropdownMenuItem(value: group, child: Text(group, overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (value) => setState(() => _group = value ?? 'Tous'),
                  ),
                ]),
              ),
            Expanded(
              child: _channels.isEmpty
                ? Center(child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.live_tv_outlined, size: 56, color: _red),
                      const SizedBox(height: 14),
                      const Text('Aucune playlist importée', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      const Text('Importez un fichier .m3u ou .m3u8 depuis votre appareil. Les chaînes seront conservées localement.', textAlign: TextAlign.center, style: TextStyle(color: _muted, height: 1.5)),
                      const SizedBox(height: 16),
                      FilledButton.icon(onPressed: _importPlaylist, icon: const Icon(Icons.upload_file), label: const Text('Importer une playlist')),
                    ]),
                  ))
                : filtered.isEmpty
                  ? const Center(child: Text('Aucune chaîne ne correspond à votre recherche.', style: TextStyle(color: _muted)))
                  : FocusTraversalGroup(
                      policy: OrderedTraversalPolicy(),
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.white12),
                        itemBuilder: (context, index) {
                          final channel = filtered[index];
                          final logo = channel['logo'] ?? '';
                          return ListTile(
                            autofocus: index == 0,
                            leading: SizedBox(
                              width: 52, height: 42,
                              child: logo.startsWith('https://')
                                ? CachedNetworkImage(imageUrl: logo, fit: BoxFit.contain, errorWidget: (_, __, ___) => const Icon(Icons.live_tv))
                                : const Icon(Icons.live_tv, color: _red, size: 30),
                            ),
                            title: Text(channel['title'] ?? 'Chaîne', maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text([
                              if ((channel['group'] ?? '').isNotEmpty) channel['group']!,
                              if ((channel['playlist'] ?? '').isNotEmpty) channel['playlist']!,
                            ].join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis),
                            trailing: const Icon(Icons.play_circle_outline_rounded, color: _red),
                            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                              builder: (_) => _DirectSourcePlayerPage(url: channel['url']!, title: channel['title'] ?? 'Chaîne IPTV'),
                            )),
                          );
                        },
                      ),
                    ),
            ),
          ]),
    );
  }
}

), '');
  final query = method == 'DELETE' ? {'itemId': itemId ?? '', 'type': type ?? ''} : null;
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.openUrl(method, Uri.parse('$base/api/app/watch-state').replace(queryParameters: query));
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set('X-Installation-Id', await _getInstallationId());
    request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    if (data != null) { request.headers.contentType = ContentType.json; request.write(jsonEncode(data)); }
    final response = await request.close().timeout(const Duration(seconds: 20));
    final decoded = jsonDecode(await response.transform(utf8.decoder).join());
    if (response.statusCode < 200 || response.statusCode >= 300) throw Exception(decoded is Map ? decoded['error'] ?? 'Historique indisponible.' : 'Historique indisponible.');
    return decoded is Map ? Map<String, dynamic>.from(decoded) : <String, dynamic>{};
  } finally { client.close(force: true); }
}
Future<List<Map<String, dynamic>>> _loadFavorites() async {
  final response = await _favoriteRequest('GET');
  final raw = response['items'];
  return raw is List ? raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList() : <Map<String, dynamic>>[];
}

Future<Map<String, dynamic>> _fetchAppJson(String path) async {
  if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) {
    throw Exception("L’API Ultimate Stream n’est pas configurée.");
  }
  final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.getUrl(Uri.parse('$base$path'));
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    final response = await request.close().timeout(const Duration(seconds: 20));
    final body = await response.transform(utf8.decoder).join();
    final decoded = jsonDecode(body);
    if (response.statusCode != 200) {
      throw Exception(decoded is Map ? decoded['error'] ?? 'Erreur de service.' : 'Erreur de service.');
    }
    if (decoded is! Map) throw Exception('Réponse du service invalide.');
    return Map<String, dynamic>.from(decoded);
  } finally {
    client.close(force: true);
  }
}


class _AddonsSettingsDialog extends StatefulWidget {
  const _AddonsSettingsDialog();
  @override
  State<_AddonsSettingsDialog> createState() => _AddonsSettingsDialogState();
}

class _AddonsSettingsDialogState extends State<_AddonsSettingsDialog> {
  late Future<Map<String, dynamic>> _future = _fetchAppJson('/api/app/sources');
  final Set<String> _busy = {};

  Future<void> _toggle(String sourceId, bool enabled) async {
    setState(() => _busy.add(sourceId));
    try {
      final result = await _postAppJson('/api/app/sources/preferences', {
        'sourceId': sourceId, 'enabled': enabled,
      });
      if (result['enabled'] == enabled) {
        setState(() => _future = _fetchAppJson('/api/app/sources'));
      }
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _busy.remove(sourceId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _surface,
      title: const Text('Paramètres · Add-ons'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 460,
            child: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator(color: _red)));
            }
            if (snapshot.hasError) return Text('Impossible de charger les add-ons : ${snapshot.error}');
            final raw = snapshot.data?['sources'];
            final sources = raw is List ? raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : <Map<String, dynamic>>[];
            if (sources.isEmpty) {
              return const Text('Aucun add-on installé pour le moment. Les extensions autorisées seront ajoutées depuis le panneau d’administration, puis apparaîtront ici.');
            }
            return SizedBox(
              height: 360,
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: sources.length,
                separatorBuilder: (_, __) => const Divider(color: Colors.white12),
                itemBuilder: (context, index) {
                  final source = sources[index];
                  final id = (source['sourceId'] ?? '').toString();
                  final enabled = source['enabled'] == true;
                  return SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text((source['name'] ?? id).toString()),
                    subtitle: Text('Version ${source['version'] ?? '—'} · ${source['status'] ?? 'installé'}'),
                    value: enabled,
                    activeThumbColor: _red,
                    onChanged: _busy.contains(id) ? null : (value) => _toggle(id, value),
                  );
                },
              ),
            );
            },
          ),
          ),
          const SizedBox(height: 12),
          const Text('This product uses the TMDB API but is not endorsed or certified by TMDB.', style: TextStyle(color: _muted, fontSize: 11)),
        ],
      ),
      actions: [
        TextButton(onPressed: () => setState(() => _future = _fetchAppJson('/api/app/sources')), child: const Text('Actualiser')),
        FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer')),
      ],
    );
  }
}

Future<Map<String, dynamic>> _postAppJson(String path, Map<String, dynamic> data) async {
  if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) throw Exception('Configuration de l’API absente.');
  final base = _apiBaseUrl.endsWith('/') ? _apiBaseUrl.substring(0, _apiBaseUrl.length - 1) : _apiBaseUrl;
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.postUrl(Uri.parse('$base$path'));
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.contentType = ContentType.json;
    request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    request.write(jsonEncode(data));
    final response = await request.close().timeout(const Duration(seconds: 20));
    final decoded = jsonDecode(await response.transform(utf8.decoder).join());
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(decoded is Map ? decoded['error'] ?? 'Enregistrement impossible.' : 'Enregistrement impossible.');
    }
    return decoded is Map ? Map<String, dynamic>.from(decoded) : <String, dynamic>{};
  } finally { client.close(force: true); }
}

void _openDetailsPage(BuildContext context, Map<String, dynamic> item) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _UnifiedDetailsSheet(item: item)));
}

class _UnifiedDetailsSheet extends StatefulWidget {
  const _UnifiedDetailsSheet({required this.item});
  final Map<String, dynamic> item;
  @override
  State<_UnifiedDetailsSheet> createState() => _UnifiedDetailsSheetState();
}

class _UnifiedDetailsSheetState extends State<_UnifiedDetailsSheet> {
  late Future<Map<String, dynamic>> _future;
  bool _starting = false;
  bool _savingFavorite = false;
  final Map<int, Future<List<Map<String, dynamic>>>> _episodeFutures = {};

  Future<void> _saveToList(Map<String, dynamic> details) async {
    if (_savingFavorite) return;
    final rawId = details['tmdbId'] ?? widget.item['tmdbId'] ?? details['id'] ?? widget.item['id'];
    final itemId = rawId is num ? rawId.toInt().toString() : int.tryParse(rawId?.toString() ?? '')?.toString();
    final type = (widget.item['mediaType'] ?? details['mediaType']) == 'movie' || widget.item['type'] == 'movie' ? 'movie' : 'show';
    if (itemId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Identifiant du titre indisponible : impossible de l’ajouter à Ma liste.')));
      return;
    }
    setState(() => _savingFavorite = true);
    try {
      await _favoriteRequest('POST', data: {
        'itemId': itemId,
        'type': type,
        'title': (details['title'] ?? widget.item['title'] ?? 'Sans titre').toString(),
        'summary': (details['overview'] ?? details['summary'] ?? widget.item['summary'] ?? '').toString(),
        'year': (details['year'] ?? widget.item['year'] ?? '').toString(),
        'posterUrl': (details['posterUrl'] ?? widget.item['posterUrl'] ?? '').toString(),
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ajouté à Ma liste.')));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ajout impossible : $error')));
    } finally {
      if (mounted) setState(() => _savingFavorite = false);
    }
  }
  @override
  void initState() {
    super.initState();
    final id = widget.item['tmdbId'];
    final type = widget.item['mediaType'] == 'movie' ? 'movie' : 'tv';
    _future = id is num
        ? _fetchAppJson('/api/app/metadata/details?id=$id&type=$type')
        : Future.value(widget.item);
  }

  Future<List<Map<String, dynamic>>> _loadSeasonEpisodes(int seasonNumber) async {
    final id = widget.item['tmdbId'];
    if (id is! num) return [];
    final data = await _fetchAppJson('/api/app/metadata/season?id=$id&season=$seasonNumber');
    final raw = data['episodes'];
    return raw is List ? raw.whereType<Map>().map((episode) => Map<String, dynamic>.from(episode)).toList() : <Map<String, dynamic>>[];
  }

  Future<void> _play({int? seasonNumber, int? episodeNumber, String? episodeTitle}) async {
    setState(() => _starting = true);
    try {
      final tmdbId = widget.item['tmdbId'];
      if (tmdbId is! num) throw Exception('Identifiant TMDB indisponible pour ce titre.');
      final mediaType = widget.item['mediaType'] == 'movie' ? 'movie' : 'series';
      final episodeQuery = seasonNumber != null && episodeNumber != null
          ? '&season=$seasonNumber&episode=$episodeNumber'
          : '';
      final data = await _fetchAppJson('/api/app/source-playback-options?tmdbId=${tmdbId.toInt()}&type=$mediaType$episodeQuery');
      final raw = data['options'];
      final options = raw is List
          ? raw.whereType<Map>().map((entry) => Map<String, dynamic>.from(entry)).toList()
          : <Map<String, dynamic>>[];
      if (!mounted) return;
      if (options.isEmpty) {
        throw Exception('Aucun flux autorisé trouvé dans les add-ons activés.');
      }
      Map<String, dynamic>? selected;
      if (options.length == 1) {
        selected = options.first;
      } else {
        selected = await showDialog<Map<String, dynamic>>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: _surface,
            title: const Text('Choisir une source vidéo'),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final option in options)
                    ListTile(
                      leading: const Icon(Icons.play_circle_outline, color: _red),
                      title: Text((option['sourceName'] ?? 'Add-on').toString()),
                      subtitle: Text([
                        (option['quality'] ?? '').toString(),
                        (option['language'] ?? '').toString(),
                        (option['format'] ?? '').toString().toUpperCase(),
                      ].where((value) => value.isNotEmpty).join(' · ').isEmpty
                          ? 'Flux vidéo disponible'
                          : [
                              (option['quality'] ?? '').toString(),
                              (option['language'] ?? '').toString(),
                              (option['format'] ?? '').toString().toUpperCase(),
                            ].where((value) => value.isNotEmpty).join(' · ')),
                      onTap: () => Navigator.pop(dialogContext, option),
                    ),
                ],
              ),
            ),
          ),
        );
      }
      if (selected == null || !mounted) return;
      Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(
        builder: (_) => _DirectSourcePlayerPage(
          url: (selected!['url'] ?? '').toString(),
          title: (episodeTitle ?? widget.item['title'] ?? 'Lecture').toString(),
        ),
      ));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lecture indisponible : $error')));
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final backdrop = (item['backdropUrl'] ?? item['posterUrl'] ?? '').toString();
    final isSeries = item['mediaType'] != 'movie' && item['type'] == 'show';
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snapshot) {
            final details = snapshot.data ?? item;
            final title = (details['title'] ?? item['title'] ?? '').toString();
            final overview = (details['overview'] ?? details['summary'] ?? item['summary'] ?? 'Aucun résumé disponible.').toString();
            final cast = details['cast'] is List ? details['cast'] as List : const [];
            final seasons = details['seasons'] is List ? details['seasons'] as List : const [];
            final width = MediaQuery.of(context).size.width;
            final wide = width >= 850;
            final heroHeight = wide ? 570.0 : 510.0;
            return ListView(
              padding: EdgeInsets.zero,
              children: [
                SizedBox(
                  height: heroHeight,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (backdrop.isNotEmpty)
                        CachedNetworkImage(
                          imageUrl: backdrop,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          errorWidget: (_, __, ___) => const ColoredBox(color: _surface),
                        )
                      else
                        const ColoredBox(color: _surface),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: .58),
                              Colors.black.withValues(alpha: .12),
                              _background.withValues(alpha: .92),
                              _background,
                            ],
                            stops: const [0, .30, .78, 1],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        left: 12,
                        right: 12,
                        child: Row(
                          children: [
                            Material(
                              color: Colors.black.withValues(alpha: .48),
                              shape: const CircleBorder(),
                              child: IconButton(
                                tooltip: 'Retour',
                                onPressed: () => Navigator.of(context).maybePop(),
                                icon: const Icon(Icons.arrow_back_rounded),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text('ULTIMATE STREAM', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.8, fontSize: 13)),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1180),
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(wide ? 42 : 22, 20, wide ? 42 : 22, 28),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.circular(4)),
                                    child: Text(isSeries ? 'SÉRIE' : 'FILM', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    title,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: wide ? 48 : 34, height: 1.04, fontWeight: FontWeight.w900, letterSpacing: -.6, shadows: const [Shadow(color: Colors.black87, blurRadius: 18)]),
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 9,
                                    runSpacing: 8,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      if ((details['year'] ?? item['year'] ?? '').toString().isNotEmpty)
                                        _detailMeta(Icons.calendar_today_outlined, (details['year'] ?? item['year']).toString()),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  ConstrainedBox(
                                    constraints: BoxConstraints(maxWidth: wide ? 680 : 560),
                                    child: Text(overview, maxLines: wide ? 4 : 3, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white.withValues(alpha: .92), fontSize: wide ? 15 : 14, height: 1.55)),
                                  ),
                                  const SizedBox(height: 22),
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 10,
                                    children: [
                                      FilledButton.icon(
                                        style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 15), textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                                        onPressed: _starting ? null : _play,
                                        icon: _starting ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.play_arrow_rounded, size: 25),
                                        label: Text(_starting ? 'Recherche d’une source…' : 'Lecture'),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: _savingFavorite ? null : () => _saveToList(details),
                                        icon: _savingFavorite
                                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                                            : const Icon(Icons.bookmark_add_outlined),
                                        label: Text(_savingFavorite ? 'Ajout…' : 'Ma liste'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.white,
                                          side: const BorderSide(color: Colors.white54),
                                          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (snapshot.connectionState == ConnectionState.waiting) ...[
                                    const SizedBox(height: 16),
                                    const LinearProgressIndicator(color: _red),
                                  ],
                                  if (snapshot.hasError)
                                    Padding(padding: const EdgeInsets.only(top: 10), child: Text('Certaines informations ne sont pas disponibles pour le moment.', style: TextStyle(color: Colors.white.withValues(alpha: .7), fontSize: 12))),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(wide ? 42 : 20, 8, wide ? 42 : 20, 42),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (cast.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            const Text('Distribution', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 9,
                              runSpacing: 9,
                              children: [
                                for (final person in cast.take(12))
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                                    decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white.withValues(alpha: .06))),
                                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                                      Text((person['name'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
                                      if ((person['character'] ?? '').toString().isNotEmpty)
                                        Text((person['character'] ?? '').toString(), style: const TextStyle(color: _muted, fontSize: 12)),
                                    ]),
                                  ),
                              ],
                            ),
                          ],
                          if (seasons.isNotEmpty) ...[
                            const SizedBox(height: 30),
                            const Text('Épisodes et saisons', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 10),
                            for (final season in seasons)
                              Builder(builder: (context) {
                                final seasonNumber = (season['seasonNumber'] as num?)?.toInt() ?? 0;
                                final future = _episodeFutures[seasonNumber];
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(10)),
                                  child: ExpansionTile(
                                    shape: const RoundedRectangleBorder(),
                                    collapsedShape: const RoundedRectangleBorder(),
                                    title: Text((season['name'] ?? 'Saison').toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
                                    subtitle: Text('${season['episodeCount'] ?? 0} épisodes', style: const TextStyle(color: _muted)),
                                    onExpansionChanged: (expanded) {
                                      if (expanded && !_episodeFutures.containsKey(seasonNumber)) {
                                        setState(() => _episodeFutures[seasonNumber] = _loadSeasonEpisodes(seasonNumber));
                                      }
                                    },
                                    children: [
                                      if (future == null)
                                        const ListTile(title: Text('Ouvrez cette saison pour charger les épisodes.'))
                                      else
                                        FutureBuilder<List<Map<String, dynamic>>>(
                                          future: future,
                                          builder: (context, episodeSnapshot) {
                                            if (episodeSnapshot.connectionState != ConnectionState.done) return const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator(color: _red)));
                                            final episodes = episodeSnapshot.data ?? [];
                                            if (episodes.isEmpty) return const ListTile(title: Text('Aucun épisode disponible.'));
                                            return Column(children: [
                                              for (final episode in episodes)
                                                ListTile(
                                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                                                  leading: ClipRRect(
                                                    borderRadius: BorderRadius.circular(6),
                                                    child: episode['stillUrl'] == null
                                                        ? Container(width: 104, height: 60, color: _background, child: const Icon(Icons.play_circle_outline))
                                                        : CachedNetworkImage(imageUrl: episode['stillUrl'].toString(), width: 104, height: 60, fit: BoxFit.cover),
                                                  ),
                                                  title: Text('${episode['episodeNumber'] ?? ''}. ${episode['title'] ?? 'Épisode'}', style: const TextStyle(fontWeight: FontWeight.w700)),
                                                  subtitle: Text((episode['overview'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted)),
                                                  trailing: IconButton(icon: const Icon(Icons.play_circle_fill_rounded, color: _red, size: 30), onPressed: () => _play(seasonNumber: seasonNumber, episodeNumber: (episode['episodeNumber'] as num?)?.toInt(), episodeTitle: (episode['title'] ?? 'Épisode').toString())),
                                                ),
                                            ]);
                                          },
                                        ),
                                    ],
                                  ),
                                );
                              }),
                          ],
                          if (cast.isEmpty && seasons.isEmpty)
                            const Text('Les informations complémentaires ne sont pas disponibles.', style: TextStyle(color: _muted)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _detailMeta(IconData icon, String label) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 15, color: Colors.white70),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
    ]);
  }

}

class _DirectSourcePlayerPage extends StatefulWidget {
  const _DirectSourcePlayerPage({required this.url, required this.title});
  final String url;
  final String title;

  @override
  State<_DirectSourcePlayerPage> createState() => _DirectSourcePlayerPageState();
}

class _DirectSourcePlayerPageState extends State<_DirectSourcePlayerPage> {
  late final Player _player = Player(
    configuration: const PlayerConfiguration(
      bufferSize: 64 * 1024 * 1024,
      protocolWhitelist: [
        'http', 'https', 'tcp', 'tls', 'crypto',
        'rtmp', 'rtmps', 'rtsp', 'udp', 'rtp', 'srt', 'rist',
      ],
    ),
  );
  late final VideoController _controller = VideoController(_player);
  String? _error;
  bool _opening = true;
  bool _controlsVisible = true;
  double _speed = 1.0;
  int _attempt = 0;
  Timer? _hideControlsTimer;
  bool _isSeekingPlayback = false;
  Duration _pendingSeekPosition = Duration.zero;

  @override
  void initState() {
    super.initState();
    _enterFullscreen();
    _openSource();
  }

  Future<void> _enterFullscreen() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  Future<void> _restoreSystemUi() async {
    _hideControlsTimer?.cancel();
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  String _streamTypeLabel() {
    final uri = Uri.tryParse(widget.url);
    final path = (uri?.path ?? '').toLowerCase();
    final extension = path.contains('.') ? path.split('.').last : '';
    const labels = <String, String>{
      'm3u8': 'HLS / M3U8', 'm3u': 'Playlist M3U', 'ts': 'MPEG-TS',
      'mpd': 'MPEG-DASH', 'mp4': 'MP4', 'm4v': 'M4V',
      'mkv': 'Matroska', 'mov': 'QuickTime', 'webm': 'WebM',
      'flv': 'FLV', 'avi': 'AVI', 'mp3': 'Audio MP3',
      'aac': 'Audio AAC', 'm4a': 'Audio M4A', 'ogg': 'Audio OGG',
      'opus': 'Audio Opus',
    };
    if (labels.containsKey(extension)) return labels[extension]!;
    switch (uri?.scheme.toLowerCase()) {
      case 'rtmp':
      case 'rtmps': return 'RTMP';
      case 'rtsp': return 'RTSP';
      case 'udp':
      case 'rtp': return 'Transport UDP/RTP';
      case 'srt': return 'SRT';
      case 'rist': return 'RIST';
      default: return 'Flux réseau automatique';
    }
  }

  bool _isSupportedNetworkUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null || !uri.hasAuthority || uri.host.isEmpty) return false;
    return const {
      'http', 'https', 'rtmp', 'rtmps', 'rtsp', 'udp', 'rtp', 'srt', 'rist',
    }.contains(uri.scheme.toLowerCase());
  }

  Future<void> _openSource() async {
    if (!_isSupportedNetworkUrl(widget.url)) {
      if (mounted) {
        setState(() {
          _opening = false;
          _error = 'Adresse de flux invalide ou protocole réseau non pris en charge.';
          _controlsVisible = true;
        });
      }
      return;
    }
    final attempt = ++_attempt;
    if (mounted) setState(() { _opening = true; _error = null; _controlsVisible = true; });
    try {
      // Stop the previous session before retrying or switching the source.
      await _player.stop();
      if (!mounted || attempt != _attempt) return;
      await _player.open(Media(widget.url.trim())).timeout(
        const Duration(seconds: 35),
        onTimeout: () => throw TimeoutException('Le flux ne répond pas après 35 secondes.'),
      );
      if (mounted && attempt == _attempt) {
        setState(() => _opening = false);
        _scheduleControlsHide();
      }
    } catch (error) {
      if (attempt == _attempt) {
        try {
          await _player.stop();
        } catch (_) {
          // Keep the original playback error for the user.
        }
      }
      if (mounted && attempt == _attempt) {
        final message = error is TimeoutException
            ? 'Le flux ne répond pas après 35 secondes. Vérifie la source ou réessaie.'
            : error.toString();
        setState(() { _opening = false; _error = message; _controlsVisible = true; });
      }
    }
  }

  String _formatPlaybackTime(Duration value) {
    final totalSeconds = value.inSeconds < 0 ? 0 : value.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$mm:$ss' : '$mm:$ss';
  }

  void _beginPlaybackSeek(double value) {
    _hideControlsTimer?.cancel();
    setState(() {
      _isSeekingPlayback = true;
      _pendingSeekPosition = Duration(milliseconds: value.round());
      _controlsVisible = true;
    });
  }

  void _updatePlaybackSeek(double value) {
    setState(() {
      _pendingSeekPosition = Duration(milliseconds: value.round());
    });
  }

  Future<void> _finishPlaybackSeek(double value) async {
    final target = Duration(milliseconds: value.round());
    setState(() {
      _pendingSeekPosition = target;
      _isSeekingPlayback = false;
    });
    try {
      await _player.seek(target);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cette source ne permet pas de déplacer la lecture.')),
        );
      }
    }
    _scheduleControlsHide();
  }

  Widget _playbackTimeline() {
    return StreamBuilder<Duration>(
      stream: _player.stream.duration,
      initialData: _player.state.duration,
      builder: (context, durationSnapshot) {
        final duration = durationSnapshot.data ?? Duration.zero;
        if (duration <= Duration.zero) return const SizedBox.shrink();
        return StreamBuilder<Duration>(
          stream: _player.stream.position,
          initialData: _player.state.position,
          builder: (context, positionSnapshot) {
            final livePosition = positionSnapshot.data ?? Duration.zero;
            final position = _isSeekingPlayback ? _pendingSeekPosition : livePosition;
            final maxMs = duration.inMilliseconds.toDouble();
            final value = position.inMilliseconds.toDouble().clamp(0.0, maxMs);
            return Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: _red,
                      inactiveTrackColor: Colors.white30,
                      thumbColor: _red,
                      overlayColor: _red.withValues(alpha: 0.18),
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                    ),
                    child: Slider(
                      min: 0,
                      max: maxMs,
                      value: value,
                      onChangeStart: _beginPlaybackSeek,
                      onChanged: _updatePlaybackSeek,
                      onChangeEnd: _finishPlaybackSeek,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_formatPlaybackTime(position),
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                      Text(_formatPlaybackTime(duration),
                        style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _scheduleControlsHide() {
    _hideControlsTimer?.cancel();
    if (!_controlsVisible || _opening || _error != null) return;
    _hideControlsTimer = Timer(Duration(seconds: _playerControlsHideDelaySeconds.value), () {
      if (mounted && _player.state.playing) setState(() => _controlsVisible = false);
    });
  }

  void _showControls() {
    if (!_controlsVisible) {
      setState(() => _controlsVisible = true);
    }
    _scheduleControlsHide();
  }

  Future<void> _togglePlayback() async {
    if (_player.state.playing) {
      await _player.pause();
      _hideControlsTimer?.cancel();
      if (mounted) setState(() => _controlsVisible = true);
    } else {
      await _player.play();
      _showControls();
    }
  }

  Future<void> _chooseSpeed() async {
    const speeds = <double>[0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0];
    final selected = await showModalBottomSheet<double>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(padding: EdgeInsets.all(18), child: Text('Vitesse de lecture', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          for (final speed in speeds)
            ListTile(
              leading: Icon(speed == _speed ? Icons.check_circle : Icons.speed, color: speed == _speed ? _red : Colors.white70),
              title: Text(speed == 1.0 ? 'Normale' : '$speed×'),
              onTap: () => Navigator.pop(context, speed),
            ),
        ],
      )),
    );
    if (selected == null || !mounted) return;
    await _player.setRate(selected);
    if (mounted) setState(() => _speed = selected);
    _showControls();
  }

  String _trackLabel(dynamic track, String fallback) {
    final title = (track.title ?? '').toString().trim();
    final language = (track.language ?? '').toString().trim();
    if (title.isNotEmpty) return title;
    if (language.isNotEmpty) return language.toUpperCase();
    if (track.id == 'auto') return fallback;
    if (track.id == 'no') return 'Désactivé';
    return 'Piste ${track.id}';
  }

  Future<void> _chooseAudioTrack() async {
    final tracks = _player.state.tracks.audio;
    if (!mounted) return;
    if (tracks.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aucune autre langue audio proposée par cette source.')));
      _showControls();
      return;
    }
    final selected = await showModalBottomSheet<AudioTrack>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(padding: EdgeInsets.all(18), child: Text('Langue audio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          for (final track in tracks)
            ListTile(
              leading: const Icon(Icons.volume_up_rounded),
              title: Text(_trackLabel(track, 'Automatique')),
              onTap: () => Navigator.pop(context, track),
            ),
        ],
      )),
    );
    if (selected != null) await _player.setAudioTrack(selected);
    _showControls();
  }

  Future<void> _chooseSubtitleTrack() async {
    final tracks = _player.state.tracks.subtitle.toList();
    if (!tracks.any((track) => track.id == 'no')) tracks.insert(0, SubtitleTrack.no());
    if (!mounted) return;
    final selected = await showModalBottomSheet<SubtitleTrack>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(padding: EdgeInsets.all(18), child: Text('Sous-titres', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          for (final track in tracks)
            ListTile(
              leading: Icon(track.id == 'no' ? Icons.closed_caption_disabled : Icons.closed_caption, color: track.id == 'no' ? Colors.white70 : _red),
              title: Text(track.id == 'no' ? 'Désactivés' : _trackLabel(track, 'Automatique')),
              trailing: _player.state.track.subtitle.id == track.id ? const Icon(Icons.check_circle, color: _red) : null,
              onTap: () => Navigator.pop(context, track),
            ),
        ],
      )),
    );
    if (selected != null) await _player.setSubtitleTrack(selected);
    _showControls();
  }

  @override
  void dispose() {
    _attempt++;
    _hideControlsTimer?.cancel();
    _player.dispose();
    _restoreSystemUi();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLive = RegExp(r'\\b(live|direct)\\b', caseSensitive: false).hasMatch(widget.title);
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _showControls,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Video(
              controller: _controller,
              controls: (state) => const SizedBox.shrink(),
            ),
            if (_opening)
              const ColoredBox(
                color: Color(0x88000000),
                child: Center(child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(width: 40, height: 40, child: CircularProgressIndicator(color: _red, strokeWidth: 3)),
                    SizedBox(height: 14),
                    Text('Connexion au flux…', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                  ],
                )),
              ),
            if (_error != null)
              ColoredBox(
                color: const Color(0xDD000000),
                child: Center(child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.wifi_off_rounded, color: _red, size: 46),
                    const SizedBox(height: 12),
                    const Text('Lecture indisponible', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 18),
                    FilledButton.icon(onPressed: _openSource, icon: const Icon(Icons.refresh_rounded), label: const Text('Réessayer')),
                  ]),
                )),
              ),
            if (_controlsVisible && _error == null)
              DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xB8000000), Colors.transparent, Colors.transparent, Color(0xD9000000)], stops: [0, 0.28, 0.58, 1]),
                ),
                child: SafeArea(child: Column(children: [
                  Row(children: [
                    IconButton(
                      tooltip: 'Retour',
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800))),
                    if (isLive)
                      Container(margin: const EdgeInsets.only(right: 14), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.circular(5)), child: const Text('● LIVE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900))),
                    if (!isLive)
                      Padding(padding: const EdgeInsets.only(right: 14), child: Text(_streamTypeLabel(), style: const TextStyle(color: Colors.white70, fontSize: 11))),
                  ]),
                  const Spacer(),
                  Center(
                    child: StreamBuilder<bool>(
                      stream: _player.stream.playing,
                      initialData: _player.state.playing,
                      builder: (context, snapshot) => IconButton(
                        iconSize: 68,
                        onPressed: _togglePlayback,
                        icon: Icon(snapshot.data == true ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded, color: Colors.white),
                      ),
                    ),
                  ),
                  const Spacer(),
                  _playbackTimeline(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _fullscreenAction(Icons.audiotrack_rounded, 'Audio', _chooseAudioTrack),
                        _fullscreenAction(Icons.closed_caption_rounded, 'Sous-titres', _chooseSubtitleTrack),
                        _fullscreenAction(Icons.speed_rounded, _speed == 1 ? 'Vitesse' : '$_speed×', _chooseSpeed),
                        _fullscreenAction(Icons.refresh_rounded, 'Recharger', _openSource),
                      ],
                    ),
                  ),
                ])),
              ),
            if (!_opening && _error == null)
              StreamBuilder<bool>(
                stream: _player.stream.buffering,
                initialData: false,
                builder: (context, snapshot) => snapshot.data == true
                    ? const Stack(
                        children: [
                          Align(
                            alignment: Alignment.topCenter,
                            child: LinearProgressIndicator(
                              minHeight: 3,
                              color: _red,
                              backgroundColor: Colors.white12,
                            ),
                          ),
                          Center(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Color(0xB8000000),
                                borderRadius: BorderRadius.all(Radius.circular(12)),
                              ),
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 19,
                                      height: 19,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: _red,
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'Reconnexion au flux…',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _fullscreenAction(IconData icon, String label, VoidCallback onPressed) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 19, color: Colors.white),
      label: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
      style: TextButton.styleFrom(backgroundColor: Colors.black45, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
    );
  }
}

class _WelcomeHero extends StatelessWidget {
  const _WelcomeHero();
  @override Widget build(BuildContext context) => Container(width: double.infinity, height: 340, margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF64151C), Color(0xFF211012), Color(0xFF090909)])),
    child: const Padding(padding: EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('ULTIMATE STREAM', style: TextStyle(color: _red, fontWeight: FontWeight.w900, letterSpacing: 2)), SizedBox(height: 12),
      Text('Tout votre divertissement.\nAu même endroit.', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, height: 1.05)),
      SizedBox(height: 12), Text('Films et séries de votre bibliothèque personnelle.', style: TextStyle(color: Colors.white70)),
    ])));
}

class _StreamingHero extends StatelessWidget {
  const _StreamingHero({
    required this.item,
    required this.imageUrl,
    required this.onDetails,
    required this.onExplore,
  });

  final Map<String, dynamic> item;
  final String? imageUrl;
  final VoidCallback onDetails;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 850;
    final heroHeight = wide ? 560.0 : 470.0;
    final posterUrl = (item['posterUrl'] ?? '').toString();
    final imageHeaders = posterUrl.isNotEmpty && imageUrl == posterUrl
        ? null
        : {'Authorization': 'Bearer $_apiKey'};
    final title = (item['title'] ?? 'À découvrir').toString();
    final summary = (item['summary'] ?? '').toString();
    final year = (item['year'] ?? '').toString();
    final type = (item['type'] ?? item['mediaType'] ?? '').toString();
    final metadata = [
      if (year.isNotEmpty) year,
      if (type == 'movie' || type == 'film') 'Film',
      if (type == 'show' || type == 'tv') 'Série',
    ];

    return SizedBox(
      height: heroHeight,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl != null)
            CachedNetworkImage(
              imageUrl: imageUrl!,
              httpHeaders: imageHeaders,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorWidget: (_, __, ___) =>
                  const ColoredBox(color: _surface),
            )
          else
            const ColoredBox(color: _surface),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x99000000),
                  Color(0x16000000),
                  Color(0xF5080808),
                ],
                stops: [0, 0.42, 1],
              ),
            ),
          ),
          Positioned(
            left: wide ? 56 : 22,
            right: wide ? 56 : 22,
            bottom: wide ? 54 : 30,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 4,
                        height: 16,
                        decoration: BoxDecoration(
                          color: _red,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 9),
                      const Text(
                        'ULTIMATE STREAM  •  À LA UNE',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: wide ? 46 : 32,
                      height: 1.02,
                      fontWeight: FontWeight.w900,
                      shadows: const [
                        Shadow(color: Colors.black, blurRadius: 16),
                      ],
                    ),
                  ),
                  if (metadata.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      metadata.join('  •  '),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  if (summary.isNotEmpty) ...[
                    const SizedBox(height: 9),
                    Text(
                      summary,
                      maxLines: wide ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        height: 1.4,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: onDetails,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Voir le titre'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 13,
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: onExplore,
                        icon: const Icon(Icons.grid_view_rounded),
                        label: const Text('Explorer'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white54),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 13,
                          ),
                        ),
                      ),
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

class _PosterRail extends StatelessWidget {
  const _PosterRail({
    required this.title,
    required this.items,
    required this.imageFor,
    required this.onTap,
  });

  final String title;
  final List<Map<String, dynamic>> items;
  final String? Function(Map<String, dynamic>) imageFor;
  final ValueChanged<Map<String, dynamic>> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text(
              title,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 205,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 11),
              itemBuilder: (context, index) {
                final item = items[index];
                final image = imageFor(item);
                final posterUrl = (item['posterUrl'] ?? '').toString();
                return SizedBox(
                  width: 128,
                  child: InkWell(
                    onTap: () => onTap(item),
                    borderRadius: BorderRadius.circular(7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(7),
                            child: SizedBox(
                              width: double.infinity,
                              child: image == null
                                  ? Container(
                                      color: _surface,
                                      child: const Icon(
                                        Icons.movie_outlined,
                                        color: _muted,
                                      ),
                                    )
                                  : CachedNetworkImage(
                                      imageUrl: image,
                                      httpHeaders: posterUrl.isNotEmpty
                                          ? null
                                          : {'Authorization': 'Bearer $_apiKey'},
                                      fit: BoxFit.cover,
                                      placeholder: (_, __) =>
                                          Container(color: _surface),
                                      errorWidget: (_, __, ___) =>
                                          Container(color: _surface),
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          (item['title'] ?? '').toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ExploreCard extends StatelessWidget {
  const _ExploreCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 292,
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Ink(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colors,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, size: 30, color: Colors.white),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key, required this.title, required this.subtitle, required this.icon, required this.message});
  final String title;
  final String subtitle;
  final IconData icon;
  final String message;
  @override State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  late Future<List<Map<String, dynamic>>> _favorites;
  @override void initState() { super.initState(); _favorites = _loadFavorites(); }
  Future<void> _refresh() async { final next = _loadFavorites(); setState(() => _favorites = next); await next; }
  @override Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _favorites, builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator(color: _red));
      }
      if (snapshot.hasError) {
        return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.cloud_off_outlined, size: 48, color: _red),
        const SizedBox(height: 12),
        Text(snapshot.error.toString().replaceFirst('Exception: ', ''), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Réessayer')),
        ]));
      }
      final items = snapshot.data ?? [];
      if (items.isEmpty) {
        return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(widget.icon, size: 58, color: _red),
        const SizedBox(height: 16),
        Text(widget.title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text('Votre liste est vide. Ajoutez un film ou une série depuis sa fiche.', style: TextStyle(color: _muted), textAlign: TextAlign.center),
        ]));
      }
      return RefreshIndicator(color: _red, onRefresh: _refresh, child: ListView.separated(
        padding: const EdgeInsets.all(16), itemCount: items.length,
        separatorBuilder: (_, __) => const Divider(color: Color(0xFF303030)),
        itemBuilder: (context, index) {
          final item = items[index];
          return ListTile(
            leading: SizedBox(width: 54, height: 76, child: (item['poster_url'] ?? '').toString().isEmpty
              ? const Icon(Icons.bookmark, color: _red)
              : CachedNetworkImage(
                  imageUrl: (item['poster_url'] ?? '').toString(), fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => const Icon(Icons.bookmark, color: _red),
                )),
            title: Text((item['title'] ?? 'Sans titre').toString()),
            subtitle: Text((item['year'] ?? '').toString()),
            trailing: IconButton(
              tooltip: 'Retirer de Ma liste',
              icon: const Icon(Icons.bookmark_remove_outlined),
              onPressed: () async {
                try {
                  await _favoriteRequest('DELETE', itemId: (item['item_id'] ?? '').toString(), type: (item['item_type'] ?? '').toString());
                  await _refresh();
                } catch (error) {
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
                }
              },
            ),
            onTap: () => _openDetailsPage(context, {
              'id': item['item_id'],
              'tmdbId': int.tryParse((item['item_id'] ?? '').toString()),
              'mediaType': item['item_type'] == 'movie' ? 'movie' : 'tv',
              'type': item['item_type'],
              'title': item['title'],
              'year': item['year'],
              'summary': item['summary'],
              'posterUrl': item['poster_url'],
            }),
          );
        },
      ));
    });
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'U',
          style: TextStyle(
            color: _red,
            fontSize: 32,
            fontWeight: FontWeight.w900,
            height: 1,
          ),
        ),
        if (!compact) ...[
          const SizedBox(width: 7),
          const Text(
            'ULTIMATE STREAM',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.7,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }
}


class SportsPage extends StatefulWidget {
  const SportsPage({super.key});
  @override
  State<SportsPage> createState() => _SportsPageState();
}

class _SportsPageState extends State<SportsPage> {
  int _section = 0;
  String _genre = '';
  late Future<Map<String, dynamic>> _catalog;

  static const _sections = ['En direct', 'Résumés', 'Découvrir'];
  static const _sports = [
    'Football', 'Cricket', 'Basketball', 'Motorsport', 'Moto', 'Esports', 'Tennis', 'Baseball',
    'Hockey', 'Rugby', 'American Football', 'MMA', 'Golf', 'Darts',
    'Premier League', 'Championship', 'Serie A', 'LaLiga', 'Bundesliga',
    'Ligue 1', 'FA Cup', 'Champions League', 'Europa League',
    'UEFA Nations League', 'DFB Cup',
  ];

  @override
  void initState() {
    super.initState();
    _catalog = _loadCatalog();
  }

  Future<Map<String, dynamic>> _loadCatalog() {
    final query = <String, String>{'section': ['live', 'highlights', 'discover'][_section]};
    if (_genre.isNotEmpty) query['genre'] = _genre;
    final path = Uri(path: '/api/app/sports/catalog', queryParameters: query).toString();
    return _fetchAppJson(path);
  }

  void _selectSection(int index) {
    setState(() {
      _section = index;
      _genre = '';
      _catalog = _loadCatalog();
    });
  }

  Future<void> _filterGenre(String genre) async {
    setState(() {
      _genre = _genre == genre ? '' : genre;
      _catalog = _loadCatalog();
    });
  }

  Future<void> _openSportsItem(Map<String, dynamic> item) async {
    try {
      final sourceId = (item['sourceId'] ?? '').toString();
      final itemId = (item['sourceItemId'] ?? '').toString();
      final mediaType = (item['mediaType'] ?? '').toString();
      final query = Uri(queryParameters: {'sourceId': sourceId, 'itemId': itemId, 'type': mediaType}).query;
      final result = await _fetchAppJson('/api/app/sports/streams?$query');
      final raw = result['streams'];
      final streams = raw is List ? raw.whereType<Map>().map((entry) => Map<String, dynamic>.from(entry)).toList() : <Map<String, dynamic>>[];
      if (!mounted) return;
      if (streams.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aucun flux HTTPS direct disponible pour cet événement.')));
        return;
      }
      Map<String, dynamic>? selected = streams.first;
      if (streams.length > 1) {
        selected = await showModalBottomSheet<Map<String, dynamic>>(
          context: context,
          backgroundColor: _surface,
          builder: (context) => SafeArea(child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(padding: EdgeInsets.all(18), child: Text('Choisir une source', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
              for (final stream in streams)
                ListTile(
                  leading: const Icon(Icons.play_circle_outline, color: _red),
                  title: Text((stream['title'] ?? 'Flux vidéo').toString()),
                  subtitle: Text([stream['quality'], stream['language']].where((value) => value != null && value.toString().isNotEmpty).join(' · ')),
                  onTap: () => Navigator.pop(context, stream),
                ),
            ],
          )),
        );
      }
      if (selected == null || !mounted) return;
      final mediaUrl = (selected['url'] ?? '').toString();
      if (!mediaUrl.startsWith('https://')) throw Exception('URL vidéo HTTPS invalide.');
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _DirectSourcePlayerPage(
        url: mediaUrl,
        title: (item['title'] ?? 'Ultimate Sports').toString(),
      )));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lecture indisponible : $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return RefreshIndicator(
      color: _red,
      onRefresh: () async => setState(() => _catalog = _loadCatalog()),
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('sports-page'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(compact ? 16 : 34, 24, compact ? 16 : 34, 36),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(compact ? 20 : 30),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(colors: [Color(0xFF351014), Color(0xFF171717), Color(0xFF101820)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(children: [Icon(Icons.sports_soccer_rounded, color: _red, size: 25), SizedBox(width: 9), Text('ULTIMATE SPORTS', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w800, letterSpacing: 1.5))]),
              const SizedBox(height: 14),
              Text('Le sport, en direct et en vidéo', style: TextStyle(fontSize: compact ? 25 : 34, fontWeight: FontWeight.w900, color: Colors.white)),
              const SizedBox(height: 8),
              const Text('Matchs, chaînes sportives, résumés et temps forts réunis dans un seul espace.', style: TextStyle(color: Colors.white70, height: 1.5)),
            ]),
          ),
          const SizedBox(height: 22),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < _sections.length; i++)
              ChoiceChip(
                label: Text(_sections[i]), selected: _section == i,
                onSelected: (_) => _selectSection(i),
                selectedColor: _red.withValues(alpha: .24),
                side: BorderSide(color: _section == i ? _red : Colors.white12),
                labelStyle: TextStyle(color: Colors.white, fontWeight: _section == i ? FontWeight.w800 : FontWeight.w500),
              ),
          ]),
          if (_section != 0) ...[
            const SizedBox(height: 18),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final sport in _sports)
                FilterChip(
                  label: Text(sport), selected: _genre == sport,
                  onSelected: (_) => _filterGenre(sport),
                  selectedColor: _red.withValues(alpha: .24),
                  checkmarkColor: Colors.white,
                ),
            ]),
          ],
          const SizedBox(height: 24),
          Row(children: [
            Icon(_section == 0 ? Icons.sensors_rounded : _section == 1 ? Icons.video_library_outlined : Icons.explore_outlined, color: _red),
            const SizedBox(width: 10),
            Expanded(child: Text(_genre.isNotEmpty ? _genre : _sections[_section], style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800))),
            IconButton(tooltip: 'Actualiser', onPressed: () => setState(() => _catalog = _loadCatalog()), icon: const Icon(Icons.refresh)),
          ]),
          const SizedBox(height: 12),
          FutureBuilder<Map<String, dynamic>>(
            future: _catalog,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(42), child: Center(child: CircularProgressIndicator(color: _red)));
              if (snapshot.hasError) return _sportsMessage(Icons.cloud_off_outlined, 'Impossible de charger les événements sportifs.', snapshot.error.toString());
              final raw = snapshot.data?['items'];
              final items = raw is List ? raw.whereType<Map>().map((entry) => Map<String, dynamic>.from(entry)).toList() : <Map<String, dynamic>>[];
              if (items.isEmpty) return _sportsMessage(Icons.sports_outlined, 'Aucun contenu dans cette section.', 'Vérifie que les add-ons sportifs sont installés et activés dans le panneau d’administration puis dans Paramètres → Add-ons.');
              final width = MediaQuery.sizeOf(context).width;
              final columns = width >= 1200 ? 5 : width >= 850 ? 4 : width >= 560 ? 3 : 2;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: columns, crossAxisSpacing: 12, mainAxisSpacing: 16, childAspectRatio: _section == 1 ? 1.18 : .82),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final poster = (item['backdropUrl'] ?? item['posterUrl'] ?? '').toString();
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _openSportsItem(item),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: Stack(fit: StackFit.expand, children: [
                          if (poster.isNotEmpty) CachedNetworkImage(imageUrl: poster, fit: BoxFit.cover, errorWidget: (_, __, ___) => const ColoredBox(color: _surface, child: Icon(Icons.sports, color: _muted)))
                          else const ColoredBox(color: _surface, child: Icon(Icons.sports, color: _muted, size: 34)),
                          if (_section == 0) const Positioned(left: 8, top: 8, child: DecoratedBox(decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.all(Radius.circular(4))), child: Padding(padding: EdgeInsets.symmetric(horizontal: 7, vertical: 4), child: Text('SPORT', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900))))),
                          const Positioned(right: 7, bottom: 7, child: CircleAvatar(radius: 16, backgroundColor: Color(0xCC000000), child: Icon(Icons.play_arrow_rounded, color: Colors.white))),
                        ]),
                      )),
                      const SizedBox(height: 8),
                      Text((item['title'] ?? 'Événement sportif').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                      const SizedBox(height: 3),
                      Text((item['sourceName'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted, fontSize: 11)),
                    ]),
                  );
                },
              );
            },
          ),
        ]),
      ),
    );
  }

  Widget _sportsMessage(IconData icon, String title, String message) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white10)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 30, color: Colors.white70),
      const SizedBox(height: 12),
      Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 7),
      Text(message, style: const TextStyle(color: _muted, height: 1.5)),
    ]),
  );
}

class SourceCatalogPage extends StatefulWidget {
  const SourceCatalogPage({super.key, required this.title, required this.type, required this.emptyMessage});
  final String title;
  final String type;
  final String emptyMessage;
  @override
  State<SourceCatalogPage> createState() => _SourceCatalogPageState();
}

class _SourceCatalogPageState extends State<SourceCatalogPage> {
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _items = [];
  int _page = 0;
  int _totalPages = 1;
  bool _loading = true;
  bool _loadingMore = false;
  Object? _error;
  bool _hasLoaded = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadFirstPage();
  }

  @override
  void didUpdateWidget(covariant SourceCatalogPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.type != widget.type) _loadFirstPage();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _loadingMore || _loading) return;
    if (_scrollController.position.extentAfter < 700) _loadNextPage();
  }

  Future<Map<String, dynamic>> _requestPage(int page) async {
    if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) throw const _CatalogConfigurationException();
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.parse('$base/api/app/unified-catalog').replace(queryParameters: {'type': widget.type, 'page': '$page'});
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
    try {
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
      final response = await request.close().timeout(const Duration(seconds: 35));
      final body = await response.transform(utf8.decoder).join();
      dynamic decoded;
      try { decoded = jsonDecode(body); } catch (_) {
        throw Exception('Réponse invalide du catalogue TMDB (HTTP ${response.statusCode}).');
      }
      if (response.statusCode != 200) {
        final message = decoded is Map ? (decoded['error'] ?? decoded['message']) : null;
        throw Exception(message?.toString() ?? 'Catalogue TMDB indisponible (HTTP ${response.statusCode}).');
      }
      if (decoded is! Map || decoded['items'] is! List) throw Exception('Réponse du catalogue TMDB sans liste de titres.');
      return Map<String, dynamic>.from(decoded);
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _loadFirstPage() async {
    setState(() { _loading = true; _loadingMore = false; _error = null; _items.clear(); _page = 0; _totalPages = 1; _hasLoaded = false; });
    try {
      final result = await _requestPage(1);
      if (!mounted) return;
      final raw = result['items'] as List;
      setState(() {
        _items.addAll(raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)));
        _page = (result['page'] as num?)?.toInt() ?? 1;
        _totalPages = (result['totalPages'] as num?)?.toInt() ?? 1;
        _loading = false;
        _hasLoaded = true;
      });
    } catch (error) {
      if (mounted) setState(() { _error = error; _loading = false; _hasLoaded = true; });
    }
  }

  Future<void> _loadNextPage() async {
    if (_loadingMore || _loading || _page >= _totalPages) return;
    setState(() => _loadingMore = true);
    try {
      final result = await _requestPage(_page + 1);
      if (!mounted) return;
      final existing = _items.map((item) => item['metadataId']?.toString()).whereType<String>().toSet();
      final raw = result['items'] as List;
      final incoming = raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item))
          .where((item) => !existing.contains(item['metadataId']?.toString())).toList();
      setState(() {
        _items.addAll(incoming);
        _page = (result['page'] as num?)?.toInt() ?? _page + 1;
        _totalPages = (result['totalPages'] as num?)?.toInt() ?? _totalPages;
        _loadingMore = false;
      });
    } catch (error) {
      if (mounted) setState(() { _loadingMore = false; _error = error; });
    }
  }

  void _refresh() => _loadFirstPage();

  @override
  Widget build(BuildContext context) {
    if (_loading && _items.isEmpty) return const Center(child: CircularProgressIndicator(color: _red));
    if (_error != null && _items.isEmpty) {
      final missingConfig = _error is _CatalogConfigurationException;
      return Center(child: Padding(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(missingConfig ? Icons.settings_outlined : Icons.cloud_off_outlined, size: 54, color: _red),
            const SizedBox(height: 18),
            Text(widget.title, style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(missingConfig ? widget.emptyMessage : _error.toString().replaceFirst('Exception: ', ''),
              textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, height: 1.5)),
            if (!missingConfig) ...[const SizedBox(height: 18), FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Réessayer'))],
          ],
        )),
      ));
    }
    if (_hasLoaded && _items.isEmpty) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.movie_filter_outlined, size: 52, color: _muted),
        const SizedBox(height: 14),
        Text('Aucun contenu trouvé', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 28), child: Text(
          'Le catalogue TMDB n’a renvoyé aucun titre. Les add-ons servent à trouver les flux vidéo après avoir choisi un film ou une série.',
          textAlign: TextAlign.center, style: TextStyle(color: _muted))),
        const SizedBox(height: 16),
        FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Actualiser')),
      ]));
    }
    return RefreshIndicator(
      onRefresh: _loadFirstPage,
      color: _red,
      child: GridView.builder(
        key: PageStorageKey<String>('catalog-${widget.type}'),
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 190, mainAxisExtent: 285, crossAxisSpacing: 14, mainAxisSpacing: 18),
        itemCount: _items.length + (_loadingMore || _page < _totalPages ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= _items.length) {
            if (_error != null) return Center(child: TextButton.icon(onPressed: _loadNextPage, icon: const Icon(Icons.refresh), label: const Text('Réessayer')));
            return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(color: _red)));
          }
          final item = _items[index];
          final title = (item['title'] ?? 'Sans titre').toString();
          final year = item['year']?.toString() ?? '';
          final poster = (item['posterUrl'] ?? '').toString();
          return InkWell(
            onTap: () => _openDetailsPage(context, item),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: SizedBox(width: double.infinity, child: poster.isEmpty
                  ? Container(color: _surface, child: const Icon(Icons.movie_outlined, size: 42, color: _muted))
                  : CachedNetworkImage(imageUrl: poster, fit: BoxFit.cover, fadeInDuration: Duration.zero,
                      placeholder: (_, __) => Container(color: _surface),
                      errorWidget: (_, __, ___) => Container(color: _surface, child: const Icon(Icons.broken_image_outlined, color: _muted, size: 38))),
              ))),
              const SizedBox(height: 8),
              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
              if (year.isNotEmpty) Text(year, style: const TextStyle(color: _muted, fontSize: 12)),
            ]),
          );
        },
      ),
    );
  }
}

class _CatalogConfigurationException implements Exception {
  const _CatalogConfigurationException();
}

class _SearchDialog extends StatefulWidget {
  const _SearchDialog({required this.onOpenDetails});
  final ValueChanged<Map<String, dynamic>> onOpenDetails;
  @override
  State<_SearchDialog> createState() => _SearchDialogState();
}

class _SearchDialogState extends State<_SearchDialog> {
  final TextEditingController _controller = TextEditingController();
  late final Future<List<Map<String, dynamic>>> _catalogue = _loadCatalogue();

  Future<List<Map<String, dynamic>>> _loadType(String type) async {
    if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) return [];
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.getUrl(Uri.parse('$base/api/app/unified-catalog?type=$type'));
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
      final response = await request.close().timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return [];
      final decoded = jsonDecode(await response.transform(utf8.decoder).join());
      final raw = decoded is Map ? decoded['items'] : null;
      if (raw is! List) return [];
      return raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
    } catch (_) {
      return [];
    } finally {
      client.close(force: true);
    }
  }

  Future<List<Map<String, dynamic>>> _loadCatalogue() async {
    final results = await Future.wait([_loadType('movie'), _loadType('show')]);
    return [...results[0], ...results[1]];
  }

  String? _image(Map<String, dynamic> item) {
    final poster = (item['posterUrl'] ?? '').toString();
    return poster.isEmpty ? null : poster;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 700;
    return Dialog(
      backgroundColor: const Color(0xFF151515),
      insetPadding: EdgeInsets.symmetric(horizontal: wide ? 48 : 12, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 760, maxHeight: MediaQuery.sizeOf(context).height * 0.82),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(child: Text('Rechercher', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900))),
                  IconButton(tooltip: 'Fermer', onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Films, séries, titres…',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _controller.text.isEmpty
                      ? null
                      : IconButton(tooltip: 'Effacer', onPressed: () { _controller.clear(); setState(() {}); }, icon: const Icon(Icons.close)),
                  filled: true,
                  fillColor: const Color(0xFF252525),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: _catalogue,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: _red));
                    }
                    if (snapshot.hasError || snapshot.data == null || snapshot.data!.isEmpty) {
                      return const Center(
                        child: Text('Aucun catalogue disponible. Activez un add-on compatible.', textAlign: TextAlign.center, style: TextStyle(color: _muted)),
                      );
                    }
                    final query = _controller.text.trim().toLowerCase();
                    if (query.isEmpty) {
                      return const Center(child: Text('Saisissez un titre pour rechercher dans les add-ons.', style: TextStyle(color: _muted)));
                    }
                    final results = snapshot.data!.where((item) {
                      final title = (item['title'] ?? '').toString().toLowerCase();
                      final summary = (item['summary'] ?? '').toString().toLowerCase();
                      return title.contains(query) || summary.contains(query);
                    }).take(60).toList();
                    if (results.isEmpty) {
                      return const Center(child: Text('Aucun résultat trouvé.', style: TextStyle(color: _muted)));
                    }
                    return ListView.separated(
                      itemCount: results.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFF303030)),
                      itemBuilder: (context, index) {
                        final item = results[index];
                        final image = _image(item);
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(vertical: 5),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: SizedBox(
                              width: 48,
                              height: 68,
                              child: image == null
                                  ? const ColoredBox(color: _surface, child: Icon(Icons.movie_outlined, color: _muted))
                                  : CachedNetworkImage(imageUrl: image, fit: BoxFit.cover, errorWidget: (_, __, ___) => const ColoredBox(color: _surface)),
                            ),
                          ),
                          title: Text((item['title'] ?? 'Sans titre').toString(), maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text([
                            if ((item['year'] ?? '').toString().isNotEmpty) item['year'].toString(),
                            (item['type'] ?? '').toString() == 'show' ? 'Série' : 'Film',
                          ].join(' • '), style: const TextStyle(color: _muted)),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => widget.onOpenDetails(item),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}



class _ProfileManagerDialog extends StatefulWidget {
  const _ProfileManagerDialog();
  @override
  State<_ProfileManagerDialog> createState() => _ProfileManagerDialogState();
}

class _ProfileManagerDialogState extends State<_ProfileManagerDialog> {
  late Future<Map<String, dynamic>> _future = _profileRequest('GET');
  bool _busy = false;

  Future<void> _refresh() async {
    setState(() => _future = _profileRequest('GET'));
    await _future;
  }

  Future<void> _createProfile() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Nouveau profil'),
        content: TextField(controller: controller, autofocus: true, maxLength: 32, decoration: const InputDecoration(labelText: 'Nom du profil')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Créer')),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty) return;
    setState(() => _busy = true);
    try {
      await _profileRequest('POST', data: {'displayName': name});
      await _refresh();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _renameProfile(Map<String, dynamic> profile) async {
    final controller = TextEditingController(text: (profile['display_name'] ?? '').toString());
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Renommer le profil'),
        content: TextField(controller: controller, autofocus: true, maxLength: 32, decoration: const InputDecoration(labelText: 'Nom du profil')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Enregistrer')),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty) return;
    setState(() => _busy = true);
    try {
      await _profileRequest('PATCH', profileKey: profile['profile_key'].toString(), data: {'displayName': name});
      await _refresh();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteProfile(Map<String, dynamic> profile) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Supprimer ce profil ?'),
        content: Text('Le profil « ${profile['display_name']} », ses favoris et son historique seront supprimés de cet appareil.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _busy = true);
    try {
      await _profileRequest('DELETE', profileKey: profile['profile_key'].toString());
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getString('active_profile_key') == profile['profile_key']) {
        await prefs.setString('active_profile_key', 'default');
      }
      await _refresh();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _selectProfile(Map<String, dynamic> profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('active_profile_key', profile['profile_key'].toString());
    await prefs.setString('active_profile_name', profile['display_name'].toString());
    if (mounted) {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(SnackBar(content: Text('Profil actif : ${profile['display_name']}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _surface,
      title: const Text('Choisir un profil'),
      content: SizedBox(
        width: 420,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator(color: _red)));
            if (snapshot.hasError) return Column(mainAxisSize: MainAxisSize.min, children: [
              Text(snapshot.error.toString()),
              TextButton(onPressed: _refresh, child: const Text('Réessayer')),
            ]);
            final raw = snapshot.data?['profiles'];
            final profiles = raw is List ? raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList() : <Map<String, dynamic>>[];
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final profile in profiles)
                  FutureBuilder<String>(
                    future: _getActiveProfileKey(),
                    builder: (context, activeSnapshot) {
                      final key = profile['profile_key'].toString();
                      final active = activeSnapshot.data == key;
                      return ListTile(
                        enabled: !_busy,
                        leading: CircleAvatar(backgroundColor: active ? _red : const Color(0xFF343434), child: Icon(profile['is_default'] == true ? Icons.person : Icons.face)),
                        title: Text((profile['display_name'] ?? 'Profil').toString()),
                        subtitle: Text(active ? 'Profil actuel' : (profile['is_default'] == true ? 'Principal' : 'Profil de cet appareil')),
                        onTap: () => _selectProfile(profile),
                        trailing: PopupMenuButton<String>(
                          enabled: !_busy,
                          onSelected: (action) {
                            if (action == 'rename') _renameProfile(profile);
                            if (action == 'delete') _deleteProfile(profile);
                          },
                          itemBuilder: (_) => [
                            const PopupMenuItem(value: 'rename', child: Text('Renommer')),
                            if (profile['is_default'] != true) const PopupMenuItem(value: 'delete', child: Text('Supprimer')),
                          ],
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 8),
                Align(alignment: Alignment.centerLeft, child: Text('Maximum : ${snapshot.data?['maxProfiles'] ?? 6} profils sur cet appareil.', style: const TextStyle(color: _muted, fontSize: 12))),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : _refresh, child: const Text('Actualiser')),
        FilledButton.icon(onPressed: _busy ? null : _createProfile, icon: const Icon(Icons.add), label: const Text('Ajouter')),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer')),
      ],
    );
  }
}

class _AppSettingsDialog extends StatefulWidget {
  const _AppSettingsDialog();
  @override
  State<_AppSettingsDialog> createState() => _AppSettingsDialogState();
}

class _AppSettingsDialogState extends State<_AppSettingsDialog> {
  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      final saved = prefs.getInt('player_controls_hide_delay') ?? 4;
      if (mounted && {3, 4, 6, 8}.contains(saved)) _playerControlsHideDelaySeconds.value = saved;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _surface,
      title: const Text('Paramètres de l’application'),
      content: ValueListenableBuilder<int>(
        valueListenable: _playerControlsHideDelaySeconds,
        builder: (context, seconds, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Lecteur vidéo', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text('Délai avant le masquage automatique des commandes pendant la lecture.', style: TextStyle(color: _muted)),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: seconds,
              decoration: const InputDecoration(labelText: 'Masquer les commandes après'),
              items: const [
                DropdownMenuItem(value: 3, child: Text('3 secondes')),
                DropdownMenuItem(value: 4, child: Text('4 secondes')),
                DropdownMenuItem(value: 6, child: Text('6 secondes')),
                DropdownMenuItem(value: 8, child: Text('8 secondes')),
              ],
              onChanged: (value) async {
                if (value == null) return;
                _playerControlsHideDelaySeconds.value = value;
                final prefs = await SharedPreferences.getInstance();
                await prefs.setInt('player_controls_hide_delay', value);
              },
            ),
            const SizedBox(height: 14),
            const Text('La qualité vidéo, les pistes audio et les sous-titres dépendent des options réellement proposées par le flux.', style: TextStyle(color: _muted, fontSize: 12)),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer'))],
    );
  }
}

class IptvPlaylistPage extends StatefulWidget {
  const IptvPlaylistPage({super.key});
  @override
  State<IptvPlaylistPage> createState() => _IptvPlaylistPageState();
}

class _IptvPlaylistPageState extends State<IptvPlaylistPage> {
  static const _storageKey = 'ultimate_stream_iptv_channels_v1';
  final TextEditingController _search = TextEditingController();
  List<Map<String, String>> _channels = [];
  String _group = 'Tous';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _channels = decoded.whereType<Map>().map((item) =>
            item.map((key, value) => MapEntry(key.toString(), value.toString()))).toList();
        }
      }
    } catch (_) {
      _error = 'La playlist enregistrée est illisible. Vous pouvez en importer une nouvelle.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _importPlaylist() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['m3u', 'm3u8'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.single;
      final bytes = file.bytes ?? (file.path != null ? await File(file.path!).readAsBytes() : null);
      if (bytes == null || bytes.isEmpty) throw Exception('Le fichier est vide ou inaccessible.');
      if (bytes.length > 5 * 1024 * 1024) throw Exception('La playlist dépasse la limite de 5 Mo.');
      final text = utf8.decode(bytes, allowMalformed: true);
      final parsed = parseM3uPlaylist(text);
      if (parsed.isEmpty) throw Exception('Aucune chaîne valide trouvée dans ce fichier M3U.');
      final named = parsed.map((channel) => {
        ...channel,
        'playlist': file.name,
      }).toList();
      final prefs = await SharedPreferences.getInstance();
      final combined = [..._channels, ...named];
      final unique = <String, Map<String, String>>{};
      for (final channel in combined) {
        unique['${channel['url']}'] = channel;
      }
      final next = unique.values.take(10000).toList();
      await prefs.setString(_storageKey, jsonEncode(next));
      if (!mounted) return;
      setState(() {
        _channels = next;
        _group = 'Tous';
        _error = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${parsed.length} chaînes importées depuis ${file.name}.')));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))));
    }
  }

  Future<void> _clearPlaylist() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Effacer les chaînes ?'),
        content: const Text('Toutes les chaînes importées sur cet appareil seront supprimées.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Effacer')),
        ],
      ),
    );
    if (confirmed != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    if (mounted) setState(() { _channels = []; _group = 'Tous'; });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groups = <String>{'Tous', ..._channels.map((item) => item['group'] ?? '').where((value) => value.isNotEmpty)}.toList()
      ..sort((a, b) => a == 'Tous' ? -1 : b == 'Tous' ? 1 : a.compareTo(b));
    final query = _search.text.trim().toLowerCase();
    final filtered = _channels.where((channel) {
      final matchesGroup = _group == 'Tous' || channel['group'] == _group;
      final matchesQuery = query.isEmpty ||
        (channel['title'] ?? '').toLowerCase().contains(query) ||
        (channel['group'] ?? '').toLowerCase().contains(query);
      return matchesGroup && matchesQuery;
    }).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Playlists IPTV'),
        actions: [
          IconButton(tooltip: 'Importer une playlist M3U', onPressed: _importPlaylist, icon: const Icon(Icons.playlist_add_rounded)),
          if (_channels.isNotEmpty) IconButton(tooltip: 'Effacer les chaînes', onPressed: _clearPlaylist, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: _loading
        ? const Center(child: CircularProgressIndicator(color: _red))
        : Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(children: [
                Expanded(child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Rechercher une chaîne…',
                    filled: true,
                    fillColor: _surface,
                    border: OutlineInputBorder(borderSide: BorderSide.none),
                  ),
                )),
                const SizedBox(width: 10),
                IconButton.filled(onPressed: _importPlaylist, tooltip: 'Importer M3U', icon: const Icon(Icons.add)),
              ]),
            ),
            if (_channels.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(children: [
                  Expanded(child: Text('${_channels.length} chaînes enregistrées sur cet appareil', style: const TextStyle(color: _muted, fontSize: 12))),
                  DropdownButton<String>(
                    value: groups.contains(_group) ? _group : 'Tous',
                    items: groups.map((group) => DropdownMenuItem(value: group, child: Text(group, overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (value) => setState(() => _group = value ?? 'Tous'),
                  ),
                ]),
              ),
            Expanded(
              child: _channels.isEmpty
                ? Center(child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.live_tv_outlined, size: 56, color: _red),
                      const SizedBox(height: 14),
                      const Text('Aucune playlist importée', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      const Text('Importez un fichier .m3u ou .m3u8 depuis votre appareil. Les chaînes seront conservées localement.', textAlign: TextAlign.center, style: TextStyle(color: _muted, height: 1.5)),
                      const SizedBox(height: 16),
                      FilledButton.icon(onPressed: _importPlaylist, icon: const Icon(Icons.upload_file), label: const Text('Importer une playlist')),
                    ]),
                  ))
                : filtered.isEmpty
                  ? const Center(child: Text('Aucune chaîne ne correspond à votre recherche.', style: TextStyle(color: _muted)))
                  : FocusTraversalGroup(
                      policy: OrderedTraversalPolicy(),
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.white12),
                        itemBuilder: (context, index) {
                          final channel = filtered[index];
                          final logo = channel['logo'] ?? '';
                          return ListTile(
                            autofocus: index == 0,
                            leading: SizedBox(
                              width: 52, height: 42,
                              child: logo.startsWith('https://')
                                ? CachedNetworkImage(imageUrl: logo, fit: BoxFit.contain, errorWidget: (_, __, ___) => const Icon(Icons.live_tv))
                                : const Icon(Icons.live_tv, color: _red, size: 30),
                            ),
                            title: Text(channel['title'] ?? 'Chaîne', maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text([
                              if ((channel['group'] ?? '').isNotEmpty) channel['group']!,
                              if ((channel['playlist'] ?? '').isNotEmpty) channel['playlist']!,
                            ].join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis),
                            trailing: const Icon(Icons.play_circle_outline_rounded, color: _red),
                            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                              builder: (_) => _DirectSourcePlayerPage(url: channel['url']!, title: channel['title'] ?? 'Chaîne IPTV'),
                            )),
                          );
                        },
                      ),
                    ),
            ),
          ]),
    );
  }
}

), '');
  final suffix = profileKey == null ? '' : '/${Uri.encodeComponent(profileKey)}';
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.openUrl(method, Uri.parse('$base/api/app/profiles$suffix'));
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set('X-Installation-Id', await _getInstallationId());
    request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    if (data != null) {
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(data));
    }
    final response = await request.close().timeout(const Duration(seconds: 20));
    final decoded = jsonDecode(await response.transform(utf8.decoder).join());
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(decoded is Map ? decoded['error'] ?? 'Gestion des profils impossible.' : 'Gestion des profils impossible.');
    }
    return decoded is Map ? Map<String, dynamic>.from(decoded) : <String, dynamic>{};
  } finally {
    client.close(force: true);
  }
}

Future<Map<String, dynamic>> _favoriteRequest(String method, {Map<String, dynamic>? data, String? itemId, String? type}) async {
  if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) throw Exception('Configuration de l’API Ultimate Stream absente.');
  final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
  final uri = Uri.parse('$base/api/app/favorites').replace(queryParameters: method == 'DELETE' ? {'itemId': itemId ?? '', 'type': type ?? ''} : null);
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.openUrl(method, uri);
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    if (data != null) { request.headers.contentType = ContentType.json; request.write(jsonEncode(data)); }
    final response = await request.close().timeout(const Duration(seconds: 20));
    final decoded = jsonDecode(await response.transform(utf8.decoder).join());
    if (response.statusCode < 200 || response.statusCode >= 300) throw Exception(decoded is Map ? decoded['error'] ?? 'Erreur des favoris.' : 'Erreur des favoris.');
    if (decoded is! Map) return <String, dynamic>{};
    return Map<String, dynamic>.from(decoded);
  } finally { client.close(force: true); }
}

Future<List<Map<String, dynamic>>> _loadFavorites() async {
  final response = await _favoriteRequest('GET');
  final raw = response['items'];
  return raw is List ? raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList() : <Map<String, dynamic>>[];
}

Future<Map<String, dynamic>> _fetchAppJson(String path) async {
  if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) {
    throw Exception("L’API Ultimate Stream n’est pas configurée.");
  }
  final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.getUrl(Uri.parse('$base$path'));
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    final response = await request.close().timeout(const Duration(seconds: 20));
    final body = await response.transform(utf8.decoder).join();
    final decoded = jsonDecode(body);
    if (response.statusCode != 200) {
      throw Exception(decoded is Map ? decoded['error'] ?? 'Erreur de service.' : 'Erreur de service.');
    }
    if (decoded is! Map) throw Exception('Réponse du service invalide.');
    return Map<String, dynamic>.from(decoded);
  } finally {
    client.close(force: true);
  }
}


class _AddonsSettingsDialog extends StatefulWidget {
  const _AddonsSettingsDialog();
  @override
  State<_AddonsSettingsDialog> createState() => _AddonsSettingsDialogState();
}

class _AddonsSettingsDialogState extends State<_AddonsSettingsDialog> {
  late Future<Map<String, dynamic>> _future = _fetchAppJson('/api/app/sources');
  final Set<String> _busy = {};

  Future<void> _toggle(String sourceId, bool enabled) async {
    setState(() => _busy.add(sourceId));
    try {
      final result = await _postAppJson('/api/app/sources/preferences', {
        'sourceId': sourceId, 'enabled': enabled,
      });
      if (result['enabled'] == enabled) {
        setState(() => _future = _fetchAppJson('/api/app/sources'));
      }
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _busy.remove(sourceId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _surface,
      title: const Text('Paramètres · Add-ons'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 460,
            child: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator(color: _red)));
            }
            if (snapshot.hasError) return Text('Impossible de charger les add-ons : ${snapshot.error}');
            final raw = snapshot.data?['sources'];
            final sources = raw is List ? raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : <Map<String, dynamic>>[];
            if (sources.isEmpty) {
              return const Text('Aucun add-on installé pour le moment. Les extensions autorisées seront ajoutées depuis le panneau d’administration, puis apparaîtront ici.');
            }
            return SizedBox(
              height: 360,
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: sources.length,
                separatorBuilder: (_, __) => const Divider(color: Colors.white12),
                itemBuilder: (context, index) {
                  final source = sources[index];
                  final id = (source['sourceId'] ?? '').toString();
                  final enabled = source['enabled'] == true;
                  return SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text((source['name'] ?? id).toString()),
                    subtitle: Text('Version ${source['version'] ?? '—'} · ${source['status'] ?? 'installé'}'),
                    value: enabled,
                    activeThumbColor: _red,
                    onChanged: _busy.contains(id) ? null : (value) => _toggle(id, value),
                  );
                },
              ),
            );
            },
          ),
          ),
          const SizedBox(height: 12),
          const Text('This product uses the TMDB API but is not endorsed or certified by TMDB.', style: TextStyle(color: _muted, fontSize: 11)),
        ],
      ),
      actions: [
        TextButton(onPressed: () => setState(() => _future = _fetchAppJson('/api/app/sources')), child: const Text('Actualiser')),
        FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer')),
      ],
    );
  }
}

Future<Map<String, dynamic>> _postAppJson(String path, Map<String, dynamic> data) async {
  if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) throw Exception('Configuration de l’API absente.');
  final base = _apiBaseUrl.endsWith('/') ? _apiBaseUrl.substring(0, _apiBaseUrl.length - 1) : _apiBaseUrl;
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.postUrl(Uri.parse('$base$path'));
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.contentType = ContentType.json;
    request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
    request.write(jsonEncode(data));
    final response = await request.close().timeout(const Duration(seconds: 20));
    final decoded = jsonDecode(await response.transform(utf8.decoder).join());
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(decoded is Map ? decoded['error'] ?? 'Enregistrement impossible.' : 'Enregistrement impossible.');
    }
    return decoded is Map ? Map<String, dynamic>.from(decoded) : <String, dynamic>{};
  } finally { client.close(force: true); }
}

void _openDetailsPage(BuildContext context, Map<String, dynamic> item) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _UnifiedDetailsSheet(item: item)));
}

class _UnifiedDetailsSheet extends StatefulWidget {
  const _UnifiedDetailsSheet({required this.item});
  final Map<String, dynamic> item;
  @override
  State<_UnifiedDetailsSheet> createState() => _UnifiedDetailsSheetState();
}

class _UnifiedDetailsSheetState extends State<_UnifiedDetailsSheet> {
  late Future<Map<String, dynamic>> _future;
  bool _starting = false;
  bool _savingFavorite = false;
  final Map<int, Future<List<Map<String, dynamic>>>> _episodeFutures = {};

  Future<void> _saveToList(Map<String, dynamic> details) async {
    if (_savingFavorite) return;
    final rawId = details['tmdbId'] ?? widget.item['tmdbId'] ?? details['id'] ?? widget.item['id'];
    final itemId = rawId is num ? rawId.toInt().toString() : int.tryParse(rawId?.toString() ?? '')?.toString();
    final type = (widget.item['mediaType'] ?? details['mediaType']) == 'movie' || widget.item['type'] == 'movie' ? 'movie' : 'show';
    if (itemId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Identifiant du titre indisponible : impossible de l’ajouter à Ma liste.')));
      return;
    }
    setState(() => _savingFavorite = true);
    try {
      await _favoriteRequest('POST', data: {
        'itemId': itemId,
        'type': type,
        'title': (details['title'] ?? widget.item['title'] ?? 'Sans titre').toString(),
        'summary': (details['overview'] ?? details['summary'] ?? widget.item['summary'] ?? '').toString(),
        'year': (details['year'] ?? widget.item['year'] ?? '').toString(),
        'posterUrl': (details['posterUrl'] ?? widget.item['posterUrl'] ?? '').toString(),
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ajouté à Ma liste.')));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ajout impossible : $error')));
    } finally {
      if (mounted) setState(() => _savingFavorite = false);
    }
  }
  @override
  void initState() {
    super.initState();
    final id = widget.item['tmdbId'];
    final type = widget.item['mediaType'] == 'movie' ? 'movie' : 'tv';
    _future = id is num
        ? _fetchAppJson('/api/app/metadata/details?id=$id&type=$type')
        : Future.value(widget.item);
  }

  Future<List<Map<String, dynamic>>> _loadSeasonEpisodes(int seasonNumber) async {
    final id = widget.item['tmdbId'];
    if (id is! num) return [];
    final data = await _fetchAppJson('/api/app/metadata/season?id=$id&season=$seasonNumber');
    final raw = data['episodes'];
    return raw is List ? raw.whereType<Map>().map((episode) => Map<String, dynamic>.from(episode)).toList() : <Map<String, dynamic>>[];
  }

  Future<void> _play({int? seasonNumber, int? episodeNumber, String? episodeTitle}) async {
    setState(() => _starting = true);
    try {
      final tmdbId = widget.item['tmdbId'];
      if (tmdbId is! num) throw Exception('Identifiant TMDB indisponible pour ce titre.');
      final mediaType = widget.item['mediaType'] == 'movie' ? 'movie' : 'series';
      final episodeQuery = seasonNumber != null && episodeNumber != null
          ? '&season=$seasonNumber&episode=$episodeNumber'
          : '';
      final data = await _fetchAppJson('/api/app/source-playback-options?tmdbId=${tmdbId.toInt()}&type=$mediaType$episodeQuery');
      final raw = data['options'];
      final options = raw is List
          ? raw.whereType<Map>().map((entry) => Map<String, dynamic>.from(entry)).toList()
          : <Map<String, dynamic>>[];
      if (!mounted) return;
      if (options.isEmpty) {
        throw Exception('Aucun flux autorisé trouvé dans les add-ons activés.');
      }
      Map<String, dynamic>? selected;
      if (options.length == 1) {
        selected = options.first;
      } else {
        selected = await showDialog<Map<String, dynamic>>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: _surface,
            title: const Text('Choisir une source vidéo'),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final option in options)
                    ListTile(
                      leading: const Icon(Icons.play_circle_outline, color: _red),
                      title: Text((option['sourceName'] ?? 'Add-on').toString()),
                      subtitle: Text([
                        (option['quality'] ?? '').toString(),
                        (option['language'] ?? '').toString(),
                        (option['format'] ?? '').toString().toUpperCase(),
                      ].where((value) => value.isNotEmpty).join(' · ').isEmpty
                          ? 'Flux vidéo disponible'
                          : [
                              (option['quality'] ?? '').toString(),
                              (option['language'] ?? '').toString(),
                              (option['format'] ?? '').toString().toUpperCase(),
                            ].where((value) => value.isNotEmpty).join(' · ')),
                      onTap: () => Navigator.pop(dialogContext, option),
                    ),
                ],
              ),
            ),
          ),
        );
      }
      if (selected == null || !mounted) return;
      Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(
        builder: (_) => _DirectSourcePlayerPage(
          url: (selected!['url'] ?? '').toString(),
          title: (episodeTitle ?? widget.item['title'] ?? 'Lecture').toString(),
        ),
      ));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lecture indisponible : $error')));
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final backdrop = (item['backdropUrl'] ?? item['posterUrl'] ?? '').toString();
    final isSeries = item['mediaType'] != 'movie' && item['type'] == 'show';
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snapshot) {
            final details = snapshot.data ?? item;
            final title = (details['title'] ?? item['title'] ?? '').toString();
            final overview = (details['overview'] ?? details['summary'] ?? item['summary'] ?? 'Aucun résumé disponible.').toString();
            final cast = details['cast'] is List ? details['cast'] as List : const [];
            final seasons = details['seasons'] is List ? details['seasons'] as List : const [];
            final width = MediaQuery.of(context).size.width;
            final wide = width >= 850;
            final heroHeight = wide ? 570.0 : 510.0;
            return ListView(
              padding: EdgeInsets.zero,
              children: [
                SizedBox(
                  height: heroHeight,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (backdrop.isNotEmpty)
                        CachedNetworkImage(
                          imageUrl: backdrop,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          errorWidget: (_, __, ___) => const ColoredBox(color: _surface),
                        )
                      else
                        const ColoredBox(color: _surface),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: .58),
                              Colors.black.withValues(alpha: .12),
                              _background.withValues(alpha: .92),
                              _background,
                            ],
                            stops: const [0, .30, .78, 1],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        left: 12,
                        right: 12,
                        child: Row(
                          children: [
                            Material(
                              color: Colors.black.withValues(alpha: .48),
                              shape: const CircleBorder(),
                              child: IconButton(
                                tooltip: 'Retour',
                                onPressed: () => Navigator.of(context).maybePop(),
                                icon: const Icon(Icons.arrow_back_rounded),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text('ULTIMATE STREAM', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.8, fontSize: 13)),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1180),
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(wide ? 42 : 22, 20, wide ? 42 : 22, 28),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.circular(4)),
                                    child: Text(isSeries ? 'SÉRIE' : 'FILM', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    title,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: wide ? 48 : 34, height: 1.04, fontWeight: FontWeight.w900, letterSpacing: -.6, shadows: const [Shadow(color: Colors.black87, blurRadius: 18)]),
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 9,
                                    runSpacing: 8,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      if ((details['year'] ?? item['year'] ?? '').toString().isNotEmpty)
                                        _detailMeta(Icons.calendar_today_outlined, (details['year'] ?? item['year']).toString()),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  ConstrainedBox(
                                    constraints: BoxConstraints(maxWidth: wide ? 680 : 560),
                                    child: Text(overview, maxLines: wide ? 4 : 3, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white.withValues(alpha: .92), fontSize: wide ? 15 : 14, height: 1.55)),
                                  ),
                                  const SizedBox(height: 22),
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 10,
                                    children: [
                                      FilledButton.icon(
                                        style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 15), textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                                        onPressed: _starting ? null : _play,
                                        icon: _starting ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.play_arrow_rounded, size: 25),
                                        label: Text(_starting ? 'Recherche d’une source…' : 'Lecture'),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: _savingFavorite ? null : () => _saveToList(details),
                                        icon: _savingFavorite
                                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                                            : const Icon(Icons.bookmark_add_outlined),
                                        label: Text(_savingFavorite ? 'Ajout…' : 'Ma liste'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.white,
                                          side: const BorderSide(color: Colors.white54),
                                          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (snapshot.connectionState == ConnectionState.waiting) ...[
                                    const SizedBox(height: 16),
                                    const LinearProgressIndicator(color: _red),
                                  ],
                                  if (snapshot.hasError)
                                    Padding(padding: const EdgeInsets.only(top: 10), child: Text('Certaines informations ne sont pas disponibles pour le moment.', style: TextStyle(color: Colors.white.withValues(alpha: .7), fontSize: 12))),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(wide ? 42 : 20, 8, wide ? 42 : 20, 42),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (cast.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            const Text('Distribution', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 9,
                              runSpacing: 9,
                              children: [
                                for (final person in cast.take(12))
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                                    decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white.withValues(alpha: .06))),
                                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                                      Text((person['name'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
                                      if ((person['character'] ?? '').toString().isNotEmpty)
                                        Text((person['character'] ?? '').toString(), style: const TextStyle(color: _muted, fontSize: 12)),
                                    ]),
                                  ),
                              ],
                            ),
                          ],
                          if (seasons.isNotEmpty) ...[
                            const SizedBox(height: 30),
                            const Text('Épisodes et saisons', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 10),
                            for (final season in seasons)
                              Builder(builder: (context) {
                                final seasonNumber = (season['seasonNumber'] as num?)?.toInt() ?? 0;
                                final future = _episodeFutures[seasonNumber];
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(10)),
                                  child: ExpansionTile(
                                    shape: const RoundedRectangleBorder(),
                                    collapsedShape: const RoundedRectangleBorder(),
                                    title: Text((season['name'] ?? 'Saison').toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
                                    subtitle: Text('${season['episodeCount'] ?? 0} épisodes', style: const TextStyle(color: _muted)),
                                    onExpansionChanged: (expanded) {
                                      if (expanded && !_episodeFutures.containsKey(seasonNumber)) {
                                        setState(() => _episodeFutures[seasonNumber] = _loadSeasonEpisodes(seasonNumber));
                                      }
                                    },
                                    children: [
                                      if (future == null)
                                        const ListTile(title: Text('Ouvrez cette saison pour charger les épisodes.'))
                                      else
                                        FutureBuilder<List<Map<String, dynamic>>>(
                                          future: future,
                                          builder: (context, episodeSnapshot) {
                                            if (episodeSnapshot.connectionState != ConnectionState.done) return const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator(color: _red)));
                                            final episodes = episodeSnapshot.data ?? [];
                                            if (episodes.isEmpty) return const ListTile(title: Text('Aucun épisode disponible.'));
                                            return Column(children: [
                                              for (final episode in episodes)
                                                ListTile(
                                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                                                  leading: ClipRRect(
                                                    borderRadius: BorderRadius.circular(6),
                                                    child: episode['stillUrl'] == null
                                                        ? Container(width: 104, height: 60, color: _background, child: const Icon(Icons.play_circle_outline))
                                                        : CachedNetworkImage(imageUrl: episode['stillUrl'].toString(), width: 104, height: 60, fit: BoxFit.cover),
                                                  ),
                                                  title: Text('${episode['episodeNumber'] ?? ''}. ${episode['title'] ?? 'Épisode'}', style: const TextStyle(fontWeight: FontWeight.w700)),
                                                  subtitle: Text((episode['overview'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted)),
                                                  trailing: IconButton(icon: const Icon(Icons.play_circle_fill_rounded, color: _red, size: 30), onPressed: () => _play(seasonNumber: seasonNumber, episodeNumber: (episode['episodeNumber'] as num?)?.toInt(), episodeTitle: (episode['title'] ?? 'Épisode').toString())),
                                                ),
                                            ]);
                                          },
                                        ),
                                    ],
                                  ),
                                );
                              }),
                          ],
                          if (cast.isEmpty && seasons.isEmpty)
                            const Text('Les informations complémentaires ne sont pas disponibles.', style: TextStyle(color: _muted)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _detailMeta(IconData icon, String label) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 15, color: Colors.white70),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
    ]);
  }

}

class _DirectSourcePlayerPage extends StatefulWidget {
  const _DirectSourcePlayerPage({required this.url, required this.title});
  final String url;
  final String title;

  @override
  State<_DirectSourcePlayerPage> createState() => _DirectSourcePlayerPageState();
}

class _DirectSourcePlayerPageState extends State<_DirectSourcePlayerPage> {
  late final Player _player = Player(
    configuration: const PlayerConfiguration(
      bufferSize: 64 * 1024 * 1024,
      protocolWhitelist: [
        'http', 'https', 'tcp', 'tls', 'crypto',
        'rtmp', 'rtmps', 'rtsp', 'udp', 'rtp', 'srt', 'rist',
      ],
    ),
  );
  late final VideoController _controller = VideoController(_player);
  String? _error;
  bool _opening = true;
  bool _controlsVisible = true;
  double _speed = 1.0;
  int _attempt = 0;
  Timer? _hideControlsTimer;
  bool _isSeekingPlayback = false;
  Duration _pendingSeekPosition = Duration.zero;

  @override
  void initState() {
    super.initState();
    _enterFullscreen();
    _openSource();
  }

  Future<void> _enterFullscreen() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  Future<void> _restoreSystemUi() async {
    _hideControlsTimer?.cancel();
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  String _streamTypeLabel() {
    final uri = Uri.tryParse(widget.url);
    final path = (uri?.path ?? '').toLowerCase();
    final extension = path.contains('.') ? path.split('.').last : '';
    const labels = <String, String>{
      'm3u8': 'HLS / M3U8', 'm3u': 'Playlist M3U', 'ts': 'MPEG-TS',
      'mpd': 'MPEG-DASH', 'mp4': 'MP4', 'm4v': 'M4V',
      'mkv': 'Matroska', 'mov': 'QuickTime', 'webm': 'WebM',
      'flv': 'FLV', 'avi': 'AVI', 'mp3': 'Audio MP3',
      'aac': 'Audio AAC', 'm4a': 'Audio M4A', 'ogg': 'Audio OGG',
      'opus': 'Audio Opus',
    };
    if (labels.containsKey(extension)) return labels[extension]!;
    switch (uri?.scheme.toLowerCase()) {
      case 'rtmp':
      case 'rtmps': return 'RTMP';
      case 'rtsp': return 'RTSP';
      case 'udp':
      case 'rtp': return 'Transport UDP/RTP';
      case 'srt': return 'SRT';
      case 'rist': return 'RIST';
      default: return 'Flux réseau automatique';
    }
  }

  bool _isSupportedNetworkUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null || !uri.hasAuthority || uri.host.isEmpty) return false;
    return const {
      'http', 'https', 'rtmp', 'rtmps', 'rtsp', 'udp', 'rtp', 'srt', 'rist',
    }.contains(uri.scheme.toLowerCase());
  }

  Future<void> _openSource() async {
    if (!_isSupportedNetworkUrl(widget.url)) {
      if (mounted) {
        setState(() {
          _opening = false;
          _error = 'Adresse de flux invalide ou protocole réseau non pris en charge.';
          _controlsVisible = true;
        });
      }
      return;
    }
    final attempt = ++_attempt;
    if (mounted) setState(() { _opening = true; _error = null; _controlsVisible = true; });
    try {
      // Stop the previous session before retrying or switching the source.
      await _player.stop();
      if (!mounted || attempt != _attempt) return;
      await _player.open(Media(widget.url.trim())).timeout(
        const Duration(seconds: 35),
        onTimeout: () => throw TimeoutException('Le flux ne répond pas après 35 secondes.'),
      );
      if (mounted && attempt == _attempt) {
        setState(() => _opening = false);
        _scheduleControlsHide();
      }
    } catch (error) {
      if (attempt == _attempt) {
        try {
          await _player.stop();
        } catch (_) {
          // Keep the original playback error for the user.
        }
      }
      if (mounted && attempt == _attempt) {
        final message = error is TimeoutException
            ? 'Le flux ne répond pas après 35 secondes. Vérifie la source ou réessaie.'
            : error.toString();
        setState(() { _opening = false; _error = message; _controlsVisible = true; });
      }
    }
  }

  String _formatPlaybackTime(Duration value) {
    final totalSeconds = value.inSeconds < 0 ? 0 : value.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$mm:$ss' : '$mm:$ss';
  }

  void _beginPlaybackSeek(double value) {
    _hideControlsTimer?.cancel();
    setState(() {
      _isSeekingPlayback = true;
      _pendingSeekPosition = Duration(milliseconds: value.round());
      _controlsVisible = true;
    });
  }

  void _updatePlaybackSeek(double value) {
    setState(() {
      _pendingSeekPosition = Duration(milliseconds: value.round());
    });
  }

  Future<void> _finishPlaybackSeek(double value) async {
    final target = Duration(milliseconds: value.round());
    setState(() {
      _pendingSeekPosition = target;
      _isSeekingPlayback = false;
    });
    try {
      await _player.seek(target);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cette source ne permet pas de déplacer la lecture.')),
        );
      }
    }
    _scheduleControlsHide();
  }

  Widget _playbackTimeline() {
    return StreamBuilder<Duration>(
      stream: _player.stream.duration,
      initialData: _player.state.duration,
      builder: (context, durationSnapshot) {
        final duration = durationSnapshot.data ?? Duration.zero;
        if (duration <= Duration.zero) return const SizedBox.shrink();
        return StreamBuilder<Duration>(
          stream: _player.stream.position,
          initialData: _player.state.position,
          builder: (context, positionSnapshot) {
            final livePosition = positionSnapshot.data ?? Duration.zero;
            final position = _isSeekingPlayback ? _pendingSeekPosition : livePosition;
            final maxMs = duration.inMilliseconds.toDouble();
            final value = position.inMilliseconds.toDouble().clamp(0.0, maxMs);
            return Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: _red,
                      inactiveTrackColor: Colors.white30,
                      thumbColor: _red,
                      overlayColor: _red.withValues(alpha: 0.18),
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                    ),
                    child: Slider(
                      min: 0,
                      max: maxMs,
                      value: value,
                      onChangeStart: _beginPlaybackSeek,
                      onChanged: _updatePlaybackSeek,
                      onChangeEnd: _finishPlaybackSeek,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_formatPlaybackTime(position),
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                      Text(_formatPlaybackTime(duration),
                        style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _scheduleControlsHide() {
    _hideControlsTimer?.cancel();
    if (!_controlsVisible || _opening || _error != null) return;
    _hideControlsTimer = Timer(Duration(seconds: _playerControlsHideDelaySeconds.value), () {
      if (mounted && _player.state.playing) setState(() => _controlsVisible = false);
    });
  }

  void _showControls() {
    if (!_controlsVisible) {
      setState(() => _controlsVisible = true);
    }
    _scheduleControlsHide();
  }

  Future<void> _togglePlayback() async {
    if (_player.state.playing) {
      await _player.pause();
      _hideControlsTimer?.cancel();
      if (mounted) setState(() => _controlsVisible = true);
    } else {
      await _player.play();
      _showControls();
    }
  }

  Future<void> _chooseSpeed() async {
    const speeds = <double>[0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0];
    final selected = await showModalBottomSheet<double>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(padding: EdgeInsets.all(18), child: Text('Vitesse de lecture', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          for (final speed in speeds)
            ListTile(
              leading: Icon(speed == _speed ? Icons.check_circle : Icons.speed, color: speed == _speed ? _red : Colors.white70),
              title: Text(speed == 1.0 ? 'Normale' : '$speed×'),
              onTap: () => Navigator.pop(context, speed),
            ),
        ],
      )),
    );
    if (selected == null || !mounted) return;
    await _player.setRate(selected);
    if (mounted) setState(() => _speed = selected);
    _showControls();
  }

  String _trackLabel(dynamic track, String fallback) {
    final title = (track.title ?? '').toString().trim();
    final language = (track.language ?? '').toString().trim();
    if (title.isNotEmpty) return title;
    if (language.isNotEmpty) return language.toUpperCase();
    if (track.id == 'auto') return fallback;
    if (track.id == 'no') return 'Désactivé';
    return 'Piste ${track.id}';
  }

  Future<void> _chooseAudioTrack() async {
    final tracks = _player.state.tracks.audio;
    if (!mounted) return;
    if (tracks.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aucune autre langue audio proposée par cette source.')));
      _showControls();
      return;
    }
    final selected = await showModalBottomSheet<AudioTrack>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(padding: EdgeInsets.all(18), child: Text('Langue audio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          for (final track in tracks)
            ListTile(
              leading: const Icon(Icons.volume_up_rounded),
              title: Text(_trackLabel(track, 'Automatique')),
              onTap: () => Navigator.pop(context, track),
            ),
        ],
      )),
    );
    if (selected != null) await _player.setAudioTrack(selected);
    _showControls();
  }

  Future<void> _chooseSubtitleTrack() async {
    final tracks = _player.state.tracks.subtitle.toList();
    if (!tracks.any((track) => track.id == 'no')) tracks.insert(0, SubtitleTrack.no());
    if (!mounted) return;
    final selected = await showModalBottomSheet<SubtitleTrack>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(padding: EdgeInsets.all(18), child: Text('Sous-titres', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          for (final track in tracks)
            ListTile(
              leading: Icon(track.id == 'no' ? Icons.closed_caption_disabled : Icons.closed_caption, color: track.id == 'no' ? Colors.white70 : _red),
              title: Text(track.id == 'no' ? 'Désactivés' : _trackLabel(track, 'Automatique')),
              trailing: _player.state.track.subtitle.id == track.id ? const Icon(Icons.check_circle, color: _red) : null,
              onTap: () => Navigator.pop(context, track),
            ),
        ],
      )),
    );
    if (selected != null) await _player.setSubtitleTrack(selected);
    _showControls();
  }

  @override
  void dispose() {
    _attempt++;
    _hideControlsTimer?.cancel();
    _player.dispose();
    _restoreSystemUi();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLive = RegExp(r'\\b(live|direct)\\b', caseSensitive: false).hasMatch(widget.title);
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _showControls,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Video(
              controller: _controller,
              controls: (state) => const SizedBox.shrink(),
            ),
            if (_opening)
              const ColoredBox(
                color: Color(0x88000000),
                child: Center(child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(width: 40, height: 40, child: CircularProgressIndicator(color: _red, strokeWidth: 3)),
                    SizedBox(height: 14),
                    Text('Connexion au flux…', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                  ],
                )),
              ),
            if (_error != null)
              ColoredBox(
                color: const Color(0xDD000000),
                child: Center(child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.wifi_off_rounded, color: _red, size: 46),
                    const SizedBox(height: 12),
                    const Text('Lecture indisponible', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 18),
                    FilledButton.icon(onPressed: _openSource, icon: const Icon(Icons.refresh_rounded), label: const Text('Réessayer')),
                  ]),
                )),
              ),
            if (_controlsVisible && _error == null)
              DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xB8000000), Colors.transparent, Colors.transparent, Color(0xD9000000)], stops: [0, 0.28, 0.58, 1]),
                ),
                child: SafeArea(child: Column(children: [
                  Row(children: [
                    IconButton(
                      tooltip: 'Retour',
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800))),
                    if (isLive)
                      Container(margin: const EdgeInsets.only(right: 14), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.circular(5)), child: const Text('● LIVE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900))),
                    if (!isLive)
                      Padding(padding: const EdgeInsets.only(right: 14), child: Text(_streamTypeLabel(), style: const TextStyle(color: Colors.white70, fontSize: 11))),
                  ]),
                  const Spacer(),
                  Center(
                    child: StreamBuilder<bool>(
                      stream: _player.stream.playing,
                      initialData: _player.state.playing,
                      builder: (context, snapshot) => IconButton(
                        iconSize: 68,
                        onPressed: _togglePlayback,
                        icon: Icon(snapshot.data == true ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded, color: Colors.white),
                      ),
                    ),
                  ),
                  const Spacer(),
                  _playbackTimeline(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _fullscreenAction(Icons.audiotrack_rounded, 'Audio', _chooseAudioTrack),
                        _fullscreenAction(Icons.closed_caption_rounded, 'Sous-titres', _chooseSubtitleTrack),
                        _fullscreenAction(Icons.speed_rounded, _speed == 1 ? 'Vitesse' : '$_speed×', _chooseSpeed),
                        _fullscreenAction(Icons.refresh_rounded, 'Recharger', _openSource),
                      ],
                    ),
                  ),
                ])),
              ),
            if (!_opening && _error == null)
              StreamBuilder<bool>(
                stream: _player.stream.buffering,
                initialData: false,
                builder: (context, snapshot) => snapshot.data == true
                    ? const Stack(
                        children: [
                          Align(
                            alignment: Alignment.topCenter,
                            child: LinearProgressIndicator(
                              minHeight: 3,
                              color: _red,
                              backgroundColor: Colors.white12,
                            ),
                          ),
                          Center(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Color(0xB8000000),
                                borderRadius: BorderRadius.all(Radius.circular(12)),
                              ),
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 19,
                                      height: 19,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: _red,
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'Reconnexion au flux…',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _fullscreenAction(IconData icon, String label, VoidCallback onPressed) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 19, color: Colors.white),
      label: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
      style: TextButton.styleFrom(backgroundColor: Colors.black45, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
    );
  }
}

class _WelcomeHero extends StatelessWidget {
  const _WelcomeHero();
  @override Widget build(BuildContext context) => Container(width: double.infinity, height: 340, margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF64151C), Color(0xFF211012), Color(0xFF090909)])),
    child: const Padding(padding: EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('ULTIMATE STREAM', style: TextStyle(color: _red, fontWeight: FontWeight.w900, letterSpacing: 2)), SizedBox(height: 12),
      Text('Tout votre divertissement.\nAu même endroit.', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, height: 1.05)),
      SizedBox(height: 12), Text('Films et séries de votre bibliothèque personnelle.', style: TextStyle(color: Colors.white70)),
    ])));
}

class _StreamingHero extends StatelessWidget {
  const _StreamingHero({
    required this.item,
    required this.imageUrl,
    required this.onDetails,
    required this.onExplore,
  });

  final Map<String, dynamic> item;
  final String? imageUrl;
  final VoidCallback onDetails;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 850;
    final heroHeight = wide ? 560.0 : 470.0;
    final posterUrl = (item['posterUrl'] ?? '').toString();
    final imageHeaders = posterUrl.isNotEmpty && imageUrl == posterUrl
        ? null
        : {'Authorization': 'Bearer $_apiKey'};
    final title = (item['title'] ?? 'À découvrir').toString();
    final summary = (item['summary'] ?? '').toString();
    final year = (item['year'] ?? '').toString();
    final type = (item['type'] ?? item['mediaType'] ?? '').toString();
    final metadata = [
      if (year.isNotEmpty) year,
      if (type == 'movie' || type == 'film') 'Film',
      if (type == 'show' || type == 'tv') 'Série',
    ];

    return SizedBox(
      height: heroHeight,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl != null)
            CachedNetworkImage(
              imageUrl: imageUrl!,
              httpHeaders: imageHeaders,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorWidget: (_, __, ___) =>
                  const ColoredBox(color: _surface),
            )
          else
            const ColoredBox(color: _surface),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x99000000),
                  Color(0x16000000),
                  Color(0xF5080808),
                ],
                stops: [0, 0.42, 1],
              ),
            ),
          ),
          Positioned(
            left: wide ? 56 : 22,
            right: wide ? 56 : 22,
            bottom: wide ? 54 : 30,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 4,
                        height: 16,
                        decoration: BoxDecoration(
                          color: _red,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 9),
                      const Text(
                        'ULTIMATE STREAM  •  À LA UNE',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: wide ? 46 : 32,
                      height: 1.02,
                      fontWeight: FontWeight.w900,
                      shadows: const [
                        Shadow(color: Colors.black, blurRadius: 16),
                      ],
                    ),
                  ),
                  if (metadata.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      metadata.join('  •  '),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  if (summary.isNotEmpty) ...[
                    const SizedBox(height: 9),
                    Text(
                      summary,
                      maxLines: wide ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        height: 1.4,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: onDetails,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Voir le titre'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 13,
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: onExplore,
                        icon: const Icon(Icons.grid_view_rounded),
                        label: const Text('Explorer'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white54),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 13,
                          ),
                        ),
                      ),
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

class _PosterRail extends StatelessWidget {
  const _PosterRail({
    required this.title,
    required this.items,
    required this.imageFor,
    required this.onTap,
  });

  final String title;
  final List<Map<String, dynamic>> items;
  final String? Function(Map<String, dynamic>) imageFor;
  final ValueChanged<Map<String, dynamic>> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text(
              title,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 205,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 11),
              itemBuilder: (context, index) {
                final item = items[index];
                final image = imageFor(item);
                final posterUrl = (item['posterUrl'] ?? '').toString();
                return SizedBox(
                  width: 128,
                  child: InkWell(
                    onTap: () => onTap(item),
                    borderRadius: BorderRadius.circular(7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(7),
                            child: SizedBox(
                              width: double.infinity,
                              child: image == null
                                  ? Container(
                                      color: _surface,
                                      child: const Icon(
                                        Icons.movie_outlined,
                                        color: _muted,
                                      ),
                                    )
                                  : CachedNetworkImage(
                                      imageUrl: image,
                                      httpHeaders: posterUrl.isNotEmpty
                                          ? null
                                          : {'Authorization': 'Bearer $_apiKey'},
                                      fit: BoxFit.cover,
                                      placeholder: (_, __) =>
                                          Container(color: _surface),
                                      errorWidget: (_, __, ___) =>
                                          Container(color: _surface),
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          (item['title'] ?? '').toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ExploreCard extends StatelessWidget {
  const _ExploreCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 292,
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Ink(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colors,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, size: 30, color: Colors.white),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key, required this.title, required this.subtitle, required this.icon, required this.message});
  final String title;
  final String subtitle;
  final IconData icon;
  final String message;
  @override State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  late Future<List<Map<String, dynamic>>> _favorites;
  @override void initState() { super.initState(); _favorites = _loadFavorites(); }
  Future<void> _refresh() async { final next = _loadFavorites(); setState(() => _favorites = next); await next; }
  @override Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _favorites, builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator(color: _red));
      }
      if (snapshot.hasError) {
        return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.cloud_off_outlined, size: 48, color: _red),
        const SizedBox(height: 12),
        Text(snapshot.error.toString().replaceFirst('Exception: ', ''), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Réessayer')),
        ]));
      }
      final items = snapshot.data ?? [];
      if (items.isEmpty) {
        return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(widget.icon, size: 58, color: _red),
        const SizedBox(height: 16),
        Text(widget.title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text('Votre liste est vide. Ajoutez un film ou une série depuis sa fiche.', style: TextStyle(color: _muted), textAlign: TextAlign.center),
        ]));
      }
      return RefreshIndicator(color: _red, onRefresh: _refresh, child: ListView.separated(
        padding: const EdgeInsets.all(16), itemCount: items.length,
        separatorBuilder: (_, __) => const Divider(color: Color(0xFF303030)),
        itemBuilder: (context, index) {
          final item = items[index];
          return ListTile(
            leading: SizedBox(width: 54, height: 76, child: (item['poster_url'] ?? '').toString().isEmpty
              ? const Icon(Icons.bookmark, color: _red)
              : CachedNetworkImage(
                  imageUrl: (item['poster_url'] ?? '').toString(), fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => const Icon(Icons.bookmark, color: _red),
                )),
            title: Text((item['title'] ?? 'Sans titre').toString()),
            subtitle: Text((item['year'] ?? '').toString()),
            trailing: IconButton(
              tooltip: 'Retirer de Ma liste',
              icon: const Icon(Icons.bookmark_remove_outlined),
              onPressed: () async {
                try {
                  await _favoriteRequest('DELETE', itemId: (item['item_id'] ?? '').toString(), type: (item['item_type'] ?? '').toString());
                  await _refresh();
                } catch (error) {
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
                }
              },
            ),
            onTap: () => _openDetailsPage(context, {
              'id': item['item_id'],
              'tmdbId': int.tryParse((item['item_id'] ?? '').toString()),
              'mediaType': item['item_type'] == 'movie' ? 'movie' : 'tv',
              'type': item['item_type'],
              'title': item['title'],
              'year': item['year'],
              'summary': item['summary'],
              'posterUrl': item['poster_url'],
            }),
          );
        },
      ));
    });
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'U',
          style: TextStyle(
            color: _red,
            fontSize: 32,
            fontWeight: FontWeight.w900,
            height: 1,
          ),
        ),
        if (!compact) ...[
          const SizedBox(width: 7),
          const Text(
            'ULTIMATE STREAM',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.7,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }
}


class SportsPage extends StatefulWidget {
  const SportsPage({super.key});
  @override
  State<SportsPage> createState() => _SportsPageState();
}

class _SportsPageState extends State<SportsPage> {
  int _section = 0;
  String _genre = '';
  late Future<Map<String, dynamic>> _catalog;

  static const _sections = ['En direct', 'Résumés', 'Découvrir'];
  static const _sports = [
    'Football', 'Cricket', 'Basketball', 'Motorsport', 'Moto', 'Esports', 'Tennis', 'Baseball',
    'Hockey', 'Rugby', 'American Football', 'MMA', 'Golf', 'Darts',
    'Premier League', 'Championship', 'Serie A', 'LaLiga', 'Bundesliga',
    'Ligue 1', 'FA Cup', 'Champions League', 'Europa League',
    'UEFA Nations League', 'DFB Cup',
  ];

  @override
  void initState() {
    super.initState();
    _catalog = _loadCatalog();
  }

  Future<Map<String, dynamic>> _loadCatalog() {
    final query = <String, String>{'section': ['live', 'highlights', 'discover'][_section]};
    if (_genre.isNotEmpty) query['genre'] = _genre;
    final path = Uri(path: '/api/app/sports/catalog', queryParameters: query).toString();
    return _fetchAppJson(path);
  }

  void _selectSection(int index) {
    setState(() {
      _section = index;
      _genre = '';
      _catalog = _loadCatalog();
    });
  }

  Future<void> _filterGenre(String genre) async {
    setState(() {
      _genre = _genre == genre ? '' : genre;
      _catalog = _loadCatalog();
    });
  }

  Future<void> _openSportsItem(Map<String, dynamic> item) async {
    try {
      final sourceId = (item['sourceId'] ?? '').toString();
      final itemId = (item['sourceItemId'] ?? '').toString();
      final mediaType = (item['mediaType'] ?? '').toString();
      final query = Uri(queryParameters: {'sourceId': sourceId, 'itemId': itemId, 'type': mediaType}).query;
      final result = await _fetchAppJson('/api/app/sports/streams?$query');
      final raw = result['streams'];
      final streams = raw is List ? raw.whereType<Map>().map((entry) => Map<String, dynamic>.from(entry)).toList() : <Map<String, dynamic>>[];
      if (!mounted) return;
      if (streams.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aucun flux HTTPS direct disponible pour cet événement.')));
        return;
      }
      Map<String, dynamic>? selected = streams.first;
      if (streams.length > 1) {
        selected = await showModalBottomSheet<Map<String, dynamic>>(
          context: context,
          backgroundColor: _surface,
          builder: (context) => SafeArea(child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(padding: EdgeInsets.all(18), child: Text('Choisir une source', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
              for (final stream in streams)
                ListTile(
                  leading: const Icon(Icons.play_circle_outline, color: _red),
                  title: Text((stream['title'] ?? 'Flux vidéo').toString()),
                  subtitle: Text([stream['quality'], stream['language']].where((value) => value != null && value.toString().isNotEmpty).join(' · ')),
                  onTap: () => Navigator.pop(context, stream),
                ),
            ],
          )),
        );
      }
      if (selected == null || !mounted) return;
      final mediaUrl = (selected['url'] ?? '').toString();
      if (!mediaUrl.startsWith('https://')) throw Exception('URL vidéo HTTPS invalide.');
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _DirectSourcePlayerPage(
        url: mediaUrl,
        title: (item['title'] ?? 'Ultimate Sports').toString(),
      )));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lecture indisponible : $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return RefreshIndicator(
      color: _red,
      onRefresh: () async => setState(() => _catalog = _loadCatalog()),
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('sports-page'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(compact ? 16 : 34, 24, compact ? 16 : 34, 36),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(compact ? 20 : 30),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(colors: [Color(0xFF351014), Color(0xFF171717), Color(0xFF101820)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(children: [Icon(Icons.sports_soccer_rounded, color: _red, size: 25), SizedBox(width: 9), Text('ULTIMATE SPORTS', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w800, letterSpacing: 1.5))]),
              const SizedBox(height: 14),
              Text('Le sport, en direct et en vidéo', style: TextStyle(fontSize: compact ? 25 : 34, fontWeight: FontWeight.w900, color: Colors.white)),
              const SizedBox(height: 8),
              const Text('Matchs, chaînes sportives, résumés et temps forts réunis dans un seul espace.', style: TextStyle(color: Colors.white70, height: 1.5)),
            ]),
          ),
          const SizedBox(height: 22),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < _sections.length; i++)
              ChoiceChip(
                label: Text(_sections[i]), selected: _section == i,
                onSelected: (_) => _selectSection(i),
                selectedColor: _red.withValues(alpha: .24),
                side: BorderSide(color: _section == i ? _red : Colors.white12),
                labelStyle: TextStyle(color: Colors.white, fontWeight: _section == i ? FontWeight.w800 : FontWeight.w500),
              ),
          ]),
          if (_section != 0) ...[
            const SizedBox(height: 18),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final sport in _sports)
                FilterChip(
                  label: Text(sport), selected: _genre == sport,
                  onSelected: (_) => _filterGenre(sport),
                  selectedColor: _red.withValues(alpha: .24),
                  checkmarkColor: Colors.white,
                ),
            ]),
          ],
          const SizedBox(height: 24),
          Row(children: [
            Icon(_section == 0 ? Icons.sensors_rounded : _section == 1 ? Icons.video_library_outlined : Icons.explore_outlined, color: _red),
            const SizedBox(width: 10),
            Expanded(child: Text(_genre.isNotEmpty ? _genre : _sections[_section], style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800))),
            IconButton(tooltip: 'Actualiser', onPressed: () => setState(() => _catalog = _loadCatalog()), icon: const Icon(Icons.refresh)),
          ]),
          const SizedBox(height: 12),
          FutureBuilder<Map<String, dynamic>>(
            future: _catalog,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(42), child: Center(child: CircularProgressIndicator(color: _red)));
              if (snapshot.hasError) return _sportsMessage(Icons.cloud_off_outlined, 'Impossible de charger les événements sportifs.', snapshot.error.toString());
              final raw = snapshot.data?['items'];
              final items = raw is List ? raw.whereType<Map>().map((entry) => Map<String, dynamic>.from(entry)).toList() : <Map<String, dynamic>>[];
              if (items.isEmpty) return _sportsMessage(Icons.sports_outlined, 'Aucun contenu dans cette section.', 'Vérifie que les add-ons sportifs sont installés et activés dans le panneau d’administration puis dans Paramètres → Add-ons.');
              final width = MediaQuery.sizeOf(context).width;
              final columns = width >= 1200 ? 5 : width >= 850 ? 4 : width >= 560 ? 3 : 2;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: columns, crossAxisSpacing: 12, mainAxisSpacing: 16, childAspectRatio: _section == 1 ? 1.18 : .82),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final poster = (item['backdropUrl'] ?? item['posterUrl'] ?? '').toString();
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _openSportsItem(item),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: Stack(fit: StackFit.expand, children: [
                          if (poster.isNotEmpty) CachedNetworkImage(imageUrl: poster, fit: BoxFit.cover, errorWidget: (_, __, ___) => const ColoredBox(color: _surface, child: Icon(Icons.sports, color: _muted)))
                          else const ColoredBox(color: _surface, child: Icon(Icons.sports, color: _muted, size: 34)),
                          if (_section == 0) const Positioned(left: 8, top: 8, child: DecoratedBox(decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.all(Radius.circular(4))), child: Padding(padding: EdgeInsets.symmetric(horizontal: 7, vertical: 4), child: Text('SPORT', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900))))),
                          const Positioned(right: 7, bottom: 7, child: CircleAvatar(radius: 16, backgroundColor: Color(0xCC000000), child: Icon(Icons.play_arrow_rounded, color: Colors.white))),
                        ]),
                      )),
                      const SizedBox(height: 8),
                      Text((item['title'] ?? 'Événement sportif').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                      const SizedBox(height: 3),
                      Text((item['sourceName'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted, fontSize: 11)),
                    ]),
                  );
                },
              );
            },
          ),
        ]),
      ),
    );
  }

  Widget _sportsMessage(IconData icon, String title, String message) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white10)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 30, color: Colors.white70),
      const SizedBox(height: 12),
      Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 7),
      Text(message, style: const TextStyle(color: _muted, height: 1.5)),
    ]),
  );
}

class SourceCatalogPage extends StatefulWidget {
  const SourceCatalogPage({super.key, required this.title, required this.type, required this.emptyMessage});
  final String title;
  final String type;
  final String emptyMessage;
  @override
  State<SourceCatalogPage> createState() => _SourceCatalogPageState();
}

class _SourceCatalogPageState extends State<SourceCatalogPage> {
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _items = [];
  int _page = 0;
  int _totalPages = 1;
  bool _loading = true;
  bool _loadingMore = false;
  Object? _error;
  bool _hasLoaded = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadFirstPage();
  }

  @override
  void didUpdateWidget(covariant SourceCatalogPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.type != widget.type) _loadFirstPage();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _loadingMore || _loading) return;
    if (_scrollController.position.extentAfter < 700) _loadNextPage();
  }

  Future<Map<String, dynamic>> _requestPage(int page) async {
    if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) throw const _CatalogConfigurationException();
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.parse('$base/api/app/unified-catalog').replace(queryParameters: {'type': widget.type, 'page': '$page'});
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
    try {
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
      final response = await request.close().timeout(const Duration(seconds: 35));
      final body = await response.transform(utf8.decoder).join();
      dynamic decoded;
      try { decoded = jsonDecode(body); } catch (_) {
        throw Exception('Réponse invalide du catalogue TMDB (HTTP ${response.statusCode}).');
      }
      if (response.statusCode != 200) {
        final message = decoded is Map ? (decoded['error'] ?? decoded['message']) : null;
        throw Exception(message?.toString() ?? 'Catalogue TMDB indisponible (HTTP ${response.statusCode}).');
      }
      if (decoded is! Map || decoded['items'] is! List) throw Exception('Réponse du catalogue TMDB sans liste de titres.');
      return Map<String, dynamic>.from(decoded);
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _loadFirstPage() async {
    setState(() { _loading = true; _loadingMore = false; _error = null; _items.clear(); _page = 0; _totalPages = 1; _hasLoaded = false; });
    try {
      final result = await _requestPage(1);
      if (!mounted) return;
      final raw = result['items'] as List;
      setState(() {
        _items.addAll(raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)));
        _page = (result['page'] as num?)?.toInt() ?? 1;
        _totalPages = (result['totalPages'] as num?)?.toInt() ?? 1;
        _loading = false;
        _hasLoaded = true;
      });
    } catch (error) {
      if (mounted) setState(() { _error = error; _loading = false; _hasLoaded = true; });
    }
  }

  Future<void> _loadNextPage() async {
    if (_loadingMore || _loading || _page >= _totalPages) return;
    setState(() => _loadingMore = true);
    try {
      final result = await _requestPage(_page + 1);
      if (!mounted) return;
      final existing = _items.map((item) => item['metadataId']?.toString()).whereType<String>().toSet();
      final raw = result['items'] as List;
      final incoming = raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item))
          .where((item) => !existing.contains(item['metadataId']?.toString())).toList();
      setState(() {
        _items.addAll(incoming);
        _page = (result['page'] as num?)?.toInt() ?? _page + 1;
        _totalPages = (result['totalPages'] as num?)?.toInt() ?? _totalPages;
        _loadingMore = false;
      });
    } catch (error) {
      if (mounted) setState(() { _loadingMore = false; _error = error; });
    }
  }

  void _refresh() => _loadFirstPage();

  @override
  Widget build(BuildContext context) {
    if (_loading && _items.isEmpty) return const Center(child: CircularProgressIndicator(color: _red));
    if (_error != null && _items.isEmpty) {
      final missingConfig = _error is _CatalogConfigurationException;
      return Center(child: Padding(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(missingConfig ? Icons.settings_outlined : Icons.cloud_off_outlined, size: 54, color: _red),
            const SizedBox(height: 18),
            Text(widget.title, style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(missingConfig ? widget.emptyMessage : _error.toString().replaceFirst('Exception: ', ''),
              textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, height: 1.5)),
            if (!missingConfig) ...[const SizedBox(height: 18), FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Réessayer'))],
          ],
        )),
      ));
    }
    if (_hasLoaded && _items.isEmpty) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.movie_filter_outlined, size: 52, color: _muted),
        const SizedBox(height: 14),
        Text('Aucun contenu trouvé', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 28), child: Text(
          'Le catalogue TMDB n’a renvoyé aucun titre. Les add-ons servent à trouver les flux vidéo après avoir choisi un film ou une série.',
          textAlign: TextAlign.center, style: TextStyle(color: _muted))),
        const SizedBox(height: 16),
        FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Actualiser')),
      ]));
    }
    return RefreshIndicator(
      onRefresh: _loadFirstPage,
      color: _red,
      child: GridView.builder(
        key: PageStorageKey<String>('catalog-${widget.type}'),
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 190, mainAxisExtent: 285, crossAxisSpacing: 14, mainAxisSpacing: 18),
        itemCount: _items.length + (_loadingMore || _page < _totalPages ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= _items.length) {
            if (_error != null) return Center(child: TextButton.icon(onPressed: _loadNextPage, icon: const Icon(Icons.refresh), label: const Text('Réessayer')));
            return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(color: _red)));
          }
          final item = _items[index];
          final title = (item['title'] ?? 'Sans titre').toString();
          final year = item['year']?.toString() ?? '';
          final poster = (item['posterUrl'] ?? '').toString();
          return InkWell(
            onTap: () => _openDetailsPage(context, item),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: SizedBox(width: double.infinity, child: poster.isEmpty
                  ? Container(color: _surface, child: const Icon(Icons.movie_outlined, size: 42, color: _muted))
                  : CachedNetworkImage(imageUrl: poster, fit: BoxFit.cover, fadeInDuration: Duration.zero,
                      placeholder: (_, __) => Container(color: _surface),
                      errorWidget: (_, __, ___) => Container(color: _surface, child: const Icon(Icons.broken_image_outlined, color: _muted, size: 38))),
              ))),
              const SizedBox(height: 8),
              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
              if (year.isNotEmpty) Text(year, style: const TextStyle(color: _muted, fontSize: 12)),
            ]),
          );
        },
      ),
    );
  }
}

class _CatalogConfigurationException implements Exception {
  const _CatalogConfigurationException();
}

class _SearchDialog extends StatefulWidget {
  const _SearchDialog({required this.onOpenDetails});
  final ValueChanged<Map<String, dynamic>> onOpenDetails;
  @override
  State<_SearchDialog> createState() => _SearchDialogState();
}

class _SearchDialogState extends State<_SearchDialog> {
  final TextEditingController _controller = TextEditingController();
  late final Future<List<Map<String, dynamic>>> _catalogue = _loadCatalogue();

  Future<List<Map<String, dynamic>>> _loadType(String type) async {
    if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) return [];
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.getUrl(Uri.parse('$base/api/app/unified-catalog?type=$type'));
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set('X-Installation-Id', await _getInstallationId());
request.headers.set('X-Profile-Key', await _getActiveProfileKey());
      final response = await request.close().timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return [];
      final decoded = jsonDecode(await response.transform(utf8.decoder).join());
      final raw = decoded is Map ? decoded['items'] : null;
      if (raw is! List) return [];
      return raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
    } catch (_) {
      return [];
    } finally {
      client.close(force: true);
    }
  }

  Future<List<Map<String, dynamic>>> _loadCatalogue() async {
    final results = await Future.wait([_loadType('movie'), _loadType('show')]);
    return [...results[0], ...results[1]];
  }

  String? _image(Map<String, dynamic> item) {
    final poster = (item['posterUrl'] ?? '').toString();
    return poster.isEmpty ? null : poster;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 700;
    return Dialog(
      backgroundColor: const Color(0xFF151515),
      insetPadding: EdgeInsets.symmetric(horizontal: wide ? 48 : 12, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 760, maxHeight: MediaQuery.sizeOf(context).height * 0.82),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(child: Text('Rechercher', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900))),
                  IconButton(tooltip: 'Fermer', onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Films, séries, titres…',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _controller.text.isEmpty
                      ? null
                      : IconButton(tooltip: 'Effacer', onPressed: () { _controller.clear(); setState(() {}); }, icon: const Icon(Icons.close)),
                  filled: true,
                  fillColor: const Color(0xFF252525),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: _catalogue,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: _red));
                    }
                    if (snapshot.hasError || snapshot.data == null || snapshot.data!.isEmpty) {
                      return const Center(
                        child: Text('Aucun catalogue disponible. Activez un add-on compatible.', textAlign: TextAlign.center, style: TextStyle(color: _muted)),
                      );
                    }
                    final query = _controller.text.trim().toLowerCase();
                    if (query.isEmpty) {
                      return const Center(child: Text('Saisissez un titre pour rechercher dans les add-ons.', style: TextStyle(color: _muted)));
                    }
                    final results = snapshot.data!.where((item) {
                      final title = (item['title'] ?? '').toString().toLowerCase();
                      final summary = (item['summary'] ?? '').toString().toLowerCase();
                      return title.contains(query) || summary.contains(query);
                    }).take(60).toList();
                    if (results.isEmpty) {
                      return const Center(child: Text('Aucun résultat trouvé.', style: TextStyle(color: _muted)));
                    }
                    return ListView.separated(
                      itemCount: results.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFF303030)),
                      itemBuilder: (context, index) {
                        final item = results[index];
                        final image = _image(item);
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(vertical: 5),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: SizedBox(
                              width: 48,
                              height: 68,
                              child: image == null
                                  ? const ColoredBox(color: _surface, child: Icon(Icons.movie_outlined, color: _muted))
                                  : CachedNetworkImage(imageUrl: image, fit: BoxFit.cover, errorWidget: (_, __, ___) => const ColoredBox(color: _surface)),
                            ),
                          ),
                          title: Text((item['title'] ?? 'Sans titre').toString(), maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text([
                            if ((item['year'] ?? '').toString().isNotEmpty) item['year'].toString(),
                            (item['type'] ?? '').toString() == 'show' ? 'Série' : 'Film',
                          ].join(' • '), style: const TextStyle(color: _muted)),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => widget.onOpenDetails(item),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _AppSettingsDialog extends StatefulWidget {
  const _AppSettingsDialog();
  @override
  State<_AppSettingsDialog> createState() => _AppSettingsDialogState();
}

class _AppSettingsDialogState extends State<_AppSettingsDialog> {
  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      final saved = prefs.getInt('player_controls_hide_delay') ?? 4;
      if (mounted && {3, 4, 6, 8}.contains(saved)) _playerControlsHideDelaySeconds.value = saved;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _surface,
      title: const Text('Paramètres de l’application'),
      content: ValueListenableBuilder<int>(
        valueListenable: _playerControlsHideDelaySeconds,
        builder: (context, seconds, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Lecteur vidéo', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text('Délai avant le masquage automatique des commandes pendant la lecture.', style: TextStyle(color: _muted)),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: seconds,
              decoration: const InputDecoration(labelText: 'Masquer les commandes après'),
              items: const [
                DropdownMenuItem(value: 3, child: Text('3 secondes')),
                DropdownMenuItem(value: 4, child: Text('4 secondes')),
                DropdownMenuItem(value: 6, child: Text('6 secondes')),
                DropdownMenuItem(value: 8, child: Text('8 secondes')),
              ],
              onChanged: (value) async {
                if (value == null) return;
                _playerControlsHideDelaySeconds.value = value;
                final prefs = await SharedPreferences.getInstance();
                await prefs.setInt('player_controls_hide_delay', value);
              },
            ),
            const SizedBox(height: 14),
            const Text('La qualité vidéo, les pistes audio et les sous-titres dépendent des options réellement proposées par le flux.', style: TextStyle(color: _muted, fontSize: 12)),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer'))],
    );
  }
}

class IptvPlaylistPage extends StatefulWidget {
  const IptvPlaylistPage({super.key});
  @override
  State<IptvPlaylistPage> createState() => _IptvPlaylistPageState();
}

class _IptvPlaylistPageState extends State<IptvPlaylistPage> {
  static const _storageKey = 'ultimate_stream_iptv_channels_v1';
  final TextEditingController _search = TextEditingController();
  List<Map<String, String>> _channels = [];
  String _group = 'Tous';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _channels = decoded.whereType<Map>().map((item) =>
            item.map((key, value) => MapEntry(key.toString(), value.toString()))).toList();
        }
      }
    } catch (_) {
      _error = 'La playlist enregistrée est illisible. Vous pouvez en importer une nouvelle.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _importPlaylist() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['m3u', 'm3u8'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.single;
      final bytes = file.bytes ?? (file.path != null ? await File(file.path!).readAsBytes() : null);
      if (bytes == null || bytes.isEmpty) throw Exception('Le fichier est vide ou inaccessible.');
      if (bytes.length > 5 * 1024 * 1024) throw Exception('La playlist dépasse la limite de 5 Mo.');
      final text = utf8.decode(bytes, allowMalformed: true);
      final parsed = parseM3uPlaylist(text);
      if (parsed.isEmpty) throw Exception('Aucune chaîne valide trouvée dans ce fichier M3U.');
      final named = parsed.map((channel) => {
        ...channel,
        'playlist': file.name,
      }).toList();
      final prefs = await SharedPreferences.getInstance();
      final combined = [..._channels, ...named];
      final unique = <String, Map<String, String>>{};
      for (final channel in combined) {
        unique['${channel['url']}'] = channel;
      }
      final next = unique.values.take(10000).toList();
      await prefs.setString(_storageKey, jsonEncode(next));
      if (!mounted) return;
      setState(() {
        _channels = next;
        _group = 'Tous';
        _error = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${parsed.length} chaînes importées depuis ${file.name}.')));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))));
    }
  }

  Future<void> _clearPlaylist() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Effacer les chaînes ?'),
        content: const Text('Toutes les chaînes importées sur cet appareil seront supprimées.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Effacer')),
        ],
      ),
    );
    if (confirmed != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    if (mounted) setState(() { _channels = []; _group = 'Tous'; });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groups = <String>{'Tous', ..._channels.map((item) => item['group'] ?? '').where((value) => value.isNotEmpty)}.toList()
      ..sort((a, b) => a == 'Tous' ? -1 : b == 'Tous' ? 1 : a.compareTo(b));
    final query = _search.text.trim().toLowerCase();
    final filtered = _channels.where((channel) {
      final matchesGroup = _group == 'Tous' || channel['group'] == _group;
      final matchesQuery = query.isEmpty ||
        (channel['title'] ?? '').toLowerCase().contains(query) ||
        (channel['group'] ?? '').toLowerCase().contains(query);
      return matchesGroup && matchesQuery;
    }).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Playlists IPTV'),
        actions: [
          IconButton(tooltip: 'Importer une playlist M3U', onPressed: _importPlaylist, icon: const Icon(Icons.playlist_add_rounded)),
          if (_channels.isNotEmpty) IconButton(tooltip: 'Effacer les chaînes', onPressed: _clearPlaylist, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: _loading
        ? const Center(child: CircularProgressIndicator(color: _red))
        : Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(children: [
                Expanded(child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Rechercher une chaîne…',
                    filled: true,
                    fillColor: _surface,
                    border: OutlineInputBorder(borderSide: BorderSide.none),
                  ),
                )),
                const SizedBox(width: 10),
                IconButton.filled(onPressed: _importPlaylist, tooltip: 'Importer M3U', icon: const Icon(Icons.add)),
              ]),
            ),
            if (_channels.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(children: [
                  Expanded(child: Text('${_channels.length} chaînes enregistrées sur cet appareil', style: const TextStyle(color: _muted, fontSize: 12))),
                  DropdownButton<String>(
                    value: groups.contains(_group) ? _group : 'Tous',
                    items: groups.map((group) => DropdownMenuItem(value: group, child: Text(group, overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (value) => setState(() => _group = value ?? 'Tous'),
                  ),
                ]),
              ),
            Expanded(
              child: _channels.isEmpty
                ? Center(child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.live_tv_outlined, size: 56, color: _red),
                      const SizedBox(height: 14),
                      const Text('Aucune playlist importée', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      const Text('Importez un fichier .m3u ou .m3u8 depuis votre appareil. Les chaînes seront conservées localement.', textAlign: TextAlign.center, style: TextStyle(color: _muted, height: 1.5)),
                      const SizedBox(height: 16),
                      FilledButton.icon(onPressed: _importPlaylist, icon: const Icon(Icons.upload_file), label: const Text('Importer une playlist')),
                    ]),
                  ))
                : filtered.isEmpty
                  ? const Center(child: Text('Aucune chaîne ne correspond à votre recherche.', style: TextStyle(color: _muted)))
                  : FocusTraversalGroup(
                      policy: OrderedTraversalPolicy(),
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.white12),
                        itemBuilder: (context, index) {
                          final channel = filtered[index];
                          final logo = channel['logo'] ?? '';
                          return ListTile(
                            autofocus: index == 0,
                            leading: SizedBox(
                              width: 52, height: 42,
                              child: logo.startsWith('https://')
                                ? CachedNetworkImage(imageUrl: logo, fit: BoxFit.contain, errorWidget: (_, __, ___) => const Icon(Icons.live_tv))
                                : const Icon(Icons.live_tv, color: _red, size: 30),
                            ),
                            title: Text(channel['title'] ?? 'Chaîne', maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text([
                              if ((channel['group'] ?? '').isNotEmpty) channel['group']!,
                              if ((channel['playlist'] ?? '').isNotEmpty) channel['playlist']!,
                            ].join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis),
                            trailing: const Icon(Icons.play_circle_outline_rounded, color: _red),
                            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                              builder: (_) => _DirectSourcePlayerPage(url: channel['url']!, title: channel['title'] ?? 'Chaîne IPTV'),
                            )),
                          );
                        },
                      ),
                    ),
            ),
          ]),
    );
  }
}

