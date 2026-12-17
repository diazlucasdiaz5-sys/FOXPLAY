import 'package:flutter/material.dart';

import 'account_screen.dart';
import 'auth_repository.dart';
import 'catalog_repository.dart';
import 'favorites_repository.dart';
import 'game.dart';
import 'settings_repository.dart';
import 'settings_screen.dart';
import 'studio_repository.dart';
import 'studio_screen.dart';
import 'submission_screen.dart';
import 'submission_service.dart';
import 'admin_moderation_screen.dart';
import 'admin_moderation_service.dart';

const _categories = ['Todos', 'Acción', 'Aventura', 'Carreras', 'Casual', 'Estrategia', 'Puzzle'];

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({
    this.favoritesRepository = const SharedPreferencesFavoritesRepository(),
    this.catalogRepository = const AssetCatalogRepository(),
    this.settingsRepository = const SharedPreferencesSettingsRepository(),
    this.studioRepository = const SharedPreferencesStudioRepository(),
    this.authRepository = const UnconfiguredAuthRepository(),
    super.key,
  });

  final FavoritesRepository favoritesRepository;
  final CatalogRepository catalogRepository;
  final SettingsRepository settingsRepository;
  final StudioRepository studioRepository;
  final AuthRepository authRepository;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _searchController = TextEditingController();
  final Set<String> _favorites = {};
  String _category = 'Todos';
  int _destination = 0;
  bool _favoritesLoaded = false;
  List<Game> _games = const [];
  bool _catalogLoaded = false;
  String? _catalogError;
  FoxplayPreferences _preferences = const FoxplayPreferences();
  bool _settingsLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
    _loadCatalog();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final preferences = await widget.settingsRepository.load();
    if (!mounted) return;
    setState(() {
      _preferences = preferences;
      _settingsLoaded = true;
    });
  }

  Future<void> _loadCatalog() async {
    try {
      final games = await widget.catalogRepository.load();
      if (!mounted) return;
      setState(() {
        _games = games;
        _catalogLoaded = true;
        _catalogError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _games = const [];
        _catalogLoaded = true;
        _catalogError = 'No se pudo cargar el catálogo.';
      });
    }
  }

  Future<void> _loadFavorites() async {
    final favorites = await widget.favoritesRepository.load();
    if (!mounted) return;
    setState(() {
      _favorites
        ..clear()
        ..addAll(favorites);
      _favoritesLoaded = true;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Game> get _visibleGames {
    final query = _searchController.text.trim().toLowerCase();
    return _games.where((game) {
      final matchesQuery = query.isEmpty ||
          game.title.toLowerCase().contains(query) ||
          game.developer.toLowerCase().contains(query) ||
          game.genre.toLowerCase().contains(query);
      final matchesCategory = _category == 'Todos' || game.genre == _category;
      final matchesPlatform = _preferences.platform == 'Todos' ||
          (_preferences.platform == 'Android' && game.platform.contains('Android')) ||
          (_preferences.platform == 'PC' && game.platform.contains('PC'));
      final matchesDestination = _destination == 0 || _favorites.contains(game.id);
      return matchesQuery &&
          matchesCategory &&
          matchesPlatform &&
          matchesDestination;
    }).toList();
  }

  void _toggleFavorite(Game game) {
    setState(() {
      if (!_favorites.add(game.id)) _favorites.remove(game.id);
    });
    _saveFavorites();
  }

  Future<void> _saveFavorites() async {
    await widget.favoritesRepository.save(Set<String>.from(_favorites));
  }

  void _showDetails(Game game) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF171719),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        var isFavorite = _favorites.contains(game.id);
        return StatefulBuilder(
          builder: (context, setModalState) => GameDetailsSheet(
            game: game,
            isFavorite: isFavorite,
            onFavorite: () {
              _toggleFavorite(game);
              setModalState(() => isFavorite = !isFavorite);
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_favoritesLoaded || !_catalogLoaded || !_settingsLoaded) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        return Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                if (isWide) _DesktopNavigation(
                  selectedIndex: _destination,
                  onSelected: (index) => setState(() => _destination = index),
                ),
                Expanded(
                  child: Column(
                    children: [
                      if (_destination != 2 &&
                          _destination != 3 &&
                          _destination != 4 &&
                          _destination != 5 &&
                          _destination != 6)
                        _TopBar(
                          isWide: isWide,
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                        ),
                      Expanded(
                        child: switch (_destination) {
                          2 => SettingsScreen(
                              repository: widget.settingsRepository,
                              onPreferencesChanged: (preferences) {
                                setState(() => _preferences = preferences);
                              },
                            ),
                          3 => StudioScreen(repository: widget.studioRepository),
                          4 => AccountScreen(repository: widget.authRepository),
                          5 => SubmissionScreen(service: SubmissionService()),
                          6 => AdminModerationScreen(
                              service: AdminModerationService(),
                            ),
                          _ => _CatalogBody(
                                isWide: isWide,
                                isFavorites: _destination == 1,
                                category: _category,
                                games: _visibleGames,
                                favorites: _favorites,
                                catalogError: _catalogError,
                                onCategorySelected: (category) =>
                                    setState(() => _category = category),
                                onFavorite: _toggleFavorite,
                                onOpenGame: _showDetails,
                              ),
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: _destination,
                  onDestinationSelected: (index) =>
                      setState(() => _destination = index),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.storefront_outlined),
                      selectedIcon: Icon(Icons.storefront_rounded),
                      label: 'Tienda',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.favorite_border_rounded),
                      selectedIcon: Icon(Icons.favorite_rounded),
                      label: 'Favoritos',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.settings_outlined),
                      selectedIcon: Icon(Icons.settings_rounded),
                      label: 'Configuración',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.construction_outlined),
                      selectedIcon: Icon(Icons.construction_rounded),
                      label: 'STUDIO',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.person_outline_rounded),
                      selectedIcon: Icon(Icons.person_rounded),
                      label: 'Cuenta',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.upload_file_outlined),
                      selectedIcon: Icon(Icons.upload_file_rounded),
                      label: 'Enviar',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.admin_panel_settings_outlined),
                      selectedIcon: Icon(Icons.admin_panel_settings_rounded),
                      label: 'Administrar',
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.isWide,
    required this.controller,
    required this.onChanged,
  });

  final bool isWide;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final search = TextField(
      key: const Key('catalog-search'),
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: const InputDecoration(
        hintText: 'Buscar juegos, géneros o estudios',
        prefixIcon: Icon(Icons.search_rounded),
        contentPadding: EdgeInsets.symmetric(vertical: 14),
      ),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(isWide ? 36 : 20, 20, isWide ? 36 : 20, 8),
      child: isWide
          ? Row(
              children: [
                const _Brand(),
                const Spacer(),
                SizedBox(width: 380, child: search),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Brand(),
                const SizedBox(height: 18),
                search,
              ],
            ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(Icons.pets_rounded, color: Color(0xFF15110E)),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'FOXPLAY',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
            ),
            Text(
              'YOUR GAMES. YOUR WORLD.',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Colors.white54,
                    letterSpacing: 1,
                  ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DesktopNavigation extends StatelessWidget {
  const _DesktopNavigation({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      decoration: const BoxDecoration(
        color: Color(0xFF121214),
        border: Border(right: BorderSide(color: Color(0xFF242427))),
      ),
      padding: const EdgeInsets.fromLTRB(18, 30, 18, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 14, bottom: 30),
            child: Text(
              'EXPLORAR',
              style: TextStyle(
                color: Colors.white38,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ),
          _NavItem(
            icon: Icons.storefront_rounded,
            label: 'Tienda',
            selected: selectedIndex == 0,
            onTap: () => onSelected(0),
          ),
          _NavItem(
            icon: Icons.favorite_rounded,
            label: 'Favoritos',
            selected: selectedIndex == 1,
            onTap: () => onSelected(1),
          ),
          _NavItem(
            icon: Icons.settings_rounded,
            label: 'Configuración',
            selected: selectedIndex == 2,
            onTap: () => onSelected(2),
          ),
          _NavItem(
            icon: Icons.construction_rounded,
            label: 'STUDIO',
            selected: selectedIndex == 3,
            onTap: () => onSelected(3),
          ),
          _NavItem(
            icon: Icons.person_rounded,
            label: 'Cuenta',
            selected: selectedIndex == 4,
            onTap: () => onSelected(4),
          ),
          _NavItem(
            icon: Icons.upload_file_rounded,
            label: 'Enviar APK',
            selected: selectedIndex == 5,
            onTap: () => onSelected(5),
          ),
          _NavItem(
            icon: Icons.admin_panel_settings_rounded,
            label: 'Administración',
            selected: selectedIndex == 6,
            onTap: () => onSelected(6),
          ),
          const Spacer(),
          const Padding(
            padding: EdgeInsets.all(14),
            child: Text(
              'FOXPLAY · DEMO',
              style: TextStyle(color: Colors.white30, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Theme.of(context).colorScheme.primary : Colors.white60;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
        selected: selected,
        selectedTileColor: const Color(0xFF28201B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onTap: onTap,
      ),
    );
  }
}

class _CatalogBody extends StatelessWidget {
  const _CatalogBody({
    required this.isWide,
    required this.isFavorites,
    required this.category,
    required this.games,
    required this.favorites,
    required this.catalogError,
    required this.onCategorySelected,
    required this.onFavorite,
    required this.onOpenGame,
  });

  final bool isWide;
  final bool isFavorites;
  final String category;
  final List<Game> games;
  final Set<String> favorites;
  final String? catalogError;
  final ValueChanged<String> onCategorySelected;
  final ValueChanged<Game> onFavorite;
  final ValueChanged<Game> onOpenGame;

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = isWide ? 36.0 : 20.0;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(horizontalPadding, 22, horizontalPadding, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1320),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HeroBanner(isWide: isWide),
              const SizedBox(height: 18),
              const _DemoNotice(),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isFavorites ? 'Tus favoritos' : 'Explora el catálogo',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                  Text(
                    '${games.length} juegos',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white54,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (!isFavorites) ...[
                _CategoryChips(
                  selected: category,
                  onSelected: onCategorySelected,
                ),
                const SizedBox(height: 20),
              ],
              if (catalogError != null)
                _CatalogError(message: catalogError!)
              else if (games.isEmpty)
                _EmptyState(isFavorites: isFavorites)
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 1080
                        ? 4
                        : constraints.maxWidth >= 720
                            ? 3
                            : constraints.maxWidth >= 480
                                ? 2
                                : 1;
                    return GridView.builder(
                      key: const Key('game-grid'),
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: games.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        mainAxisExtent: 292,
                      ),
                      itemBuilder: (context, index) {
                        final game = games[index];
                        return GameCard(
                          game: game,
                          isFavorite: favorites.contains(game.id),
                          onFavorite: () => onFavorite(game),
                          onTap: () => onOpenGame(game),
                        );
                      },
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.isWide});

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isWide ? 34 : 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF382219), Color(0xFF1F1A18), Color(0xFF171719)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: const Color(0xFF63402D).withValues(alpha: 0.55)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF7626).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'DESCUBRE · EXPLORA · JUEGA',
                    style: TextStyle(
                      color: Color(0xFFFFA06A),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Tu próximo juego\nte está esperando.',
                  style: (isWide
                          ? Theme.of(context).textTheme.headlineLarge
                          : Theme.of(context).textTheme.headlineSmall)
                      ?.copyWith(fontWeight: FontWeight.w900, height: 1.1),
                ),
                const SizedBox(height: 10),
                Text(
                  'Explora una selección de títulos y guarda los que más te gustan.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white60,
                      ),
                ),
              ],
            ),
          ),
          if (isWide) ...[
            const SizedBox(width: 20),
            Container(
              width: 148,
              height: 148,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFF7626).withValues(alpha: 0.09),
                border: Border.all(
                  color: const Color(0xFFFF7626).withValues(alpha: 0.16),
                ),
              ),
              child: const Icon(
                Icons.sports_esports_rounded,
                size: 72,
                color: Color(0xFFFF8B4A),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DemoNotice extends StatelessWidget {
  const _DemoNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1B18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF59442B)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 19, color: Color(0xFFFFB766)),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Catálogo de demostración. Estos juegos no son publicaciones verificadas '
              'y todavía no se pueden descargar.',
              style: TextStyle(color: Color(0xFFFFD7AC), height: 1.4, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.selected, required this.onSelected});

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final category in _categories)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(category),
                selected: category == selected,
                onSelected: (_) => onSelected(category),
              ),
            ),
        ],
      ),
    );
  }
}

