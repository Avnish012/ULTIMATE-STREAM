import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:material_ui/material_ui.dart' hide Column;
import 'package:flutter/widgets.dart' show Column;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

const _apiBaseUrl = String.fromEnvironment('ULTIMATE_STREAM_API_URL');
const _apiKey = String.fromEnvironment('ULTIMATE_STREAM_API_KEY');

const _background = Color(0xFF080808);
const _surface = Color(0xFF171717);
const _muted = Color(0xFFAAAAAA);
const _red = Color(0xFFE50914);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
  MediaKit.ensureInitialized();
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
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int selectedIndex = 0;

  static const destinations = <NavigationDestination>[
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home_rounded),
      label: 'Accueil',
    ),
    NavigationDestination(
      icon: Icon(Icons.movie_outlined),
      selectedIcon: Icon(Icons.movie_rounded),
      label: 'Films',
    ),
    NavigationDestination(
      icon: Icon(Icons.live_tv_outlined),
      selectedIcon: Icon(Icons.live_tv_rounded),
      label: 'Séries',
    ),
    NavigationDestination(
      icon: Icon(Icons.new_releases_outlined),
      selectedIcon: Icon(Icons.new_releases_rounded),
      label: 'Nouveautés',
    ),
    NavigationDestination(
      icon: Icon(Icons.bookmark_border_rounded),
      selectedIcon: Icon(Icons.bookmark_rounded),
      label: 'Ma liste',
    ),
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
          const ListTile(leading: CircleAvatar(child: Icon(Icons.person)), title: Text('Profil par défaut'), subtitle: Text('Préférences de cette installation')),
          ListTile(
            leading: const Icon(Icons.extension_outlined),
            title: const Text('Paramètres et Add-ons'),
            subtitle: const Text('Gérer les extensions du catalogue'),
            onTap: () {
              Navigator.pop(sheetContext);
              showDialog<void>(context: context, builder: (_) => const _AddonsSettingsDialog());
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Paramètres'),
            onTap: () {
              Navigator.pop(sheetContext);
              showDialog<void>(context: context, builder: (_) => const _AddonsSettingsDialog());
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
        return const SourceCatalogPage(
          title: 'Films',
          type: 'movie',
          emptyMessage:
              'Les films des add-ons activés apparaîtront ici.',
        );
      case 2:
        return const SourceCatalogPage(
          title: 'Séries',
          type: 'show',
          emptyMessage:
              'Les séries et leurs épisodes apparaîtront ici après activation d’un add-on.',
        );
      case 3:
        return const SourceCatalogPage(
          title: 'Nouveautés',
          type: 'all',
          emptyMessage:
              'Les nouveautés des add-ons activés apparaîtront ici.',
        );
      case 4:
        return const LibraryPage(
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
          onOpenList: () => _select(4),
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

  static const labels = ['Accueil', 'Films', 'Séries', 'Nouveautés', 'Ma liste'];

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
            tooltip: 'Rechercher',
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
        if (featured != null) _StreamingHero(item: featured, imageUrl: _image(featured), onDetails: () => _details(featured), onExplore: widget.onExploreFilms)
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
        SizedBox(height: 154, child: ListView(padding: EdgeInsets.symmetric(horizontal: horizontal), scrollDirection: Axis.horizontal, children: [
          _ExploreCard(title: 'Films', subtitle: 'Votre cinéma personnel', icon: Icons.movie_creation_outlined, colors: const [Color(0xFF4A1014), Color(0xFF1B1011)], onTap: widget.onExploreFilms),
          _ExploreCard(title: 'Séries', subtitle: 'Saisons et épisodes', icon: Icons.live_tv_outlined, colors: const [Color(0xFF202B3D), Color(0xFF11151D)], onTap: widget.onExploreSeries),
          _ExploreCard(title: 'Ma liste', subtitle: 'Vos favoris', icon: Icons.bookmark_border_rounded, colors: const [Color(0xFF393020), Color(0xFF17130F)], onTap: widget.onOpenList),
        ])), const SizedBox(height: 36),
      ]));
    });
  }
}



