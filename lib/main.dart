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
      home: const HomeShell(),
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
          showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            backgroundColor: const Color(0xFF141414),
            builder: (_) => _PlexDetailsSheet(item: item),
          );
        },
      ),
    );
  }

  void _showProfile() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Profil'),
        content: const Text(
          'Les profils et leurs préférences seront disponibles dans une prochaine étape.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('OK'),
          ),
        ],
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
        return const PlexCatalogPage(
          title: 'Films',
          type: 'movie',
          emptyMessage:
              'Les films de votre serveur Plex apparaîtront ici lorsque le catalogue sera relié à l’application.',
        );
      case 2:
        return const PlexCatalogPage(
          title: 'Séries',
          type: 'show',
          emptyMessage:
              'Les séries et leurs épisodes apparaîtront ici après la connexion du catalogue.',
        );
      case 3:
        return const PlexCatalogPage(
          title: 'Nouveautés',
          type: 'all',
          emptyMessage:
              'Les nouveautés de vos bibliothèques Plex apparaîtront ici après la connexion du catalogue.',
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
  @override void initState() { super.initState(); _movies = _load('movie'); _shows = _load('show'); }
  Future<List<Map<String, dynamic>>> _load(String type) async {
    if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) return [];
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
    try {
      final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
      final request = await client.getUrl(Uri.parse('$base/api/app/catalog?type=$type'));
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final response = await request.close().timeout(const Duration(seconds: 25));
      if (response.statusCode != 200) return [];
      final decoded = jsonDecode(await response.transform(utf8.decoder).join());
      final raw = decoded is Map ? decoded['items'] : null;
      if (raw is! List) return [];
      return raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
    } catch (_) { return []; } finally { client.close(force: true); }
  }
  String? _image(Map<String, dynamic> item) {
    final poster = (item['posterUrl'] ?? '').toString();
    if (poster.isNotEmpty) return poster;
    final thumb = (item['thumb'] ?? '').toString();
    if (thumb.isEmpty || _apiBaseUrl.isEmpty) return null;
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    return Uri.parse('$base/api/app/image').replace(queryParameters: {'path': thumb}).toString();
  }
  void _details(Map<String, dynamic> item) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF141414),
      builder: (_) => _PlexDetailsSheet(item: item),
    );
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
        if (movies.isNotEmpty) _PosterRail(title: 'Films récemment ajoutés', items: movies, imageFor: _image, onTap: _details),
        if (shows.isNotEmpty) _PosterRail(title: 'Vos séries', items: shows, imageFor: _image, onTap: _details),
        if (movies.isEmpty && shows.isEmpty) Padding(padding: EdgeInsets.symmetric(horizontal: horizontal), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Votre univers, en un seul endroit', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
          SizedBox(height: 10), Text('Connectez votre serveur Plex depuis le site d’administration pour afficher vos films et séries ici.', style: TextStyle(color: _muted, height: 1.5)),
          SizedBox(height: 16), _ConnectionNote(),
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

Future<Map<String, dynamic>> _favoriteRequest(String method, {Map<String, dynamic>? data, String? ratingKey, String? type}) async {
  if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) throw Exception('Configuration de l’API Ultimate Stream absente.');
  final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
  final uri = Uri.parse('$base/api/app/favorites').replace(queryParameters: method == 'DELETE' ? {'ratingKey': ratingKey ?? '', 'type': type ?? ''} : null);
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
    final response = await request.close().timeout(const Duration(seconds: 20));
    final body = await response.transform(utf8.decoder).join();
    final decoded = jsonDecode(body);
    if (response.statusCode != 200) {
      throw Exception(decoded is Map ? decoded['error'] ?? 'Erreur Plex.' : 'Erreur Plex.');
    }
    if (decoded is! Map) throw Exception('Réponse Plex invalide.');
    return Map<String, dynamic>.from(decoded);
  } finally {
    client.close(force: true);
  }
}

class _PlexDetailsSheet extends StatefulWidget {
  const _PlexDetailsSheet({required this.item});
  final Map<String, dynamic> item;

  @override
  State<_PlexDetailsSheet> createState() => _PlexDetailsSheetState();
}

class _PlexDetailsSheetState extends State<_PlexDetailsSheet> {
  void _play(Map<String, dynamic> media) => _openPlexPlayer(context, media);
  bool _isFavorite = false;
  bool _favoriteBusy = false;

  Future<void> _checkFavorite() async {
    try {
      final response = await _favoriteRequest('GET');
      final raw = response['items'];
      final key = '${widget.item['type'] == 'show' ? 'show' : 'movie'}:${widget.item['ratingKey']}';
      final found = raw is List && raw.whereType<Map>().any((item) => item['item_key'] == key);
      if (mounted) setState(() => _isFavorite = found);
    } catch (_) {}
  }

  Future<void> _toggleFavorite(Map<String, dynamic> details) async {
    if (_favoriteBusy) return;
    setState(() => _favoriteBusy = true);
    try {
      final ratingKey = (widget.item['ratingKey'] ?? '').toString();
      final type = (details['type'] ?? widget.item['type'] ?? 'movie').toString() == 'show' ? 'show' : 'movie';
      if (_isFavorite) {
        await _favoriteRequest('DELETE', ratingKey: ratingKey, type: type);
        if (mounted) setState(() => _isFavorite = false);
      } else {
        final thumb = (details['thumb'] ?? widget.item['thumb'] ?? '').toString();
        final poster = (details['posterUrl'] ?? widget.item['posterUrl'] ?? '').toString();
        final image = poster.isNotEmpty ? poster : (thumb.isNotEmpty ? _imageUrl(thumb) ?? '' : '');
        await _favoriteRequest('POST', data: {
          'ratingKey': ratingKey,
          'type': type,
          'title': (details['title'] ?? widget.item['title'] ?? 'Sans titre').toString(),
          'summary': (details['summary'] ?? widget.item['summary'] ?? '').toString(),
          'year': (details['year'] ?? widget.item['year'] ?? '').toString(),
          'posterUrl': image,
        });
        if (mounted) setState(() => _isFavorite = true);
      }
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _favoriteBusy = false);
    }
  }

  late Future<Map<String, dynamic>> _detailsFuture;
  final Map<String, Future<List<Map<String, dynamic>>>> _seasonFutures = {};

  @override
  void initState() {
    super.initState();
    _detailsFuture = _fetchAppJson('/api/app/details?ratingKey=${Uri.encodeQueryComponent((widget.item['ratingKey'] ?? '').toString())}');
    _checkFavorite();
  }

  Future<List<Map<String, dynamic>>> _loadEpisodes(String ratingKey) async {
    final data = await _fetchAppJson('/api/app/season?ratingKey=${Uri.encodeQueryComponent(ratingKey)}');
    final raw = data['episodes'];
    if (raw is! List) return [];
    return raw.whereType<Map>().map((value) => Map<String, dynamic>.from(value)).toList();
  }

  String? _imageUrl(String? path, {String? posterUrl}) {
    if (posterUrl != null && posterUrl.isNotEmpty) return posterUrl;
    if (path == null || path.isEmpty || _apiBaseUrl.isEmpty) return null;
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    return Uri.parse('$base/api/app/image').replace(queryParameters: {'path': path}).toString();
  }

  Widget _image(String? url, {double? width, double? height, BoxFit fit = BoxFit.cover}) {
    if (url == null) {
      return Container(width: width, height: height, color: _surface,
        child: const Icon(Icons.movie_outlined, color: _muted));
    }
    final isPlex = url.contains('/api/app/image');
    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      httpHeaders: isPlex ? {'Authorization': 'Bearer $_apiKey'} : null,
      placeholder: (_, __) => Container(width: width, height: height, color: _surface),
      errorWidget: (_, __, ___) => Container(width: width, height: height, color: _surface,
        child: const Icon(Icons.broken_image_outlined, color: _muted)),
    );
  }

  Widget _buildCast(List<dynamic> cast) {
    if (cast.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Distribution', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      SizedBox(height: 142, child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: cast.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final person = Map<String, dynamic>.from(cast[index] as Map);
          final name = (person['name'] ?? 'Acteur').toString();
          final role = (person['role'] ?? '').toString();
          return SizedBox(width: 86, child: Column(children: [
            ClipOval(child: SizedBox(width: 76, height: 76,
              child: _image(_imageUrl((person['thumb'] ?? '').toString())))),
            const SizedBox(height: 7),
            Text(name, maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
            if (role.isNotEmpty) Text(role, maxLines: 1, textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: _muted)),
          ]));
        },
      )),
    ]);
  }

  Widget _buildSeasons(List<dynamic> seasons) {
    if (seasons.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Saisons et épisodes', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      for (final rawSeason in seasons) ...[
        Builder(builder: (context) {
          final season = Map<String, dynamic>.from(rawSeason as Map);
          final key = (season['ratingKey'] ?? '').toString();
          final title = (season['title'] ?? 'Saison').toString();
          final future = _seasonFutures[key];
          return Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${season['episodeCount'] ?? 0} épisodes', style: const TextStyle(color: _muted)),
              onExpansionChanged: (expanded) {
                if (expanded && key.isNotEmpty && !_seasonFutures.containsKey(key)) {
                  setState(() => _seasonFutures[key] = _loadEpisodes(key));
                }
              },
              children: [
                if (future == null)
                  const Padding(padding: EdgeInsets.all(12), child: Text('Ouvrez cette saison pour charger ses épisodes.', style: TextStyle(color: _muted)))
                else
                  FutureBuilder<List<Map<String, dynamic>>>(
                    future: future,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const Padding(padding: EdgeInsets.all(18), child: Center(child: CircularProgressIndicator(color: _red)));
                      }
                      if (snapshot.hasError) {
                        return Padding(padding: const EdgeInsets.all(12), child: Text(snapshot.error.toString(), style: const TextStyle(color: _muted)));
                      }
                      final episodes = snapshot.data ?? [];
                      if (episodes.isEmpty) return const Padding(padding: EdgeInsets.all(12), child: Text('Aucun épisode dans cette saison.', style: TextStyle(color: _muted)));
                      return Column(children: [
                        for (final episode in episodes)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: ClipRRect(borderRadius: BorderRadius.circular(5),
                              child: SizedBox(width: 104, height: 62,
                                child: _image(_imageUrl((episode['thumb'] ?? '').toString())))),
                            title: Text('${episode['index'] ?? ''}. ${episode['title'] ?? 'Épisode'}',
                              maxLines: 2, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                            subtitle: Text((episode['summary'] ?? 'Résumé non disponible.').toString(),
                              maxLines: 3, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: _muted, fontSize: 11)),
                            trailing: IconButton(
                              tooltip: 'Lire cet épisode',
                              icon: const Icon(Icons.play_circle_fill_rounded, color: _red, size: 30),
                              onPressed: () => _play(episode),
                            ),
                          ),
                      ]);
                    },
                  ),
              ],
            ),
          );
        }),
      ],
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final posterUrl = (item['posterUrl'] ?? '').toString();
    return SafeArea(
      child: FractionallySizedBox(
        heightFactor: 0.92,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _detailsFuture,
          builder: (context, snapshot) {
            final details = snapshot.data ?? item;
            final cast = details['cast'] is List ? details['cast'] as List : const [];
            final seasons = details['seasons'] is List ? details['seasons'] as List : const [];
            return SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(height: 230, width: double.infinity, child: _image(
                _imageUrl((details['art'] ?? details['thumb'] ?? item['thumb'] ?? '').toString(),
                  posterUrl: posterUrl), fit: BoxFit.cover)),
              Padding(padding: const EdgeInsets.fromLTRB(22, 20, 22, 30),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text((details['title'] ?? item['title'] ?? 'Sans titre').toString(),
                    style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Text([
                    if ((details['year'] ?? item['year']) != null) (details['year'] ?? item['year']).toString(),
                    (details['type'] ?? item['type']) == 'show' ? 'Série' : 'Film',
                    if ((details['contentRating'] ?? '').toString().isNotEmpty) details['contentRating'].toString(),
                    if ((details['studio'] ?? '').toString().isNotEmpty) details['studio'].toString(),
                  ].join('  •  '), style: const TextStyle(color: _muted)),
                  if (details['genres'] is List && (details['genres'] as List).isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text((details['genres'] as List).join('  •  '), style: const TextStyle(color: Colors.white70)),
                  ],
                  const SizedBox(height: 14),
                  if (snapshot.connectionState == ConnectionState.waiting)
                    const LinearProgressIndicator(color: _red)
                  else if (snapshot.hasError)
                    Text('Détails supplémentaires indisponibles : ${snapshot.error}', style: const TextStyle(color: _muted)),
                  Text((details['summary'] ?? item['summary'] ?? 'Aucun résumé disponible.').toString(),
                    style: const TextStyle(color: Colors.white70, height: 1.5)),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _favoriteBusy ? null : () => _toggleFavorite(details),
                      icon: _favoriteBusy
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : Icon(_isFavorite ? Icons.bookmark_remove_outlined : Icons.bookmark_add_outlined),
                      label: Text(_favoriteBusy ? 'Enregistrement…' : _isFavorite ? 'Retirer de Ma liste' : 'Ajouter à Ma liste'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if ((details['type'] ?? item['type']) != 'show') ...[
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: () => _play({...item, ...details}),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Lecture'),
                    ),
                  ],
                  const SizedBox(height: 24),
                  _buildCast(cast),
                  const SizedBox(height: 22),
                  _buildSeasons(seasons),
                  const SizedBox(height: 12),
                ]),
              ),
            ]));
          },
        ),
      ),
    );
  }
}