class GameCard extends StatelessWidget {
  const GameCard({
    required this.game,
    required this.isFavorite,
    required this.onFavorite,
    required this.onTap,
    super.key,
  });

  final Game game;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: 142,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [game.color, game.color.withValues(alpha: 0.42)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Icon(game.icon, size: 58, color: Colors.white.withValues(alpha: 0.88)),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: _StatusBadge(status: game.status),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: IconButton(
                    key: Key('favorite-${game.id}'),
                    tooltip: isFavorite ? 'Quitar de favoritos' : 'Añadir a favoritos',
                    onPressed: onFavorite,
                    icon: Icon(
                      isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: isFavorite ? const Color(0xFFFF7626) : Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            game.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: Colors.white38),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      game.developer,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white54,
                          ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Text(
                          game.genre,
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: const Color(0xFFFFA06A),
                              ),
                        ),
                        const Spacer(),
                        const Icon(Icons.devices_rounded, size: 15, color: Colors.white38),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            game.platform,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: Colors.white54,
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
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final ReviewStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      ReviewStatus.inReview => ('EN REVISIÓN', const Color(0xFFFFC46B)),
      ReviewStatus.rejected => ('NO APROBADA', const Color(0xFFFF7777)),
      ReviewStatus.verified => ('VERIFICADA', const Color(0xFF71D9A2)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xE8171719),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _CatalogError extends StatelessWidget {
  const _CatalogError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 54, horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF151517),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_rounded, size: 42, color: Colors.white38),
          const SizedBox(height: 14),
          Text(
            message,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Reinicia la aplicación o vuelve a intentarlo más tarde.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white54,
                ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.isFavorites});

  final bool isFavorites;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 54, horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF151517),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(
            isFavorites ? Icons.favorite_border_rounded : Icons.search_off_rounded,
            size: 42,
            color: Colors.white38,
          ),
          const SizedBox(height: 14),
          Text(
            isFavorites ? 'Aún no tienes favoritos' : 'No encontramos juegos',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            isFavorites
                ? 'Guarda un juego con el icono del corazón para encontrarlo aquí.'
                : 'Prueba con otro término o selecciona otra categoría.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white54),
          ),
        ],
      ),
    );
  }
}

class GameDetailsSheet extends StatelessWidget {
  const GameDetailsSheet({
    required this.game,
    required this.isFavorite,
    required this.onFavorite,
    super.key,
  });

  final Game game;
  final bool isFavorite;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 30),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        game.title,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                    IconButton(
                      tooltip: isFavorite ? 'Quitar de favoritos' : 'Añadir a favoritos',
                      onPressed: onFavorite,
                      icon: Icon(
                        isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: const Color(0xFFFF7626),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _StatusBadge(status: game.status),
                const SizedBox(height: 20),
                Text(game.description, style: const TextStyle(height: 1.5)),
                const SizedBox(height: 22),
                _DetailRow(label: 'Desarrollador', value: game.developer),
                _DetailRow(label: 'Género', value: game.genre),
                _DetailRow(label: 'Plataforma', value: game.platform),
                _DetailRow(label: 'Versión', value: game.version),
                _DetailRow(label: 'Tamaño', value: game.size),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF24201B),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Descarga no disponible: esta es una ficha de demostración, '
                    'sin archivo instalable ni revisión de seguridad.',
                    style: TextStyle(color: Color(0xFFFFD7AC), height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(color: Colors.white54)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