Future<String> _getInstallationId() async {
  final file = File('${Directory.systemTemp.path}/ultimate_stream_installation_id');
  try {
    final existing = (await file.readAsString()).trim();
    if (existing.length == 36) return existing;
  } catch (_) {}
  final random = Random.secure();
  final hex = List.generate(32, (_) => random.nextInt(16).toRadixString(16)).join();
  final id = '${hex.substring(0, 8)}-${hex.substring(8, 12)}-4${hex.substring(13, 16)}-${(8 + random.nextInt(4)).toRadixString(16)}${hex.substring(17, 20)}-${hex.substring(20, 32)}';
  try { await file.writeAsString(id, flush: true); } catch (_) {}
  return id;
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
  final Map<int, Future<List<Map<String, dynamic>>>> _episodeFutures = {};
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
  late final Player _player = Player();
  late final VideoController _controller = VideoController(_player);
  String? _error;
  @override
  void initState() {
    super.initState();
    if (widget.url.startsWith('https://')) {
      _player.open(Media(widget.url)).catchError((error) {
        if (mounted) setState(() => _error = error.toString());
      });
    } else {
      _error = 'La source n’a pas fourni de flux HTTPS valide.';
    }
  }
  @override
  void dispose() { _player.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(title: Text(widget.title)),
    body: Center(child: _error != null
      ? Padding(padding: const EdgeInsets.all(24), child: Text('Lecture impossible : $_error', textAlign: TextAlign.center))
      : Video(controller: _controller)),
  );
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
  const _StreamingHero({required this.item, required this.imageUrl, required this.onDetails, required this.onExplore});
  final Map<String, dynamic> item; final String? imageUrl; final VoidCallback onDetails; final VoidCallback onExplore;
  @override Widget build(BuildContext context) => Container(height: 390, width: double.infinity, margin: const EdgeInsets.fromLTRB(12, 4, 12, 0), clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: _surface), child: Stack(fit: StackFit.expand, children: [
      if (imageUrl != null) CachedNetworkImage(imageUrl: imageUrl!, httpHeaders: (item['posterUrl'] ?? '').toString().isNotEmpty ? null : {'Authorization': 'Bearer $_apiKey'}, fit: BoxFit.cover, alignment: Alignment.topCenter, errorWidget: (_, __, ___) => Container(color: _surface)),
      const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x22000000), Color(0xFF080808)], stops: [0.15, 1]))),
      Positioned(left: 22, right: 22, bottom: 22, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('À LA UNE', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 11)), const SizedBox(height: 8),
        Text((item['title'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 29, height: 1.05, fontWeight: FontWeight.w900, shadows: [Shadow(color: Colors.black, blurRadius: 12)])),
        const SizedBox(height: 8), Text((item['summary'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, height: 1.4)),
        const SizedBox(height: 14), Wrap(spacing: 10, children: [FilledButton.icon(onPressed: onDetails, icon: const Icon(Icons.info_outline), label: const Text('Plus d’infos')), OutlinedButton.icon(onPressed: onExplore, icon: const Icon(Icons.grid_view_rounded), label: const Text('Catalogue'))]),
      ])),
    ]));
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
      width: 248,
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
            onTap: () => showModalBottomSheet<void>(
              context: context, isScrollControlled: true, backgroundColor: const Color(0xFF141414),
              builder: (_) => _UnifiedDetailsSheet(item: {
                'sourceId': item['source_id'], 'sourceItemId': item['source_item_id'],
                'title': item['title'], 'type': item['item_type'], 'year': item['year'],
                'summary': item['summary'], 'posterUrl': item['poster_url'],
              }),
            ),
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
              )),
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