void _openPlexPlayer(BuildContext context, Map<String, dynamic> item) {
  final ratingKey = (item['ratingKey'] ?? '').toString();
  if (ratingKey.isEmpty) return;
  Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      builder: (_) => _PlexPlayerPage(
        ratingKey: ratingKey,
        title: (item['title'] ?? 'Lecture Plex').toString(),
      ),
    ),
  );
}

class _PlexPlayerPage extends StatefulWidget {
  const _PlexPlayerPage({required this.ratingKey, required this.title});
  final String ratingKey;
  final String title;

  @override
  State<_PlexPlayerPage> createState() => _PlexPlayerPageState();
}

class _PlexPlayerPageState extends State<_PlexPlayerPage> {
  late final Player _player = Player();
  late final VideoController _controller = VideoController(_player);
  String? _error;

  @override
  void initState() {
    super.initState();
    _startPlayback();
  }

  Future<void> _startPlayback() async {
    try {
      final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
      if (base.isEmpty || _apiKey.isEmpty) {
        throw Exception('Configuration de l’API Ultimate Stream absente.');
      }
      final url = Uri.parse('$base/api/app/stream').replace(
        queryParameters: {'ratingKey': widget.ratingKey},
      ).toString();
      await _player.open(Media(
        url,
        httpHeaders: {
          'Authorization': 'Bearer $_apiKey',
          'Accept': '*/*',
        },
      ));
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    }
  }

  String _time(Duration value) {
    final seconds = value.inSeconds;
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final remainder = seconds % 60;
    return hours > 0
        ? '$hours:${minutes.toString().padLeft(2, '0')}:${remainder.toString().padLeft(2, '0')}'
        : '$minutes:${remainder.toString().padLeft(2, '0')}';
  }

