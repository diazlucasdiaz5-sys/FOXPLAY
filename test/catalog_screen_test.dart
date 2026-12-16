import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foxplay/catalog_screen.dart';
import 'package:foxplay/favorites_repository.dart';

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
      )),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Favoritos').last);
    await tester.pumpAndSettle();

    expect(find.text('Astro Garden'), findsOneWidget);
    expect(find.text('Neon Drift'), findsNothing);
  });
}
