import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foxplay/account_screen.dart';
import 'package:foxplay/auth_repository.dart';
import 'package:foxplay/catalog_repository.dart';
import 'package:foxplay/catalog_screen.dart';
import 'package:foxplay/favorites_repository.dart';
import 'package:foxplay/game.dart';
import 'package:foxplay/settings_repository.dart';
import 'package:foxplay/settings_screen.dart';
import 'package:foxplay/studio_repository.dart';
import 'package:foxplay/studio_screen.dart';

class _MemoryCatalogRepository implements CatalogRepository {
  const _MemoryCatalogRepository([this.games = const []]);

  final List<Game> games;

  @override
  Future<List<Game>> load() async => games;
}

class _FailingCatalogRepository implements CatalogRepository {
  const _FailingCatalogRepository();

  @override
  Future<List<Game>> load() async => throw Exception('catalog unavailable');
}

class _MemoryFavoritesRepository implements FavoritesRepository {
  Set<String> ids;

  _MemoryFavoritesRepository([Set<String>? ids]) : ids = ids ?? <String>{};

  @override
  Future<Set<String>> load() async => Set<String>.from(ids);

  @override
  Future<void> save(Set<String> gameIds) async {
    ids = Set<String>.from(gameIds);
  }
}

class _MemorySettingsRepository implements SettingsRepository {
  FoxplayPreferences preferences;

  _MemorySettingsRepository([this.preferences = const FoxplayPreferences()]);

  @override
  Future<FoxplayPreferences> load() async =>
      FoxplayPreferences(
        profileName: preferences.profileName,
        platform: preferences.platform,
      );

  @override
  Future<void> save(FoxplayPreferences preferences) async {
    this.preferences = preferences;
  }
}

class _MemoryStudioRepository implements StudioRepository {
  GameDraft draft;

  _MemoryStudioRepository([this.draft = const GameDraft()]);

  @override
  Future<GameDraft> load() async => draft;

  @override
  Future<void> save(GameDraft draft) async {
    this.draft = draft;
  }

  @override
  Future<void> clear() async {
    draft = const GameDraft();
  }
}

void main() {
  testWidgets('search filters the catalog by game title', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: CatalogScreen(
        favoritesRepository: _MemoryFavoritesRepository(),
        catalogRepository: _MemoryCatalogRepository(demoGames),
        settingsRepository: _MemorySettingsRepository(),
        studioRepository: _MemoryStudioRepository(),
      )),
    );

    expect(find.text('Neon Drift'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('catalog-search')), 'astro');
    await tester.pumpAndSettle();

    expect(find.text('Astro Garden'), findsOneWidget);
    expect(find.text('Neon Drift'), findsNothing);
  });

  testWidgets('favoriting a game shows it on the favorites page', (tester) async {
    final repository = _MemoryFavoritesRepository();
    await tester.pumpWidget(
      MaterialApp(home: CatalogScreen(
        favoritesRepository: repository,
        catalogRepository: _MemoryCatalogRepository(demoGames),
        settingsRepository: _MemorySettingsRepository(),
        studioRepository: _MemoryStudioRepository(),
      )),
    );

    final favoriteButton = find.byKey(const Key('favorite-neon-drift'));
    await tester.ensureVisible(favoriteButton);
    await tester.pumpAndSettle();
    await tester.tap(favoriteButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favoritos').last);
    await tester.pumpAndSettle();

    expect(find.text('Neon Drift'), findsOneWidget);
    expect(find.text('Tus favoritos'), findsOneWidget);
    expect(repository.ids, {'neon-drift'});
  });

  testWidgets('restores saved favorites when catalog opens', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: CatalogScreen(
        favoritesRepository: _MemoryFavoritesRepository({'astro-garden'}),
        catalogRepository: _MemoryCatalogRepository(demoGames),
        settingsRepository: _MemorySettingsRepository(),
        studioRepository: _MemoryStudioRepository(),
      )),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Favoritos').last);
    await tester.pumpAndSettle();

    expect(find.text('Astro Garden'), findsOneWidget);
    expect(find.text('Neon Drift'), findsNothing);
  });

  testWidgets('shows an error instead of catalog data when loading fails',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: CatalogScreen(
        favoritesRepository: _MemoryFavoritesRepository(),
        catalogRepository: const _FailingCatalogRepository(),
        settingsRepository: _MemorySettingsRepository(),
        studioRepository: _MemoryStudioRepository(),
      )),
    );
    await tester.pumpAndSettle();

    expect(find.text('No se pudo cargar el catálogo.'), findsOneWidget);
  });

  testWidgets('saves a local profile name', (tester) async {
    final repository = _MemorySettingsRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: SettingsScreen(
          repository: repository,
          onPreferencesChanged: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('profile-name')), 'Zorro');
    await tester.tap(find.byKey(const Key('save-profile')));
    await tester.pumpAndSettle();

    expect(repository.preferences.profileName, 'Zorro');
  });

  testWidgets('platform preference filters the catalog', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: CatalogScreen(
        favoritesRepository: _MemoryFavoritesRepository(),
        catalogRepository: _MemoryCatalogRepository(demoGames),
        settingsRepository: _MemorySettingsRepository(
          const FoxplayPreferences(platform: 'PC'),
        ),
        studioRepository: _MemoryStudioRepository(),
      )),
    );
    await tester.pumpAndSettle();

    expect(find.text('Táctica Boreal'), findsOneWidget);
    expect(find.text('Ruinas de Ember'), findsNothing);
  });

  testWidgets('studio validates incomplete drafts', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: StudioScreen(repository: _MemoryStudioRepository()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('validate-studio-draft')));
    await tester.pumpAndSettle();

    expect(
      find.text('El título debe tener al menos 3 caracteres.'),
      findsOneWidget,
    );
  });

  testWidgets('studio saves and restores a valid draft', (tester) async {
    final repository = _MemoryStudioRepository();
    await tester.pumpWidget(
      MaterialApp(home: StudioScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('studio-title')), 'Neon Quest');
    await tester.enterText(
      find.byKey(const Key('studio-developer')),
      'Luna Studio',
    );
    await tester.enterText(find.byKey(const Key('studio-genre')), 'Aventura');
    await tester.enterText(
      find.byKey(const Key('studio-description')),
      'Una aventura completa para explorar mundos de neón.',
    );
    await tester.tap(find.byKey(const Key('save-studio-draft')));
    await tester.pumpAndSettle();

    expect(repository.draft.title, 'Neon Quest');
    expect(
      find.text('Borrador guardado en este dispositivo.'),
      findsOneWidget,
    );
  });

  testWidgets('account screen explains missing Firebase configuration',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AccountScreen(
          repository: UnconfiguredAuthRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Firebase no está configurado'),
      findsOneWidget,
    );
  });
}