  Future<void> _showAudioTracks() async {
    final tracks = _player.state.tracks.audio;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: _surface,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(title: Text('Piste audio', style: TextStyle(fontWeight: FontWeight.w800))),
            ListTile(
              title: const Text('Automatique'),
              onTap: () {
                _player.setAudioTrack(AudioTrack.auto());
                Navigator.pop(sheetContext);
              },
            ),
            for (final track in tracks)
              ListTile(
                title: Text(track.toString()),
                onTap: () {
                  _player.setAudioTrack(track);
                  Navigator.pop(sheetContext);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showSubtitleTracks() async {
    final tracks = _player.state.tracks.subtitle;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: _surface,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(title: Text('Sous-titres', style: TextStyle(fontWeight: FontWeight.w800))),
            ListTile(
              title: const Text('Désactivés'),
              onTap: () {
                _player.setSubtitleTrack(SubtitleTrack.no());
                Navigator.pop(sheetContext);
              },
            ),
            ListTile(
              title: const Text('Automatiques'),
              onTap: () {
                _player.setSubtitleTrack(SubtitleTrack.auto());
                Navigator.pop(sheetContext);
              },
            ),
            for (final track in tracks)
              ListTile(
                title: Text(track.toString()),
                onTap: () {
                  _player.setSubtitleTrack(track);
                  Navigator.pop(sheetContext);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis)),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: _error != null
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Lecture impossible : $_error',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    )
                  : Video(controller: _controller),
            ),
          ),
          if (_error == null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
              child: Column(
                children: [
                  StreamBuilder<Duration>(
                    stream: _player.stream.position,
                    initialData: Duration.zero,
                    builder: (context, positionSnapshot) => StreamBuilder<Duration>(
                      stream: _player.stream.duration,
                      initialData: Duration.zero,
                      builder: (context, durationSnapshot) {
                        final duration = durationSnapshot.data ?? Duration.zero;
                        final position = positionSnapshot.data ?? Duration.zero;
                        final max = duration.inMilliseconds.toDouble().clamp(1, double.infinity).toDouble();
                        final value = position.inMilliseconds.toDouble().clamp(0, max).toDouble();
                        return Column(
                          children: [
                            Slider(
                              min: 0,
                              max: max,
                              value: value,
                              activeColor: _red,
                              onChanged: duration == Duration.zero
                                  ? null
                                  : (next) => _player.seek(Duration(milliseconds: next.round())),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(_time(position), style: const TextStyle(color: _muted, fontSize: 12)),
                                Text(_time(duration), style: const TextStyle(color: _muted, fontSize: 12)),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        tooltip: 'Reculer de 10 secondes',
                        onPressed: () {
                          final next = _player.state.position - const Duration(seconds: 10);
                          _player.seek(next.isNegative ? Duration.zero : next);
                        },
                        icon: const Icon(Icons.replay_10_rounded, size: 32),
                      ),
                      StreamBuilder<bool>(
                        stream: _player.stream.playing,
                        initialData: false,
                        builder: (context, snapshot) => IconButton.filled(
                          tooltip: snapshot.data == true ? 'Pause' : 'Reprendre',
                          onPressed: () => _player.playOrPause(),
                          iconSize: 34,
                          icon: Icon(snapshot.data == true ? Icons.pause_rounded : Icons.play_arrow_rounded),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Avancer de 30 secondes',
                        onPressed: () {
                          final next = _player.state.position + const Duration(seconds: 30);
                          final duration = _player.state.duration;
                          _player.seek(next > duration ? duration : next);
                        },
                        icon: const Icon(Icons.forward_30_rounded, size: 32),
                      ),
                      IconButton(
                        tooltip: 'Audio',
                        onPressed: _showAudioTracks,
                        icon: const Icon(Icons.audiotrack_rounded),
                      ),
                      IconButton(
                        tooltip: 'Sous-titres',
                        onPressed: _showSubtitleTracks,
                        icon: const Icon(Icons.subtitles_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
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

class _ConnectionNote extends StatelessWidget {
  const _ConnectionNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF303030)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.dns_outlined, color: _red, size: 24),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Votre serveur Plex',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 5),
                Text(
                  'La connexion Plex reste gérée exclusivement depuis le site d’administration. Aucun mot de passe ni jeton Plex n’est demandé dans cette application.',
                  style: TextStyle(color: _muted, height: 1.45, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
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
  String? _image(Map<String, dynamic> item) {
    final poster = (item['poster_url'] ?? '').toString();
    if (poster.isNotEmpty) return poster;
    return null;
  }
  @override Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _favorites, builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator(color: _red));
      if (snapshot.hasError) return Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.cloud_off_outlined, size: 48, color: _red), const SizedBox(height: 14),
        Text(snapshot.error.toString().replaceFirst('Exception: ', ''), textAlign: TextAlign.center, style: const TextStyle(color: _muted)),
        const SizedBox(height: 16), FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Réessayer')),
      ])));
      final items = snapshot.data ?? [];
      if (items.isEmpty) return Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(widget.icon, size: 62, color: _red), const SizedBox(height: 20),
        Text(widget.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 8), Text(widget.subtitle, style: const TextStyle(color: _muted)),
        const SizedBox(height: 16), Text('Votre liste est vide. Ouvrez la fiche d’un film ou d’une série et appuyez sur « Ajouter à Ma liste ».', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, height: 1.5)),
        const SizedBox(height: 18), OutlinedButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Actualiser')),
      ])));
      return RefreshIndicator(color: _red, onRefresh: _refresh, child: GridView.builder(
        padding: const EdgeInsets.all(18), gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 190, mainAxisExtent: 285, crossAxisSpacing: 14, mainAxisSpacing: 18),
        itemCount: items.length, itemBuilder: (context, index) {
          final item = items[index]; final title = (item['title'] ?? 'Sans titre').toString(); final poster = _image(item);
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: InkWell(onTap: () { final type = (item['item_type'] ?? 'movie').toString(); showModalBottomSheet<void>(context: context, isScrollControlled: true, backgroundColor: const Color(0xFF141414), builder: (_) => _PlexDetailsSheet(item: {'ratingKey': item['rating_key'], 'title': title, 'type': type, 'year': item['year'], 'summary': item['summary'], 'posterUrl': poster ?? ''})); }, child: ClipRRect(borderRadius: BorderRadius.circular(9), child: SizedBox(width: double.infinity, child: poster == null ? Container(color: _surface, child: const Icon(Icons.movie_outlined, color: _muted)) : CachedNetworkImage(imageUrl: poster, fit: BoxFit.cover, httpHeaders: poster.contains('/api/app/image') ? {'Authorization': 'Bearer $_apiKey'} : null, errorWidget: (_, __, ___) => Container(color: _surface))))),
            const SizedBox(height: 6), Row(children: [Expanded(child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700))), IconButton(tooltip: 'Retirer de Ma liste', onPressed: () async { try { await _favoriteRequest('DELETE', ratingKey: (item['rating_key'] ?? '').toString(), type: (item['item_type'] ?? '').toString()); await _refresh(); } catch (error) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString()))); } }, icon: const Icon(Icons.bookmark_remove_outlined, color: _red))]),
            if ((item['year'] ?? '').toString().isNotEmpty) Text(item['year'].toString(), style: const TextStyle(color: _muted, fontSize: 12)),
          ]);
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

class PlexCatalogPage extends StatefulWidget {
  const PlexCatalogPage({super.key, required this.title, required this.type, required this.emptyMessage});
  final String title;
  final String type;
  final String emptyMessage;
  @override
  State<PlexCatalogPage> createState() => _PlexCatalogPageState();
}

class _PlexCatalogPageState extends State<PlexCatalogPage> {
  late Future<List<Map<String, dynamic>>> _catalogFuture;

  @override
  void initState() {
    super.initState();
    _catalogFuture = _loadCatalog();
  }

  Future<List<Map<String, dynamic>>> _loadCatalog() async {
    if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) {
      throw const _CatalogConfigurationException();
    }
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    final types = widget.type == 'all' ? const ['movie', 'show'] : [widget.type];
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final combined = <Map<String, dynamic>>[];
      for (final type in types) {
        final request = await client.getUrl(Uri.parse('$base/api/app/catalog?type=$type'));
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
        request.headers.set(HttpHeaders.acceptHeader, 'application/json');
        final response = await request.close().timeout(const Duration(seconds: 35));
        final body = await response.transform(utf8.decoder).join();
        final decoded = jsonDecode(body);
        if (response.statusCode != 200) {
          final message = decoded is Map ? (decoded['error'] ?? 'Erreur du catalogue Plex.').toString() : 'Erreur du catalogue Plex.';
          throw Exception(message);
        }
        final rawItems = decoded is Map ? decoded['items'] : null;
        if (rawItems is List) {
          combined.addAll(rawItems.whereType<Map>().map((item) => Map<String, dynamic>.from(item)));
        }
      }
      return combined;
    } finally {
      client.close(force: true);
    }
  }

  void _refresh() => setState(() => _catalogFuture = _loadCatalog());

  @override
  Widget build(BuildContext context) {
    final apiBase = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _catalogFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          final missingConfig = snapshot.error is _CatalogConfigurationException;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(missingConfig ? Icons.dns_outlined : Icons.cloud_off_outlined, size: 54, color: _red),
                  const SizedBox(height: 18),
                  Text(widget.title, style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  Text(
                    missingConfig ? widget.emptyMessage : snapshot.error.toString().replaceFirst('Exception: ', ''),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, height: 1.5),
                  ),
                  if (!missingConfig) ...[
                    const SizedBox(height: 18),
                    FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Réessayer')),
                  ],
                ]),
              ),
            ),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(color: _red));
        }
        final items = snapshot.data ?? [];
        if (items.isEmpty) {
          return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.movie_outlined, size: 52, color: _muted),
            const SizedBox(height: 14),
            Text('Aucun contenu trouvé', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text('Cette bibliothèque Plex ne contient pas encore de contenu.', style: TextStyle(color: _muted)),
            const SizedBox(height: 16),
            FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Actualiser')),
          ]));
        }
        return RefreshIndicator(
          onRefresh: () async {
            final next = _loadCatalog();
            setState(() => _catalogFuture = next);
            await next;
          },
          color: _red,
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 190, mainAxisExtent: 285, crossAxisSpacing: 14, mainAxisSpacing: 18,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final title = (item['title'] ?? 'Sans titre').toString();
              final year = item['year']?.toString() ?? '';
              final thumb = (item['thumb'] ?? '').toString();
              final poster = (item['posterUrl'] ?? '').toString();
              final imageUrl = poster.isNotEmpty ? poster : (thumb.isEmpty ? null : Uri.parse('$apiBase/api/app/image').replace(queryParameters: {'path': thumb}).toString());
              return InkWell(
                onTap: () => showModalBottomSheet<void>(
                  context: context, isScrollControlled: true, backgroundColor: const Color(0xFF141414),
                  builder: (_) => _PlexDetailsSheet(item: item),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: SizedBox(width: double.infinity, child: imageUrl == null
                      ? Container(color: _surface, child: const Icon(Icons.movie_outlined, size: 42, color: _muted))
                      : CachedNetworkImage(
                          imageUrl: imageUrl,
                          httpHeaders: poster.isNotEmpty ? null : {'Authorization': 'Bearer $_apiKey'},
                          fit: BoxFit.cover, fadeInDuration: Duration.zero,
                          placeholder: (_, __) => Container(color: _surface),
                          errorWidget: (_, __, ___) => Container(color: _surface, child: const Icon(Icons.broken_image_outlined, color: _muted, size: 38)),
                        ),
                    ),
                  )),
                  const SizedBox(height: 8),
                  Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                  if (year.isNotEmpty) Text(year, style: const TextStyle(color: _muted, fontSize: 12)),
                  if (widget.type == 'movie') SizedBox(
                    height: 34,
                    child: TextButton.icon(onPressed: () => _openPlexPlayer(context, item), icon: const Icon(Icons.play_arrow_rounded, size: 18), label: const Text('Lecture')),
                  ),
                ]),
              );
            },
          ),
        );
      },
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
      final request = await client.getUrl(Uri.parse('$base/api/app/catalog?type=$type'));
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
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
    if (poster.isNotEmpty) return poster;
    final thumb = (item['thumb'] ?? '').toString();
    if (thumb.isEmpty || _apiBaseUrl.isEmpty) return null;
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    return Uri.parse('$base/api/app/image').replace(queryParameters: {'path': thumb}).toString();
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
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Expanded(child: Text('Rechercher', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900))),
              IconButton(tooltip: 'Fermer', onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ]),
            const SizedBox(height: 12),
            TextField(
              controller: _controller, autofocus: true, onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Films, séries, titres…', prefixIcon: const Icon(Icons.search),
                suffixIcon: _controller.text.isEmpty ? null : IconButton(
                  tooltip: 'Effacer', onPressed: () { _controller.clear(); setState(() {}); },
                  icon: const Icon(Icons.close),
                ),
                filled: true, fillColor: const Color(0xFF252525),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 18),
            Expanded(child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _catalogue,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: _red));
                }
                if (snapshot.hasError || snapshot.data == null || snapshot.data!.isEmpty) {
                  return const Center(child: Text(
                    'Aucun catalogue disponible. Vérifiez la connexion Plex.',
                    textAlign: TextAlign.center, style: TextStyle(color: _muted),
                  ));
                }
                final query = _controller.text.trim().toLowerCase();
                if (query.isEmpty) {
                  return const Center(child: Text('Saisissez un titre pour rechercher dans Plex.', style: TextStyle(color: _muted)));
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
                    final poster = (item['posterUrl'] ?? '').toString();
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 5),
                      leading: ClipRRect(borderRadius: BorderRadius.circular(5), child: SizedBox(
                        width: 48, height: 68,
                        child: image == null
                          ? const ColoredBox(color: _surface, child: Icon(Icons.movie_outlined, color: _muted))
                          : CachedNetworkImage(
                              imageUrl: image, fit: BoxFit.cover,
                              httpHeaders: poster.isEmpty ? {'Authorization': 'Bearer $_apiKey'} : null,
                              errorWidget: (_, __, ___) => const ColoredBox(color: _surface),
                            ),
                      )),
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
            )),
          ]),
        ),
      ),
    );
  }
}
, caseSensitive: false).hasMatch(existing)) return existing;
  } catch (_) {}
  final random = Random.secure();
  final hex = List.generate(32, (_) => random.nextInt(16).toRadixString(16)).join();
  final id = '${hex.substring(0, 8)}-${hex.substring(8, 12)}-4${hex.substring(13, 16)}-${(8 + random.nextInt(4)).toRadixString(16)}${hex.substring(17, 20)}-${hex.substring(20, 32)}';
  try { await file.writeAsString(id, flush: true); } catch (_) {}
  return id;
}