Future<String> _getInstallationId() async {
  final file = File('${Directory.systemTemp.path}/ultimate_stream_installation_id');
  try {
    final existing = (await file.readAsString()).trim();
    if (existing.length == 36) return existing;
  } catch (_) {}
  final random = Random.secure();
  final hex = List.generate(32, (_) => random.nextInt(16).toRadixString(16)).join();
  final id = '${hex.substring(0, 8)}-${hex.substring(8, 12)}-4${hex.substring(13, 16)}-${(8 + random.nextInt(4)).toRadixString(16)}${hex.substring(17, 20)}-${hex.substring(20, 32)}';
  try { await file.writeAsString(id, flush: true); } catch (_) {}
  return id;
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
  final Map<int, Future<List<Map<String, dynamic>>>> _episodeFutures = {};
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
  late final Player _player = Player();
  late final VideoController _controller = VideoController(_player);
  String? _error;
  @override
  void initState() {
    super.initState();
    if (widget.url.startsWith('https://')) {
      _player.open(Media(widget.url)).catchError((error) {
        if (mounted) setState(() => _error = error.toString());
      });
    } else {
      _error = 'La source n’a pas fourni de flux HTTPS valide.';
    }
  }
  @override
  void dispose() { _player.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(title: Text(widget.title)),
    body: Center(child: _error != null
      ? Padding(padding: const EdgeInsets.all(24), child: Text('Lecture impossible : $_error', textAlign: TextAlign.center))
      : Video(controller: _controller)),
  );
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
  const _StreamingHero({required this.item, required this.imageUrl, required this.onDetails, required this.onExplore});
  final Map<String, dynamic> item; final String? imageUrl; final VoidCallback onDetails; final VoidCallback onExplore;
  @override Widget build(BuildContext context) => Container(height: 390, width: double.infinity, margin: const EdgeInsets.fromLTRB(12, 4, 12, 0), clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: _surface), child: Stack(fit: StackFit.expand, children: [
      if (imageUrl != null) CachedNetworkImage(imageUrl: imageUrl!, httpHeaders: (item['posterUrl'] ?? '').toString().isNotEmpty ? null : {'Authorization': 'Bearer $_apiKey'}, fit: BoxFit.cover, alignment: Alignment.topCenter, errorWidget: (_, __, ___) => Container(color: _surface)),
      const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x22000000), Color(0xFF080808)], stops: [0.15, 1]))),
      Positioned(left: 22, right: 22, bottom: 22, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('À LA UNE', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 11)), const SizedBox(height: 8),
        Text((item['title'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 29, height: 1.05, fontWeight: FontWeight.w900, shadows: [Shadow(color: Colors.black, blurRadius: 12)])),
        const SizedBox(height: 8), Text((item['summary'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, height: 1.4)),
        const SizedBox(height: 14), Wrap(spacing: 10, children: [FilledButton.icon(onPressed: onDetails, icon: const Icon(Icons.info_outline), label: const Text('Plus d’infos')), OutlinedButton.icon(onPressed: onExplore, icon: const Icon(Icons.grid_view_rounded), label: const Text('Catalogue'))]),
      ])),
    ]));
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
      width: 248,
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
            onTap: () => showModalBottomSheet<void>(
              context: context, isScrollControlled: true, backgroundColor: const Color(0xFF141414),
              builder: (_) => _UnifiedDetailsSheet(item: {
                'sourceId': item['source_id'], 'sourceItemId': item['source_item_id'],
                'title': item['title'], 'type': item['item_type'], 'year': item['year'],
                'summary': item['summary'], 'posterUrl': item['poster_url'],
              }),
            ),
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
              )),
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
), '');
      final request = await client.getUrl(Uri.parse('$base/api/app/seasonal-catalog'));
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set('X-Installation-Id', await _getInstallationId());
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
      final unifiedResponse = await unifiedRequest.close().timeout(const Duration(seconds: 25));
      if (unifiedResponse.statusCode == 200) {
        final decoded = jsonDecode(await unifiedResponse.transform(utf8.decoder).join());
        final raw = decoded is Map ? decoded['items'] : null;
        if (raw is List) items.addAll(raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)));
      }
      return items;
    } catch (_) { return []; } finally { client.close(force: true); }
  }
  String? _image(Map<String, dynamic> item) {
    final poster = (item['posterUrl'] ?? '').toString();
    return poster.isEmpty ? null : poster;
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
        if (featured != null) _StreamingHero(item: featured, imageUrl: _image(featured), onDetails: () => _details(featured), onExplore: widget.onExploreFilms)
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
        SizedBox(height: 154, child: ListView(padding: EdgeInsets.symmetric(horizontal: horizontal), scrollDirection: Axis.horizontal, children: [
          _ExploreCard(title: 'Films', subtitle: 'Votre cinéma personnel', icon: Icons.movie_creation_outlined, colors: const [Color(0xFF4A1014), Color(0xFF1B1011)], onTap: widget.onExploreFilms),
          _ExploreCard(title: 'Séries', subtitle: 'Saisons et épisodes', icon: Icons.live_tv_outlined, colors: const [Color(0xFF202B3D), Color(0xFF11151D)], onTap: widget.onExploreSeries),
          _ExploreCard(title: 'Ma liste', subtitle: 'Vos favoris', icon: Icons.bookmark_border_rounded, colors: const [Color(0xFF393020), Color(0xFF17130F)], onTap: widget.onOpenList),
        ])), const SizedBox(height: 36),
      ]));
    });
  }
}



