import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foxplay/catalog_repository.dart';
import 'package:foxplay/catalog_screen.dart';
import 'package:foxplay/favorites_repository.dart';
import 'package:foxplay/game.dart';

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

void main() {
  testWidgets('search filters the catalog by game title', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: CatalogScreen(
        favoritesRepository: _MemoryFavoritesRepository(),
        catalogRepository: _MemoryCatalogRepository(demoGames),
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
      )),
    );
    await tester.pumpAndSettle();

    expect(find.text('No se pudo cargar el catálogo.'), findsOneWidget);
  });
}