Future<Map<String, dynamic>> _favoriteRequest(String method, {Map<String, dynamic>? data, String? ratingKey, String? type}) async {
  if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) throw Exception('Configuration de l’API Ultimate Stream absente.');
  final base = _apiBaseUrl.replaceFirst(RegExp(r'/+
  if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) {
    throw Exception("L’API Ultimate Stream n’est pas configurée.");
  }
  final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.getUrl(Uri.parse('$base$path'));
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    final response = await request.close().timeout(const Duration(seconds: 20));
    final body = await response.transform(utf8.decoder).join();
    final decoded = jsonDecode(body);
    if (response.statusCode != 200) {
      throw Exception(decoded is Map ? decoded['error'] ?? 'Erreur Plex.' : 'Erreur Plex.');
    }
    if (decoded is! Map) throw Exception('Réponse Plex invalide.');
    return Map<String, dynamic>.from(decoded);
  } finally {
    client.close(force: true);
  }
}

class _PlexDetailsSheet extends StatefulWidget {
  const _PlexDetailsSheet({required this.item});
  final Map<String, dynamic> item;

  @override
  State<_PlexDetailsSheet> createState() => _PlexDetailsSheetState();
}

class _PlexDetailsSheetState extends State<_PlexDetailsSheet> {
  void _play(Map<String, dynamic> media) => _openPlexPlayer(context, media);

  late Future<Map<String, dynamic>> _detailsFuture;
  final Map<String, Future<List<Map<String, dynamic>>>> _seasonFutures = {};

  @override
  void initState() {
    super.initState();
    _detailsFuture = _fetchAppJson('/api/app/details?ratingKey=${Uri.encodeQueryComponent((widget.item['ratingKey'] ?? '').toString())}');
  }

  Future<List<Map<String, dynamic>>> _loadEpisodes(String ratingKey) async {
    final data = await _fetchAppJson('/api/app/season?ratingKey=${Uri.encodeQueryComponent(ratingKey)}');
    final raw = data['episodes'];
    if (raw is! List) return [];
    return raw.whereType<Map>().map((value) => Map<String, dynamic>.from(value)).toList();
  }

  String? _imageUrl(String? path, {String? posterUrl}) {
    if (posterUrl != null && posterUrl.isNotEmpty) return posterUrl;
    if (path == null || path.isEmpty || _apiBaseUrl.isEmpty) return null;
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    return Uri.parse('$base/api/app/image').replace(queryParameters: {'path': path}).toString();
  }

  Widget _image(String? url, {double? width, double? height, BoxFit fit = BoxFit.cover}) {
    if (url == null) {
      return Container(width: width, height: height, color: _surface,
        child: const Icon(Icons.movie_outlined, color: _muted));
    }
    final isPlex = url.contains('/api/app/image');
    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      httpHeaders: isPlex ? {'Authorization': 'Bearer $_apiKey'} : null,
      placeholder: (_, __) => Container(width: width, height: height, color: _surface),
      errorWidget: (_, __, ___) => Container(width: width, height: height, color: _surface,
        child: const Icon(Icons.broken_image_outlined, color: _muted)),
    );
  }

  Widget _buildCast(List<dynamic> cast) {
    if (cast.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Distribution', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      SizedBox(height: 142, child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: cast.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final person = Map<String, dynamic>.from(cast[index] as Map);
          final name = (person['name'] ?? 'Acteur').toString();
          final role = (person['role'] ?? '').toString();
          return SizedBox(width: 86, child: Column(children: [
            ClipOval(child: SizedBox(width: 76, height: 76,
              child: _image(_imageUrl((person['thumb'] ?? '').toString())))),
            const SizedBox(height: 7),
            Text(name, maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
            if (role.isNotEmpty) Text(role, maxLines: 1, textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: _muted)),
          ]));
        },
      )),
    ]);
  }

  Widget _buildSeasons(List<dynamic> seasons) {
    if (seasons.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Saisons et épisodes', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      for (final rawSeason in seasons) ...[
        Builder(builder: (context) {
          final season = Map<String, dynamic>.from(rawSeason as Map);
          final key = (season['ratingKey'] ?? '').toString();
          final title = (season['title'] ?? 'Saison').toString();
          final future = _seasonFutures[key];
          return Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${season['episodeCount'] ?? 0} épisodes', style: const TextStyle(color: _muted)),
              onExpansionChanged: (expanded) {
                if (expanded && key.isNotEmpty && !_seasonFutures.containsKey(key)) {
                  setState(() => _seasonFutures[key] = _loadEpisodes(key));
                }
              },
              children: [
                if (future == null)
                  const Padding(padding: EdgeInsets.all(12), child: Text('Ouvrez cette saison pour charger ses épisodes.', style: TextStyle(color: _muted)))
                else
                  FutureBuilder<List<Map<String, dynamic>>>(
                    future: future,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const Padding(padding: EdgeInsets.all(18), child: Center(child: CircularProgressIndicator(color: _red)));
                      }
                      if (snapshot.hasError) {
                        return Padding(padding: const EdgeInsets.all(12), child: Text(snapshot.error.toString(), style: const TextStyle(color: _muted)));
                      }
                      final episodes = snapshot.data ?? [];
                      if (episodes.isEmpty) return const Padding(padding: EdgeInsets.all(12), child: Text('Aucun épisode dans cette saison.', style: TextStyle(color: _muted)));
                      return Column(children: [
                        for (final episode in episodes)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: ClipRRect(borderRadius: BorderRadius.circular(5),
                              child: SizedBox(width: 104, height: 62,
                                child: _image(_imageUrl((episode['thumb'] ?? '').toString())))),
                            title: Text('${episode['index'] ?? ''}. ${episode['title'] ?? 'Épisode'}',
                              maxLines: 2, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                            subtitle: Text((episode['summary'] ?? 'Résumé non disponible.').toString(),
                              maxLines: 3, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: _muted, fontSize: 11)),
                            trailing: IconButton(
                              tooltip: 'Lire cet épisode',
                              icon: const Icon(Icons.play_circle_fill_rounded, color: _red, size: 30),
                              onPressed: () => _play(episode),
                            ),
                          ),
                      ]);
                    },
                  ),
              ],
            ),
          );
        }),
      ],
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final posterUrl = (item['posterUrl'] ?? '').toString();
    return SafeArea(
      child: FractionallySizedBox(
        heightFactor: 0.92,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _detailsFuture,
          builder: (context, snapshot) {
            final details = snapshot.data ?? item;
            final cast = details['cast'] is List ? details['cast'] as List : const [];
            final seasons = details['seasons'] is List ? details['seasons'] as List : const [];
            return SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(height: 230, width: double.infinity, child: _image(
                _imageUrl((details['art'] ?? details['thumb'] ?? item['thumb'] ?? '').toString(),
                  posterUrl: posterUrl), fit: BoxFit.cover)),
              Padding(padding: const EdgeInsets.fromLTRB(22, 20, 22, 30),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text((details['title'] ?? item['title'] ?? 'Sans titre').toString(),
                    style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Text([
                    if ((details['year'] ?? item['year']) != null) (details['year'] ?? item['year']).toString(),
                    (details['type'] ?? item['type']) == 'show' ? 'Série' : 'Film',
                    if ((details['contentRating'] ?? '').toString().isNotEmpty) details['contentRating'].toString(),
                    if ((details['studio'] ?? '').toString().isNotEmpty) details['studio'].toString(),
                  ].join('  •  '), style: const TextStyle(color: _muted)),
                  if (details['genres'] is List && (details['genres'] as List).isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text((details['genres'] as List).join('  •  '), style: const TextStyle(color: Colors.white70)),
                  ],
                  const SizedBox(height: 14),
                  if (snapshot.connectionState == ConnectionState.waiting)
                    const LinearProgressIndicator(color: _red)
                  else if (snapshot.hasError)
                    Text('Détails supplémentaires indisponibles : ${snapshot.error}', style: const TextStyle(color: _muted)),
                  Text((details['summary'] ?? item['summary'] ?? 'Aucun résumé disponible.').toString(),
                    style: const TextStyle(color: Colors.white70, height: 1.5)),
                  if ((details['type'] ?? item['type']) != 'show') ...[
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: () => _play({...item, ...details}),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Lecture'),
                    ),
                  ],
                  const SizedBox(height: 24),
                  _buildCast(cast),
                  const SizedBox(height: 22),
                  _buildSeasons(seasons),
                  const SizedBox(height: 12),
                ]),
              ),
            ]));
          },
        ),
      ),
    );
  }
}

