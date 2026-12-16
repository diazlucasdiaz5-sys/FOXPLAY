import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foxplay/catalog_screen.dart';

void main() {
  testWidgets('search filters the catalog by game title', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: CatalogScreen()),
    );

    expect(find.text('Neon Drift'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('catalog-search')), 'astro');
    await tester.pumpAndSettle();

    expect(find.text('Astro Garden'), findsOneWidget);
    expect(find.text('Neon Drift'), findsNothing);
  });

  testWidgets('favoriting a game shows it on the favorites page', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: CatalogScreen()),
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
  });
}
