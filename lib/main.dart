import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

const _apiBaseUrl = String.fromEnvironment('ULTIMATE_STREAM_API_URL');
const _apiKey = String.fromEnvironment('ULTIMATE_STREAM_API_KEY');

const _background = Color(0xFF080808);
const _surface = Color(0xFF171717);
const _muted = Color(0xFFAAAAAA);
const _red = Color(0xFFE50914);

void main() {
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
      icon: Icon(Icons.bookmark_border_rounded),
      selectedIcon: Icon(Icons.bookmark_rounded),
      label: 'Ma liste',
    ),
  ];

  void _select(int index) => setState(() => selectedIndex = index);

  Future<void> _openSearch() async {
    final controller = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Rechercher'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Titre, film ou série',
            prefixIcon: Icon(Icons.search),
          ),
          onSubmitted: (_) => Navigator.pop(dialogContext),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Fermer'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Rechercher'),
          ),
        ],
      ),
    );
    controller.dispose();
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
          onOpenList: () => _select(3),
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

  static const labels = ['Accueil', 'Films', 'Séries', 'Ma liste'];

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

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.width,
    required this.onExploreFilms,
    required this.onExploreSeries,
    required this.onOpenList,
  });

  final double width;
  final VoidCallback onExploreFilms;
  final VoidCallback onExploreSeries;
  final VoidCallback onOpenList;

  @override
  Widget build(BuildContext context) {
    final horizontal = width < 600 ? 18.0 : 34.0;
    return SingleChildScrollView(
      key: const PageStorageKey<String>('home-scroll'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 0),
            child: const _HeroBanner(),
          ),
          const SizedBox(height: 30),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontal),
            child: const Text(
              'Explorer Ultimate Stream',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: width < 600 ? 154 : 188,
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: horizontal),
              scrollDirection: Axis.horizontal,
              children: [
                _ExploreCard(
                  title: 'Films',
                  subtitle: 'Votre cinéma personnel',
                  icon: Icons.movie_creation_outlined,
                  colors: const [Color(0xFF4A1014), Color(0xFF1B1011)],
                  onTap: onExploreFilms,
                ),
                _ExploreCard(
                  title: 'Séries',
                  subtitle: 'Saisons et épisodes',
                  icon: Icons.live_tv_outlined,
                  colors: const [Color(0xFF202B3D), Color(0xFF11151D)],
                  onTap: onExploreSeries,
                ),
                _ExploreCard(
                  title: 'Ma liste',
                  subtitle: 'Vos favoris',
                  icon: Icons.bookmark_border_rounded,
                  colors: const [Color(0xFF393020), Color(0xFF17130F)],
                  onTap: onOpenList,
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          Padding(
            padding: EdgeInsets.fromLTRB(horizontal, 0, horizontal, 34),
            child: const _ConnectionNote(),
          ),
        ],
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 300, maxHeight: 470),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFF5B1118),
            Color(0xFF281014),
            Color(0xFF111111),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            top: 12,
            bottom: 0,
            child: Icon(
              Icons.movie_filter_rounded,
              size: 230,
              color: Colors.white.withValues(alpha: 0.055),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(26),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _red,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'ULTIMATE STREAM',
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1.4,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Votre cinéma.\nVos règles.',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          height: 1.03,
                          letterSpacing: -1,
                        ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Retrouvez votre bibliothèque personnelle dans une expérience pensée pour le mobile, le PC et la télévision.',
                    style: TextStyle(color: Color(0xFFE0DADA), height: 1.45),
                  ),
                  const SizedBox(height: 20),
                  const Row(
                    children: [
                      Icon(Icons.info_outline, size: 17, color: Colors.white70),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'La lecture et le catalogue Plex seront activés dans une prochaine étape.',
                          style: TextStyle(fontSize: 12, color: Colors.white70),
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
  const PlexCatalogPage({
    super.key,
    required this.title,
    required this.type,
    required this.emptyMessage,
  });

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
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final uri = Uri.parse('$base/api/app/catalog?type=${widget.type}');
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final response = await request.close().timeout(const Duration(seconds: 35));
      final body = await response.transform(utf8.decoder).join();
      final decoded = jsonDecode(body);
      if (response.statusCode != 200) {
        throw Exception(decoded is Map ? decoded['error'] ?? 'Erreur du catalogue Plex.' : 'Erreur du catalogue Plex.');
      }
      final rawItems = decoded is Map ? decoded['items'] : null;
      if (rawItems is! List) return [];
      return rawItems.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
    } finally {
      client.close(force: true);
    }
  }

  void _refresh() {
    setState(() => _catalogFuture = _loadCatalog());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _catalogFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          final configurationMissing = snapshot.error is _CatalogConfigurationException;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(configurationMissing ? Icons.dns_outlined : Icons.cloud_off_outlined, size: 54, color: _red),
                    const SizedBox(height: 18),
                    Text(widget.title, style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    Text(
                      configurationMissing ? widget.emptyMessage : snapshot.error.toString().replaceFirst('Exception: ', ''),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70, height: 1.5),
                    ),
                    if (!configurationMissing) ...[
                      const SizedBox(height: 18),
                      FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Réessayer')),
                    ],
                  ],
                ),
              ),
            ),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(color: _red));
        }
        final items = snapshot.data ?? [];
        if (items.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.movie_outlined, size: 52, color: _muted),
                const SizedBox(height: 14),
                Text('Aucun contenu trouvé', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                const Text('Cette bibliothèque Plex ne contient pas encore de contenu.', style: TextStyle(color: _muted)),
                const SizedBox(height: 16),
                FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Actualiser')),
              ],
            ),
          );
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
              maxCrossAxisExtent: 190,
              mainAxisExtent: 285,
              crossAxisSpacing: 14,
              mainAxisSpacing: 18,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final title = (item['title'] ?? 'Sans titre').toString();
              final year = item['year']?.toString() ?? '';
              final thumb = (item['thumb'] ?? '').toString();
              final tmdbPosterUrl = (item['posterUrl'] ?? '').toString();
              final plexImageUrl = thumb.isEmpty
                  ? null
                  : Uri.parse(
                      '${_apiBaseUrl.replaceFirst(RegExp(r'/+$'), '')}/api/app/image',
                    ).replace(queryParameters: {'path': thumb}).toString();
              final imageUrl = tmdbPosterUrl.isNotEmpty ? tmdbPosterUrl : plexImageUrl;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: SizedBox(
                        width: double.infinity,
                        child: imageUrl == null
                            ? Container(color: _surface, child: const Icon(Icons.movie_outlined, size: 42, color: _muted))
                            : Image.network(
                                imageUrl,
                                headers: tmdbPosterUrl.isNotEmpty ? null : {'Authorization': 'Bearer $_apiKey'},
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(color: _surface, child: const Icon(Icons.broken_image_outlined, color: _muted, size: 38)),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                  if (year.isNotEmpty) Text(year, style: const TextStyle(color: _muted, fontSize: 12)),
                ],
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

), '')}/api/app/image',
              ).replace(queryParameters: {'path': thumb}).toString();
              final imageUrl = tmdbPosterUrl.isNotEmpty ? tmdbPosterUrl : plexImageUrl;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: SizedBox(
                        width: double.infinity,
                        child: imageUrl == null
                            ? Container(color: _surface, child: const Icon(Icons.movie_outlined, size: 42, color: _muted))
                            : Image.network(
                                imageUrl,
                                headers: {'Authorization': 'Bearer $_apiKey'},
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(color: _surface, child: const Icon(Icons.broken_image_outlined, color: _muted, size: 38)),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                  if (year.isNotEmpty) Text(year, style: const TextStyle(color: _muted, fontSize: 12)),
                ],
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