void _openPlexPlayer(BuildContext context, Map<String, dynamic> item) {
  final ratingKey = (item['ratingKey'] ?? '').toString();
  if (ratingKey.isEmpty) return;
  Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      builder: (_) => _PlexPlayerPage(
        ratingKey: ratingKey,
        title: (item['title'] ?? 'Lecture Plex').toString(),
      ),
    ),
  );
}

class _PlexPlayerPage extends StatefulWidget {
  const _PlexPlayerPage({required this.ratingKey, required this.title});
  final String ratingKey;
  final String title;

  @override
  State<_PlexPlayerPage> createState() => _PlexPlayerPageState();
}

class _PlexPlayerPageState extends State<_PlexPlayerPage> {
  late final Player _player = Player();
  late final VideoController _controller = VideoController(_player);
  String? _error;

  @override
  void initState() {
    super.initState();
    _startPlayback();
  }

  Future<void> _startPlayback() async {
    try {
      final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
      if (base.isEmpty || _apiKey.isEmpty) {
        throw Exception('Configuration de l’API Ultimate Stream absente.');
      }
      final url = Uri.parse('$base/api/app/stream').replace(
        queryParameters: {'ratingKey': widget.ratingKey},
      ).toString();
      await _player.open(Media(
        url,
        httpHeaders: {
          'Authorization': 'Bearer $_apiKey',
          'Accept': '*/*',
        },
      ));
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    }
  }

  String _time(Duration value) {
    final seconds = value.inSeconds;
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final remainder = seconds % 60;
    return hours > 0
        ? '$hours:${minutes.toString().padLeft(2, '0')}:${remainder.toString().padLeft(2, '0')}'
        : '$minutes:${remainder.toString().padLeft(2, '0')}';
  }