Future<String> _getInstallationId() async {
  final file = File('${Directory.systemTemp.path}/ultimate_stream_installation_id');
  try {
    final existing = (await file.readAsString()).trim();
    if (existing.length == 36) return existing;
  } catch (_) {}
  final random = Random.secure();
  final hex = List.generate(32, (_) => random.nextInt(16).toRadixString(16)).join();
  final id = '${hex.substring(0, 8)}-${hex.substring(8, 12)}-4${hex.substring(13, 16)}-${(8 + random.nextInt(4)).toRadixString(16)}${hex.substring(17, 20)}-${hex.substring(20, 32)}';
  try { await file.writeAsString(id, flush: true); } catch (_) {}
  return id;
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
  final Map<int, Future<List<Map<String, dynamic>>>> _episodeFutures = {};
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
  late final Player _player = Player();
  late final VideoController _controller = VideoController(_player);
  String? _error;
  @override
  void initState() {
    super.initState();
    if (widget.url.startsWith('https://')) {
      _player.open(Media(widget.url)).catchError((error) {
        if (mounted) setState(() => _error = error.toString());
      });
    } else {
      _error = 'La source n’a pas fourni de flux HTTPS valide.';
    }
  }
  @override
  void dispose() { _player.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(title: Text(widget.title)),
    body: Center(child: _error != null
      ? Padding(padding: const EdgeInsets.all(24), child: Text('Lecture impossible : $_error', textAlign: TextAlign.center))
      : Video(controller: _controller)),
  );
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
  const _StreamingHero({required this.item, required this.imageUrl, required this.onDetails, required this.onExplore});
  final Map<String, dynamic> item; final String? imageUrl; final VoidCallback onDetails; final VoidCallback onExplore;
  @override Widget build(BuildContext context) => Container(height: 390, width: double.infinity, margin: const EdgeInsets.fromLTRB(12, 4, 12, 0), clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: _surface), child: Stack(fit: StackFit.expand, children: [
      if (imageUrl != null) CachedNetworkImage(imageUrl: imageUrl!, httpHeaders: (item['posterUrl'] ?? '').toString().isNotEmpty ? null : {'Authorization': 'Bearer $_apiKey'}, fit: BoxFit.cover, alignment: Alignment.topCenter, errorWidget: (_, __, ___) => Container(color: _surface)),
      const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x22000000), Color(0xFF080808)], stops: [0.15, 1]))),
      Positioned(left: 22, right: 22, bottom: 22, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('À LA UNE', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 11)), const SizedBox(height: 8),
        Text((item['title'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 29, height: 1.05, fontWeight: FontWeight.w900, shadows: [Shadow(color: Colors.black, blurRadius: 12)])),
        const SizedBox(height: 8), Text((item['summary'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, height: 1.4)),
        const SizedBox(height: 14), Wrap(spacing: 10, children: [FilledButton.icon(onPressed: onDetails, icon: const Icon(Icons.info_outline), label: const Text('Plus d’infos')), OutlinedButton.icon(onPressed: onExplore, icon: const Icon(Icons.grid_view_rounded), label: const Text('Catalogue'))]),
      ])),
    ]));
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
      width: 248,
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
            onTap: () => showModalBottomSheet<void>(
              context: context, isScrollControlled: true, backgroundColor: const Color(0xFF141414),
              builder: (_) => _UnifiedDetailsSheet(item: {
                'sourceId': item['source_id'], 'sourceItemId': item['source_item_id'],
                'title': item['title'], 'type': item['item_type'], 'year': item['year'],
                'summary': item['summary'], 'posterUrl': item['poster_url'],
              }),
            ),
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
              )),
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
), '');
      final request = await client.getUrl(Uri.parse('$base/api/app/seasonal-catalog'));
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set('X-Installation-Id', await _getInstallationId());
      final response = await request.close().timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return {};
      final decoded = jsonDecode(await response.transform(utf8.decoder).join());
      return decoded is Map ? Map<String, dynamic>.from(decoded) : {};
    } catch (_) { return {}; } finally { client.close(force: true); }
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
      final unifiedResponse = await unifiedRequest.close().timeout(const Duration(seconds: 25));
      if (unifiedResponse.statusCode == 200) {
        final decoded = jsonDecode(await unifiedResponse.transform(utf8.decoder).join());
        final raw = decoded is Map ? decoded['items'] : null;
        if (raw is List) items.addAll(raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)));
      }
      return items;
    } catch (_) { return []; } finally { client.close(force: true); }
  }
  String? _image(Map<String, dynamic> item) {
    final poster = (item['posterUrl'] ?? '').toString();
    return poster.isEmpty ? null : poster;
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
        if (featured != null) _StreamingHero(item: featured, imageUrl: _image(featured), onDetails: () => _details(featured), onExplore: widget.onExploreFilms)
        else const _WelcomeHero(),
        const SizedBox(height: 26),
        if (snapshot.connectionState == ConnectionState.waiting && movies.isEmpty && shows.isEmpty) const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator(color: _red))),
        if (movies.isNotEmpty) _PosterRail(title: 'Films à découvrir', items: movies, imageFor: _image, onTap: _details),
        if (shows.isNotEmpty) _PosterRail(title: 'Séries à découvrir', items: shows, imageFor: _image, onTap: _details),
        if (movies.isEmpty && shows.isEmpty) Padding(padding: EdgeInsets.symmetric(horizontal: horizontal), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Votre univers, en un seul endroit', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
          SizedBox(height: 10), Text('Le catalogue TMDB est indisponible. Vérifiez la configuration de l’API TMDB.', style: TextStyle(color: _muted, height: 1.5)),
          SizedBox(height: 16),
        ])),
        const SizedBox(height: 28),
        Padding(padding: EdgeInsets.symmetric(horizontal: horizontal), child: const Text('Explorer', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800))),
        const SizedBox(height: 14),
        SizedBox(height: 154, child: ListView(padding: EdgeInsets.symmetric(horizontal: horizontal), scrollDirection: Axis.horizontal, children: [
          _ExploreCard(title: 'Films', subtitle: 'Votre cinéma personnel', icon: Icons.movie_creation_outlined, colors: const [Color(0xFF4A1014), Color(0xFF1B1011)], onTap: widget.onExploreFilms),
          _ExploreCard(title: 'Séries', subtitle: 'Saisons et épisodes', icon: Icons.live_tv_outlined, colors: const [Color(0xFF202B3D), Color(0xFF11151D)], onTap: widget.onExploreSeries),
          _ExploreCard(title: 'Ma liste', subtitle: 'Vos favoris', icon: Icons.bookmark_border_rounded, colors: const [Color(0xFF393020), Color(0xFF17130F)], onTap: widget.onOpenList),
        ])), const SizedBox(height: 36),
      ]));
    });
  }
}



