import 'dart:convert';

import 'package:flutter/services.dart';

import 'game.dart';

abstract interface class CatalogRepository {
  Future<List<Game>> load();
}

class AssetCatalogRepository implements CatalogRepository {
  const AssetCatalogRepository();

  @override
  Future<List<Game>> load() async {
    final source = await rootBundle.loadString('assets/catalog.json');
    final decoded = jsonDecode(source);
    if (decoded is! List) {
      throw const FormatException('El catálogo debe ser una lista JSON.');
    }

    final knownGames = <String, Game>{
      for (final game in demoGames) game.id: game,
    };
    final games = <Game>[];

    for (final entry in decoded) {
      if (entry is! Map<String, dynamic>) continue;
      final id = entry['id'];
      if (id is! String) continue;
      final knownGame = knownGames[id];
      if (knownGame == null) continue;
      games.add(
        Game(
          id: knownGame.id,
          title: _requiredText(entry, 'title'),
          developer: _requiredText(entry, 'developer'),
          genre: _requiredText(entry, 'genre'),
          description: _requiredText(entry, 'description'),
          platform: _requiredText(entry, 'platform'),
          version: _requiredText(entry, 'version'),
          size: _requiredText(entry, 'size'),
          status: _reviewStatus(entry['status']),
          color: knownGame.color,
          icon: knownGame.icon,
        ),
      );
    }
    return games;
  }

  static String _requiredText(Map<String, dynamic> entry, String key) {
    final value = entry[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('El catálogo tiene un campo "$key" inválido.');
    }
    return value;
  }

  static ReviewStatus _reviewStatus(Object? value) {
    return switch (value) {
      'verified' => ReviewStatus.verified,
      'rejected' => ReviewStatus.rejected,
      _ => ReviewStatus.inReview,
    };
  }
}