  Future<void> _showAudioTracks() async {
    final tracks = _player.state.tracks.audio;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: _surface,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(title: Text('Piste audio', style: TextStyle(fontWeight: FontWeight.w800))),
            ListTile(
              title: const Text('Automatique'),
              onTap: () {
                _player.setAudioTrack(AudioTrack.auto());
                Navigator.pop(sheetContext);
              },
            ),
            for (final track in tracks)
              ListTile(
                title: Text(track.toString()),
                onTap: () {
                  _player.setAudioTrack(track);
                  Navigator.pop(sheetContext);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showSubtitleTracks() async {
    final tracks = _player.state.tracks.subtitle;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: _surface,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(title: Text('Sous-titres', style: TextStyle(fontWeight: FontWeight.w800))),
            ListTile(
              title: const Text('Désactivés'),
              onTap: () {
                _player.setSubtitleTrack(SubtitleTrack.no());
                Navigator.pop(sheetContext);
              },
            ),
            ListTile(
              title: const Text('Automatiques'),
              onTap: () {
                _player.setSubtitleTrack(SubtitleTrack.auto());
                Navigator.pop(sheetContext);
              },
            ),
            for (final track in tracks)
              ListTile(
                title: Text(track.toString()),
                onTap: () {
                  _player.setSubtitleTrack(track);
                  Navigator.pop(sheetContext);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis)),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: _error != null
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Lecture impossible : $_error',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    )
                  : Video(controller: _controller),
            ),
          ),
          if (_error == null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
              child: Column(
                children: [
                  StreamBuilder<Duration>(
                    stream: _player.stream.position,
                    initialData: Duration.zero,
                    builder: (context, positionSnapshot) => StreamBuilder<Duration>(
                      stream: _player.stream.duration,
                      initialData: Duration.zero,
                      builder: (context, durationSnapshot) {
                        final duration = durationSnapshot.data ?? Duration.zero;
                        final position = positionSnapshot.data ?? Duration.zero;
                        final max = duration.inMilliseconds.toDouble().clamp(1, double.infinity).toDouble();
                        final value = position.inMilliseconds.toDouble().clamp(0, max).toDouble();
                        return Column(
                          children: [
                            Slider(
                              min: 0,
                              max: max,
                              value: value,
                              activeColor: _red,
                              onChanged: duration == Duration.zero
                                  ? null
                                  : (next) => _player.seek(Duration(milliseconds: next.round())),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(_time(position), style: const TextStyle(color: _muted, fontSize: 12)),
                                Text(_time(duration), style: const TextStyle(color: _muted, fontSize: 12)),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        tooltip: 'Reculer de 10 secondes',
                        onPressed: () {
                          final next = _player.state.position - const Duration(seconds: 10);
                          _player.seek(next.isNegative ? Duration.zero : next);
                        },
                        icon: const Icon(Icons.replay_10_rounded, size: 32),
                      ),
                      StreamBuilder<bool>(
                        stream: _player.stream.playing,
                        initialData: false,
                        builder: (context, snapshot) => IconButton.filled(
                          tooltip: snapshot.data == true ? 'Pause' : 'Reprendre',
                          onPressed: () => _player.playOrPause(),
                          iconSize: 34,
                          icon: Icon(snapshot.data == true ? Icons.pause_rounded : Icons.play_arrow_rounded),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Avancer de 30 secondes',
                        onPressed: () {
                          final next = _player.state.position + const Duration(seconds: 30);
                          final duration = _player.state.duration;
                          _player.seek(next > duration ? duration : next);
                        },
                        icon: const Icon(Icons.forward_30_rounded, size: 32),
                      ),
                      IconButton(
                        tooltip: 'Audio',
                        onPressed: _showAudioTracks,
                        icon: const Icon(Icons.audiotrack_rounded),
                      ),
                      IconButton(
                        tooltip: 'Sous-titres',
                        onPressed: _showSubtitleTracks,
                        icon: const Icon(Icons.subtitles_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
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

class _ConnectionNote extends StatelessWidget {
  const _ConnectionNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF303030)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.dns_outlined, color: _red, size: 24),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Votre serveur Plex',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 5),
                Text(
                  'La connexion Plex reste gérée exclusivement depuis le site d’administration. Aucun mot de passe ni jeton Plex n’est demandé dans cette application.',
                  style: TextStyle(color: _muted, height: 1.45, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LibraryPage extends StatelessWidget {
  const LibraryPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.message,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 62, color: _red),
              const SizedBox(height: 20),
              Text(
                title,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: const TextStyle(color: _muted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF303030)),
                ),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, height: 1.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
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

class PlexCatalogPage extends StatefulWidget {
  const PlexCatalogPage({super.key, required this.title, required this.type, required this.emptyMessage});
  final String title;
  final String type;
  final String emptyMessage;
  @override
  State<PlexCatalogPage> createState() => _PlexCatalogPageState();
}

class _PlexCatalogPageState extends State<PlexCatalogPage> {
  late Future<List<Map<String, dynamic>>> _catalogFuture;

  @override
  void initState() {
    super.initState();
    _catalogFuture = _loadCatalog();
  }

  Future<List<Map<String, dynamic>>> _loadCatalog() async {
    if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) {
      throw const _CatalogConfigurationException();
    }
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    final types = widget.type == 'all' ? const ['movie', 'show'] : [widget.type];
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final combined = <Map<String, dynamic>>[];
      for (final type in types) {
        final request = await client.getUrl(Uri.parse('$base/api/app/catalog?type=$type'));
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
        request.headers.set(HttpHeaders.acceptHeader, 'application/json');
        final response = await request.close().timeout(const Duration(seconds: 35));
        final body = await response.transform(utf8.decoder).join();
        final decoded = jsonDecode(body);
        if (response.statusCode != 200) {
          final message = decoded is Map ? (decoded['error'] ?? 'Erreur du catalogue Plex.').toString() : 'Erreur du catalogue Plex.';
          throw Exception(message);
        }
        final rawItems = decoded is Map ? decoded['items'] : null;
        if (rawItems is List) {
          combined.addAll(rawItems.whereType<Map>().map((item) => Map<String, dynamic>.from(item)));
        }
      }
      return combined;
    } finally {
      client.close(force: true);
    }
  }

  void _refresh() => setState(() => _catalogFuture = _loadCatalog());

  @override
  Widget build(BuildContext context) {
    final apiBase = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _catalogFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          final missingConfig = snapshot.error is _CatalogConfigurationException;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(missingConfig ? Icons.dns_outlined : Icons.cloud_off_outlined, size: 54, color: _red),
                  const SizedBox(height: 18),
                  Text(widget.title, style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  Text(
                    missingConfig ? widget.emptyMessage : snapshot.error.toString().replaceFirst('Exception: ', ''),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, height: 1.5),
                  ),
                  if (!missingConfig) ...[
                    const SizedBox(height: 18),
                    FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Réessayer')),
                  ],
                ]),
              ),
            ),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(color: _red));
        }
        final items = snapshot.data ?? [];
        if (items.isEmpty) {
          return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.movie_outlined, size: 52, color: _muted),
            const SizedBox(height: 14),
            Text('Aucun contenu trouvé', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text('Cette bibliothèque Plex ne contient pas encore de contenu.', style: TextStyle(color: _muted)),
            const SizedBox(height: 16),
            FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Actualiser')),
          ]));
        }
        return RefreshIndicator(
          onRefresh: () async {
            final next = _loadCatalog();
            setState(() => _catalogFuture = next);
            await next;
          },
          color: _red,
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 190, mainAxisExtent: 285, crossAxisSpacing: 14, mainAxisSpacing: 18,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final title = (item['title'] ?? 'Sans titre').toString();
              final year = item['year']?.toString() ?? '';
              final thumb = (item['thumb'] ?? '').toString();
              final poster = (item['posterUrl'] ?? '').toString();
              final imageUrl = poster.isNotEmpty ? poster : (thumb.isEmpty ? null : Uri.parse('$apiBase/api/app/image').replace(queryParameters: {'path': thumb}).toString());
              return InkWell(
                onTap: () => showModalBottomSheet<void>(
                  context: context, isScrollControlled: true, backgroundColor: const Color(0xFF141414),
                  builder: (_) => _PlexDetailsSheet(item: item),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: SizedBox(width: double.infinity, child: imageUrl == null
                      ? Container(color: _surface, child: const Icon(Icons.movie_outlined, size: 42, color: _muted))
                      : CachedNetworkImage(
                          imageUrl: imageUrl,
                          httpHeaders: poster.isNotEmpty ? null : {'Authorization': 'Bearer $_apiKey'},
                          fit: BoxFit.cover, fadeInDuration: Duration.zero,
                          placeholder: (_, __) => Container(color: _surface),
                          errorWidget: (_, __, ___) => Container(color: _surface, child: const Icon(Icons.broken_image_outlined, color: _muted, size: 38)),
                        ),
                    ),
                  )),
                  const SizedBox(height: 8),
                  Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                  if (year.isNotEmpty) Text(year, style: const TextStyle(color: _muted, fontSize: 12)),
                  if (widget.type == 'movie') SizedBox(
                    height: 34,
                    child: TextButton.icon(onPressed: () => _openPlexPlayer(context, item), icon: const Icon(Icons.play_arrow_rounded, size: 18), label: const Text('Lecture')),
                  ),
                ]),
              );
            },
          ),
        );
      },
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
      final request = await client.getUrl(Uri.parse('$base/api/app/catalog?type=$type'));
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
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
    if (poster.isNotEmpty) return poster;
    final thumb = (item['thumb'] ?? '').toString();
    if (thumb.isEmpty || _apiBaseUrl.isEmpty) return null;
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    return Uri.parse('$base/api/app/image').replace(queryParameters: {'path': thumb}).toString();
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
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Expanded(child: Text('Rechercher', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900))),
              IconButton(tooltip: 'Fermer', onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ]),
            const SizedBox(height: 12),
            TextField(
              controller: _controller, autofocus: true, onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Films, séries, titres…', prefixIcon: const Icon(Icons.search),
                suffixIcon: _controller.text.isEmpty ? null : IconButton(
                  tooltip: 'Effacer', onPressed: () { _controller.clear(); setState(() {}); },
                  icon: const Icon(Icons.close),
                ),
                filled: true, fillColor: const Color(0xFF252525),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 18),
            Expanded(child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _catalogue,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: _red));
                }
                if (snapshot.hasError || snapshot.data == null || snapshot.data!.isEmpty) {
                  return const Center(child: Text(
                    'Aucun catalogue disponible. Vérifiez la connexion Plex.',
                    textAlign: TextAlign.center, style: TextStyle(color: _muted),
                  ));
                }
                final query = _controller.text.trim().toLowerCase();
                if (query.isEmpty) {
                  return const Center(child: Text('Saisissez un titre pour rechercher dans Plex.', style: TextStyle(color: _muted)));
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
                    final poster = (item['posterUrl'] ?? '').toString();
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 5),
                      leading: ClipRRect(borderRadius: BorderRadius.circular(5), child: SizedBox(
                        width: 48, height: 68,
                        child: image == null
                          ? const ColoredBox(color: _surface, child: Icon(Icons.movie_outlined, color: _muted))
                          : CachedNetworkImage(
                              imageUrl: image, fit: BoxFit.cover,
                              httpHeaders: poster.isEmpty ? {'Authorization': 'Bearer $_apiKey'} : null,
                              errorWidget: (_, __, ___) => const ColoredBox(color: _surface),
                            ),
                      )),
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
            )),
          ]),
        ),
      ),
    );
  }
}
), '');
  final uri = Uri.parse('$base/api/app/favorites').replace(queryParameters: method == 'DELETE' ? {'ratingKey': ratingKey ?? '', 'type': type ?? ''} : null);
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
    final response = await request.close().timeout(const Duration(seconds: 20));
    final body = await response.transform(utf8.decoder).join();
    final decoded = jsonDecode(body);
    if (response.statusCode != 200) {
      throw Exception(decoded is Map ? decoded['error'] ?? 'Erreur Plex.' : 'Erreur Plex.');
    }
    if (decoded is! Map) throw Exception('Réponse Plex invalide.');
    return Map<String, dynamic>.from(decoded);
  } finally {
    client.close(force: true);
  }
}

class _PlexDetailsSheet extends StatefulWidget {
  const _PlexDetailsSheet({required this.item});
  final Map<String, dynamic> item;

  @override
  State<_PlexDetailsSheet> createState() => _PlexDetailsSheetState();
}

class _PlexDetailsSheetState extends State<_PlexDetailsSheet> {
  void _play(Map<String, dynamic> media) => _openPlexPlayer(context, media);

  late Future<Map<String, dynamic>> _detailsFuture;
  final Map<String, Future<List<Map<String, dynamic>>>> _seasonFutures = {};

  @override
  void initState() {
    super.initState();
    _detailsFuture = _fetchAppJson('/api/app/details?ratingKey=${Uri.encodeQueryComponent((widget.item['ratingKey'] ?? '').toString())}');
  }

  Future<List<Map<String, dynamic>>> _loadEpisodes(String ratingKey) async {
    final data = await _fetchAppJson('/api/app/season?ratingKey=${Uri.encodeQueryComponent(ratingKey)}');
    final raw = data['episodes'];
    if (raw is! List) return [];
    return raw.whereType<Map>().map((value) => Map<String, dynamic>.from(value)).toList();
  }

  String? _imageUrl(String? path, {String? posterUrl}) {
    if (posterUrl != null && posterUrl.isNotEmpty) return posterUrl;
    if (path == null || path.isEmpty || _apiBaseUrl.isEmpty) return null;
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    return Uri.parse('$base/api/app/image').replace(queryParameters: {'path': path}).toString();
  }