Future<String> _getInstallationId() async {
  final file = File('${Directory.systemTemp.path}/ultimate_stream_installation_id');
  try {
    final existing = (await file.readAsString()).trim();
    if (existing.length == 36) return existing;
  } catch (_) {}
  final random = Random.secure();
  final hex = List.generate(32, (_) => random.nextInt(16).toRadixString(16)).join();
  final id = '${hex.substring(0, 8)}-${hex.substring(8, 12)}-4${hex.substring(13, 16)}-${(8 + random.nextInt(4)).toRadixString(16)}${hex.substring(17, 20)}-${hex.substring(20, 32)}';
  try { await file.writeAsString(id, flush: true); } catch (_) {}
  return id;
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
  final Map<int, Future<List<Map<String, dynamic>>>> _episodeFutures = {};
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
  late final Player _player = Player();
  late final VideoController _controller = VideoController(_player);
  String? _error;
  @override
  void initState() {
    super.initState();
    if (widget.url.startsWith('https://')) {
      _player.open(Media(widget.url)).catchError((error) {
        if (mounted) setState(() => _error = error.toString());
      });
    } else {
      _error = 'La source n’a pas fourni de flux HTTPS valide.';
    }
  }
  @override
  void dispose() { _player.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(title: Text(widget.title)),
    body: Center(child: _error != null
      ? Padding(padding: const EdgeInsets.all(24), child: Text('Lecture impossible : $_error', textAlign: TextAlign.center))
      : Video(controller: _controller)),
  );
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
  const _StreamingHero({required this.item, required this.imageUrl, required this.onDetails, required this.onExplore});
  final Map<String, dynamic> item; final String? imageUrl; final VoidCallback onDetails; final VoidCallback onExplore;
  @override Widget build(BuildContext context) => Container(height: 390, width: double.infinity, margin: const EdgeInsets.fromLTRB(12, 4, 12, 0), clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: _surface), child: Stack(fit: StackFit.expand, children: [
      if (imageUrl != null) CachedNetworkImage(imageUrl: imageUrl!, httpHeaders: (item['posterUrl'] ?? '').toString().isNotEmpty ? null : {'Authorization': 'Bearer $_apiKey'}, fit: BoxFit.cover, alignment: Alignment.topCenter, errorWidget: (_, __, ___) => Container(color: _surface)),
      const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x22000000), Color(0xFF080808)], stops: [0.15, 1]))),
      Positioned(left: 22, right: 22, bottom: 22, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('À LA UNE', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 11)), const SizedBox(height: 8),
        Text((item['title'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 29, height: 1.05, fontWeight: FontWeight.w900, shadows: [Shadow(color: Colors.black, blurRadius: 12)])),
        const SizedBox(height: 8), Text((item['summary'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, height: 1.4)),
        const SizedBox(height: 14), Wrap(spacing: 10, children: [FilledButton.icon(onPressed: onDetails, icon: const Icon(Icons.info_outline), label: const Text('Plus d’infos')), OutlinedButton.icon(onPressed: onExplore, icon: const Icon(Icons.grid_view_rounded), label: const Text('Catalogue'))]),
      ])),
    ]));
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
      width: 248,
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
            onTap: () => showModalBottomSheet<void>(
              context: context, isScrollControlled: true, backgroundColor: const Color(0xFF141414),
              builder: (_) => _UnifiedDetailsSheet(item: {
                'sourceId': item['source_id'], 'sourceItemId': item['source_item_id'],
                'title': item['title'], 'type': item['item_type'], 'year': item['year'],
                'summary': item['summary'], 'posterUrl': item['poster_url'],
              }),
            ),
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
              )),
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
