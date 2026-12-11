import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const UltimateStreamApp());
}

class UltimateStreamApp extends StatelessWidget {
  const UltimateStreamApp({super.key});

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF090D16);
    return MaterialApp(
      title: 'Ultimate Stream',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C5CFF),
          brightness: Brightness.dark,
          surface: const Color(0xFF111827),
        ),
        fontFamily: 'Roboto',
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
      icon: Icon(Icons.tv_outlined),
      selectedIcon: Icon(Icons.tv_rounded),
      label: 'Séries',
    ),
    NavigationDestination(
      icon: Icon(Icons.bookmark_border_rounded),
      selectedIcon: Icon(Icons.bookmark_rounded),
      label: 'Ma liste',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 850;
        final page = _buildPage();

        if (isWide) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: (value) {
                    setState(() => selectedIndex = value);
                  },
                  labelType: NavigationRailLabelType.all,
                  backgroundColor: const Color(0xFF0D1320),
                  leading: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: BrandMark(compact: true),
                  ),
                  destinations: destinations
                      .map(
                        (item) => NavigationRailDestination(
                          icon: item.icon,
                          selectedIcon: item.selectedIcon,
                          label: Text(item.label),
                        ),
                      )
                      .toList(),
                ),
                const VerticalDivider(width: 1, color: Color(0xFF202A3A)),
                Expanded(child: page),
              ],
            ),
          );
        }

        return Scaffold(
          body: page,
          bottomNavigationBar: NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: (value) {
              setState(() => selectedIndex = value);
            },
            destinations: destinations,
          ),
        );
      },
    );
  }

  Widget _buildPage() {
    if (selectedIndex != 0) {
      final label = destinations[selectedIndex].label;
      return SafeArea(
        child: Center(
          child: Text(
            '$label\nBientôt disponible',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    BrandMark(),
                    Spacer(),
                    IconButton(
                      onPressed: null,
                      tooltip: 'Rechercher',
                      icon: Icon(Icons.search_rounded),
                    ),
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: Color(0xFF293449),
                      child: Icon(Icons.person_outline_rounded, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 34),
                Text(
                  'Votre cinéma,\nà la maison.',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.08,
                        letterSpacing: -1.2,
                      ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Retrouvez vos films et séries depuis votre bibliothèque Plex.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: const Color(0xFF9AA7BA),
                      ),
                ),
                const SizedBox(height: 28),
                const PlexConnectionCard(),
                const SizedBox(height: 34),
                Text(
                  'Explorer votre bibliothèque',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 16),
                const Row(
                  children: [
                    Expanded(
                      child: LibraryTile(
                        title: 'Films',
                        subtitle: 'Vos longs-métrages',
                        icon: Icons.movie_creation_outlined,
                      ),
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: LibraryTile(
                        title: 'Séries',
                        subtitle: 'Saisons et épisodes',
                        icon: Icons.live_tv_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                Text(
                  'Reprendre la lecture',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Vos lectures récentes apparaîtront ici après la connexion Plex.',
                  style: TextStyle(color: Color(0xFF8996A9), height: 1.5),
                ),
              ],
            ),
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
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: const LinearGradient(
              colors: [Color(0xFF9B7BFF), Color(0xFF5B42D6)],
            ),
          ),
          child: const Icon(Icons.play_arrow_rounded, color: Colors.white),
        ),
        if (!compact) ...[
          const SizedBox(width: 10),
          const Text(
            'ULTIMATE STREAM',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
              fontSize: 13,
            ),
          ),
        ],
      ],
    );
  }
}

class PlexConnectionCard extends StatelessWidget {
  const PlexConnectionCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF24204A), Color(0xFF171D31)],
        ),
        border: Border.all(color: const Color(0xFF51458A).withValues(alpha: .5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.dns_rounded, color: Color(0xFFC5B7FF), size: 28),
          const SizedBox(height: 16),
          Text(
            'Connecter votre serveur Plex',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Accédez à vos bibliothèques personnelles. La connexion sécurisée sera ajoutée dans la prochaine étape.',
            style: TextStyle(color: Color(0xFFC0C4D5), height: 1.45),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: null,
            icon: const Icon(Icons.link_rounded),
            label: const Text('Connexion Plex — bientôt disponible'),
          ),
        ],
      ),
    );
  }
}

class LibraryTile extends StatelessWidget {
  const LibraryTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 142),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF131C2B),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF263247)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 28, color: const Color(0xFFB8A6FF)),
          const SizedBox(height: 24),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(color: Color(0xFF8996A9), fontSize: 12),
          ),
        ],
      ),
    );
  }
}