  Widget _image(String? url, {double? width, double? height, BoxFit fit = BoxFit.cover}) {
    if (url == null) {
      return Container(width: width, height: height, color: _surface,
        child: const Icon(Icons.movie_outlined, color: _muted));
    }
    final isPlex = url.contains('/api/app/image');
    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      httpHeaders: isPlex ? {'Authorization': 'Bearer $_apiKey'} : null,
      placeholder: (_, __) => Container(width: width, height: height, color: _surface),
      errorWidget: (_, __, ___) => Container(width: width, height: height, color: _surface,
        child: const Icon(Icons.broken_image_outlined, color: _muted)),
    );
  }

  Widget _buildCast(List<dynamic> cast) {
    if (cast.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Distribution', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      SizedBox(height: 142, child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: cast.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final person = Map<String, dynamic>.from(cast[index] as Map);
          final name = (person['name'] ?? 'Acteur').toString();
          final role = (person['role'] ?? '').toString();
          return SizedBox(width: 86, child: Column(children: [
            ClipOval(child: SizedBox(width: 76, height: 76,
              child: _image(_imageUrl((person['thumb'] ?? '').toString())))),
            const SizedBox(height: 7),
            Text(name, maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
            if (role.isNotEmpty) Text(role, maxLines: 1, textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: _muted)),
          ]));
        },
      )),
    ]);
  }

  Widget _buildSeasons(List<dynamic> seasons) {
    if (seasons.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Saisons et épisodes', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      for (final rawSeason in seasons) ...[
        Builder(builder: (context) {
          final season = Map<String, dynamic>.from(rawSeason as Map);
          final key = (season['ratingKey'] ?? '').toString();
          final title = (season['title'] ?? 'Saison').toString();
          final future = _seasonFutures[key];
          return Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${season['episodeCount'] ?? 0} épisodes', style: const TextStyle(color: _muted)),
              onExpansionChanged: (expanded) {
                if (expanded && key.isNotEmpty && !_seasonFutures.containsKey(key)) {
                  setState(() => _seasonFutures[key] = _loadEpisodes(key));
                }
              },
              children: [
                if (future == null)
                  const Padding(padding: EdgeInsets.all(12), child: Text('Ouvrez cette saison pour charger ses épisodes.', style: TextStyle(color: _muted)))
                else
                  FutureBuilder<List<Map<String, dynamic>>>(
                    future: future,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const Padding(padding: EdgeInsets.all(18), child: Center(child: CircularProgressIndicator(color: _red)));
                      }
                      if (snapshot.hasError) {
                        return Padding(padding: const EdgeInsets.all(12), child: Text(snapshot.error.toString(), style: const TextStyle(color: _muted)));
                      }
                      final episodes = snapshot.data ?? [];
                      if (episodes.isEmpty) return const Padding(padding: EdgeInsets.all(12), child: Text('Aucun épisode dans cette saison.', style: TextStyle(color: _muted)));
                      return Column(children: [
                        for (final episode in episodes)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: ClipRRect(borderRadius: BorderRadius.circular(5),
                              child: SizedBox(width: 104, height: 62,
                                child: _image(_imageUrl((episode['thumb'] ?? '').toString())))),
                            title: Text('${episode['index'] ?? ''}. ${episode['title'] ?? 'Épisode'}',
                              maxLines: 2, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                            subtitle: Text((episode['summary'] ?? 'Résumé non disponible.').toString(),
                              maxLines: 3, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: _muted, fontSize: 11)),
                            trailing: IconButton(
                              tooltip: 'Lire cet épisode',
                              icon: const Icon(Icons.play_circle_fill_rounded, color: _red, size: 30),
                              onPressed: () => _play(episode),
                            ),
                          ),
                      ]);
                    },
                  ),
              ],
            ),
          );
        }),
      ],
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final posterUrl = (item['posterUrl'] ?? '').toString();
    return SafeArea(
      child: FractionallySizedBox(
        heightFactor: 0.92,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _detailsFuture,
          builder: (context, snapshot) {
            final details = snapshot.data ?? item;
            final cast = details['cast'] is List ? details['cast'] as List : const [];
            final seasons = details['seasons'] is List ? details['seasons'] as List : const [];
            return SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(height: 230, width: double.infinity, child: _image(
                _imageUrl((details['art'] ?? details['thumb'] ?? item['thumb'] ?? '').toString(),
                  posterUrl: posterUrl), fit: BoxFit.cover)),
              Padding(padding: const EdgeInsets.fromLTRB(22, 20, 22, 30),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text((details['title'] ?? item['title'] ?? 'Sans titre').toString(),
                    style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Text([
                    if ((details['year'] ?? item['year']) != null) (details['year'] ?? item['year']).toString(),
                    (details['type'] ?? item['type']) == 'show' ? 'Série' : 'Film',
                    if ((details['contentRating'] ?? '').toString().isNotEmpty) details['contentRating'].toString(),
                    if ((details['studio'] ?? '').toString().isNotEmpty) details['studio'].toString(),
                  ].join('  •  '), style: const TextStyle(color: _muted)),
                  if (details['genres'] is List && (details['genres'] as List).isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text((details['genres'] as List).join('  •  '), style: const TextStyle(color: Colors.white70)),
                  ],
                  const SizedBox(height: 14),
                  if (snapshot.connectionState == ConnectionState.waiting)
                    const LinearProgressIndicator(color: _red)
                  else if (snapshot.hasError)
                    Text('Détails supplémentaires indisponibles : ${snapshot.error}', style: const TextStyle(color: _muted)),
                  Text((details['summary'] ?? item['summary'] ?? 'Aucun résumé disponible.').toString(),
                    style: const TextStyle(color: Colors.white70, height: 1.5)),
                  if ((details['type'] ?? item['type']) != 'show') ...[
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: () => _play({...item, ...details}),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Lecture'),
                    ),
                  ],
                  const SizedBox(height: 24),
                  _buildCast(cast),
                  const SizedBox(height: 22),
                  _buildSeasons(seasons),
                  const SizedBox(height: 12),
                ]),
              ),
            ]));
          },
        ),
      ),
    );
  }
}

void _openPlexPlayer(BuildContext context, Map<String, dynamic> item) {
  final ratingKey = (item['ratingKey'] ?? '').toString();
  if (ratingKey.isEmpty) return;
  Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      builder: (_) => _PlexPlayerPage(
        ratingKey: ratingKey,
        title: (item['title'] ?? 'Lecture Plex').toString(),
      ),
    ),
  );
}

class _PlexPlayerPage extends StatefulWidget {
  const _PlexPlayerPage({required this.ratingKey, required this.title});
  final String ratingKey;
  final String title;

  @override
  State<_PlexPlayerPage> createState() => _PlexPlayerPageState();
}

class _PlexPlayerPageState extends State<_PlexPlayerPage> {
  late final Player _player = Player();
  late final VideoController _controller = VideoController(_player);
  String? _error;

  @override
  void initState() {
    super.initState();
    _startPlayback();
  }

  Future<void> _startPlayback() async {
    try {
      final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
      if (base.isEmpty || _apiKey.isEmpty) {
        throw Exception('Configuration de l’API Ultimate Stream absente.');
      }
      final url = Uri.parse('$base/api/app/stream').replace(
        queryParameters: {'ratingKey': widget.ratingKey},
      ).toString();
      await _player.open(Media(
        url,
        httpHeaders: {
          'Authorization': 'Bearer $_apiKey',
          'Accept': '*/*',
        },
      ));
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    }
  }

  String _time(Duration value) {
    final seconds = value.inSeconds;
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final remainder = seconds % 60;
    return hours > 0
        ? '$hours:${minutes.toString().padLeft(2, '0')}:${remainder.toString().padLeft(2, '0')}'
        : '$minutes:${remainder.toString().padLeft(2, '0')}';
  }

  Future<void> _showAudioTracks() async {
    final tracks = _player.state.tracks.audio;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: _surface,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(title: Text('Piste audio', style: TextStyle(fontWeight: FontWeight.w800))),
            ListTile(
              title: const Text('Automatique'),
              onTap: () {
                _player.setAudioTrack(AudioTrack.auto());
                Navigator.pop(sheetContext);
              },
            ),
            for (final track in tracks)
              ListTile(
                title: Text(track.toString()),
                onTap: () {
                  _player.setAudioTrack(track);
                  Navigator.pop(sheetContext);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showSubtitleTracks() async {
    final tracks = _player.state.tracks.subtitle;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: _surface,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(title: Text('Sous-titres', style: TextStyle(fontWeight: FontWeight.w800))),
            ListTile(
              title: const Text('Désactivés'),
              onTap: () {
                _player.setSubtitleTrack(SubtitleTrack.no());
                Navigator.pop(sheetContext);
              },
            ),
            ListTile(
              title: const Text('Automatiques'),
              onTap: () {
                _player.setSubtitleTrack(SubtitleTrack.auto());
                Navigator.pop(sheetContext);
              },
            ),
            for (final track in tracks)
              ListTile(
                title: Text(track.toString()),
                onTap: () {
                  _player.setSubtitleTrack(track);
                  Navigator.pop(sheetContext);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis)),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: _error != null
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Lecture impossible : $_error',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    )
                  : Video(controller: _controller),
            ),
          ),
          if (_error == null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
              child: Column(
                children: [
                  StreamBuilder<Duration>(
                    stream: _player.stream.position,
                    initialData: Duration.zero,
                    builder: (context, positionSnapshot) => StreamBuilder<Duration>(
                      stream: _player.stream.duration,
                      initialData: Duration.zero,
                      builder: (context, durationSnapshot) {
                        final duration = durationSnapshot.data ?? Duration.zero;
                        final position = positionSnapshot.data ?? Duration.zero;
                        final max = duration.inMilliseconds.toDouble().clamp(1, double.infinity).toDouble();
                        final value = position.inMilliseconds.toDouble().clamp(0, max).toDouble();
                        return Column(
                          children: [
                            Slider(
                              min: 0,
                              max: max,
                              value: value,
                              activeColor: _red,
                              onChanged: duration == Duration.zero
                                  ? null
                                  : (next) => _player.seek(Duration(milliseconds: next.round())),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(_time(position), style: const TextStyle(color: _muted, fontSize: 12)),
                                Text(_time(duration), style: const TextStyle(color: _muted, fontSize: 12)),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        tooltip: 'Reculer de 10 secondes',
                        onPressed: () {
                          final next = _player.state.position - const Duration(seconds: 10);
                          _player.seek(next.isNegative ? Duration.zero : next);
                        },
                        icon: const Icon(Icons.replay_10_rounded, size: 32),
                      ),
                      StreamBuilder<bool>(
                        stream: _player.stream.playing,
                        initialData: false,
                        builder: (context, snapshot) => IconButton.filled(
                          tooltip: snapshot.data == true ? 'Pause' : 'Reprendre',
                          onPressed: () => _player.playOrPause(),
                          iconSize: 34,
                          icon: Icon(snapshot.data == true ? Icons.pause_rounded : Icons.play_arrow_rounded),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Avancer de 30 secondes',
                        onPressed: () {
                          final next = _player.state.position + const Duration(seconds: 30);
                          final duration = _player.state.duration;
                          _player.seek(next > duration ? duration : next);
                        },
                        icon: const Icon(Icons.forward_30_rounded, size: 32),
                      ),
                      IconButton(
                        tooltip: 'Audio',
                        onPressed: _showAudioTracks,
                        icon: const Icon(Icons.audiotrack_rounded),
                      ),
                      IconButton(
                        tooltip: 'Sous-titres',
                        onPressed: _showSubtitleTracks,
                        icon: const Icon(Icons.subtitles_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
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

class _ConnectionNote extends StatelessWidget {
  const _ConnectionNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF303030)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.dns_outlined, color: _red, size: 24),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Votre serveur Plex',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 5),
                Text(
                  'La connexion Plex reste gérée exclusivement depuis le site d’administration. Aucun mot de passe ni jeton Plex n’est demandé dans cette application.',
                  style: TextStyle(color: _muted, height: 1.45, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LibraryPage extends StatelessWidget {
  const LibraryPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.message,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 62, color: _red),
              const SizedBox(height: 20),
              Text(
                title,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: const TextStyle(color: _muted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF303030)),
                ),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, height: 1.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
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

class PlexCatalogPage extends StatefulWidget {
  const PlexCatalogPage({super.key, required this.title, required this.type, required this.emptyMessage});
  final String title;
  final String type;
  final String emptyMessage;
  @override
  State<PlexCatalogPage> createState() => _PlexCatalogPageState();
}

class _PlexCatalogPageState extends State<PlexCatalogPage> {
  late Future<List<Map<String, dynamic>>> _catalogFuture;

  @override
  void initState() {
    super.initState();
    _catalogFuture = _loadCatalog();
  }

  Future<List<Map<String, dynamic>>> _loadCatalog() async {
    if (_apiBaseUrl.isEmpty || _apiKey.isEmpty) {
      throw const _CatalogConfigurationException();
    }
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    final types = widget.type == 'all' ? const ['movie', 'show'] : [widget.type];
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final combined = <Map<String, dynamic>>[];
      for (final type in types) {
        final request = await client.getUrl(Uri.parse('$base/api/app/catalog?type=$type'));
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
        request.headers.set(HttpHeaders.acceptHeader, 'application/json');
        final response = await request.close().timeout(const Duration(seconds: 35));
        final body = await response.transform(utf8.decoder).join();
        final decoded = jsonDecode(body);
        if (response.statusCode != 200) {
          final message = decoded is Map ? (decoded['error'] ?? 'Erreur du catalogue Plex.').toString() : 'Erreur du catalogue Plex.';
          throw Exception(message);
        }
        final rawItems = decoded is Map ? decoded['items'] : null;
        if (rawItems is List) {
          combined.addAll(rawItems.whereType<Map>().map((item) => Map<String, dynamic>.from(item)));
        }
      }
      return combined;
    } finally {
      client.close(force: true);
    }
  }

  void _refresh() => setState(() => _catalogFuture = _loadCatalog());

  @override
  Widget build(BuildContext context) {
    final apiBase = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _catalogFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          final missingConfig = snapshot.error is _CatalogConfigurationException;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(missingConfig ? Icons.dns_outlined : Icons.cloud_off_outlined, size: 54, color: _red),
                  const SizedBox(height: 18),
                  Text(widget.title, style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  Text(
                    missingConfig ? widget.emptyMessage : snapshot.error.toString().replaceFirst('Exception: ', ''),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, height: 1.5),
                  ),
                  if (!missingConfig) ...[
                    const SizedBox(height: 18),
                    FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Réessayer')),
                  ],
                ]),
              ),
            ),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(color: _red));
        }
        final items = snapshot.data ?? [];
        if (items.isEmpty) {
          return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.movie_outlined, size: 52, color: _muted),
            const SizedBox(height: 14),
            Text('Aucun contenu trouvé', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text('Cette bibliothèque Plex ne contient pas encore de contenu.', style: TextStyle(color: _muted)),
            const SizedBox(height: 16),
            FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Actualiser')),
          ]));
        }
        return RefreshIndicator(
          onRefresh: () async {
            final next = _loadCatalog();
            setState(() => _catalogFuture = next);
            await next;
          },
          color: _red,
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 190, mainAxisExtent: 285, crossAxisSpacing: 14, mainAxisSpacing: 18,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final title = (item['title'] ?? 'Sans titre').toString();
              final year = item['year']?.toString() ?? '';
              final thumb = (item['thumb'] ?? '').toString();
              final poster = (item['posterUrl'] ?? '').toString();
              final imageUrl = poster.isNotEmpty ? poster : (thumb.isEmpty ? null : Uri.parse('$apiBase/api/app/image').replace(queryParameters: {'path': thumb}).toString());
              return InkWell(
                onTap: () => showModalBottomSheet<void>(
                  context: context, isScrollControlled: true, backgroundColor: const Color(0xFF141414),
                  builder: (_) => _PlexDetailsSheet(item: item),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: SizedBox(width: double.infinity, child: imageUrl == null
                      ? Container(color: _surface, child: const Icon(Icons.movie_outlined, size: 42, color: _muted))
                      : CachedNetworkImage(
                          imageUrl: imageUrl,
                          httpHeaders: poster.isNotEmpty ? null : {'Authorization': 'Bearer $_apiKey'},
                          fit: BoxFit.cover, fadeInDuration: Duration.zero,
                          placeholder: (_, __) => Container(color: _surface),
                          errorWidget: (_, __, ___) => Container(color: _surface, child: const Icon(Icons.broken_image_outlined, color: _muted, size: 38)),
                        ),
                    ),
                  )),
                  const SizedBox(height: 8),
                  Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                  if (year.isNotEmpty) Text(year, style: const TextStyle(color: _muted, fontSize: 12)),
                  if (widget.type == 'movie') SizedBox(
                    height: 34,
                    child: TextButton.icon(onPressed: () => _openPlexPlayer(context, item), icon: const Icon(Icons.play_arrow_rounded, size: 18), label: const Text('Lecture')),
                  ),
                ]),
              );
            },
          ),
        );
      },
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
      final request = await client.getUrl(Uri.parse('$base/api/app/catalog?type=$type'));
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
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
    if (poster.isNotEmpty) return poster;
    final thumb = (item['thumb'] ?? '').toString();
    if (thumb.isEmpty || _apiBaseUrl.isEmpty) return null;
    final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    return Uri.parse('$base/api/app/image').replace(queryParameters: {'path': thumb}).toString();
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
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Expanded(child: Text('Rechercher', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900))),
              IconButton(tooltip: 'Fermer', onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ]),
            const SizedBox(height: 12),
            TextField(
              controller: _controller, autofocus: true, onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Films, séries, titres…', prefixIcon: const Icon(Icons.search),
                suffixIcon: _controller.text.isEmpty ? null : IconButton(
                  tooltip: 'Effacer', onPressed: () { _controller.clear(); setState(() {}); },
                  icon: const Icon(Icons.close),
                ),
                filled: true, fillColor: const Color(0xFF252525),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 18),
            Expanded(child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _catalogue,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: _red));
                }
                if (snapshot.hasError || snapshot.data == null || snapshot.data!.isEmpty) {
                  return const Center(child: Text(
                    'Aucun catalogue disponible. Vérifiez la connexion Plex.',
                    textAlign: TextAlign.center, style: TextStyle(color: _muted),
                  ));
                }
                final query = _controller.text.trim().toLowerCase();
                if (query.isEmpty) {
                  return const Center(child: Text('Saisissez un titre pour rechercher dans Plex.', style: TextStyle(color: _muted)));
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
                    final poster = (item['posterUrl'] ?? '').toString();
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 5),
                      leading: ClipRRect(borderRadius: BorderRadius.circular(5), child: SizedBox(
                        width: 48, height: 68,
                        child: image == null
                          ? const ColoredBox(color: _surface, child: Icon(Icons.movie_outlined, color: _muted))
                          : CachedNetworkImage(
                              imageUrl: image, fit: BoxFit.cover,
                              httpHeaders: poster.isEmpty ? {'Authorization': 'Bearer $_apiKey'} : null,
                              errorWidget: (_, __, ___) => const ColoredBox(color: _surface),
                            ),
                      )),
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
            )),
          ]),
        ),
      ),
    );
  }
}
