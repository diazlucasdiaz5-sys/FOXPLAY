import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class GameDraft {
  const GameDraft({
    this.title = '',
    this.developer = '',
    this.description = '',
    this.genre = '',
    this.platform = 'Android',
  });

  final String title;
  final String developer;
  final String description;
  final String genre;
  final String platform;

  Map<String, Object> toJson() => {
        'title': title,
        'developer': developer,
        'description': description,
        'genre': genre,
        'platform': platform,
      };

  factory GameDraft.fromJson(Map<String, Object?> json) => GameDraft(
        title: json['title'] is String ? json['title']! as String : '',
        developer: json['developer'] is String ? json['developer']! as String : '',
        description:
            json['description'] is String ? json['description']! as String : '',
        genre: json['genre'] is String ? json['genre']! as String : '',
        platform: json['platform'] is String ? json['platform']! as String : 'Android',
      );

  String get validationError {
    if (title.trim().length < 3) return 'El título debe tener al menos 3 caracteres.';
    if (developer.trim().length < 2) return 'Indica el nombre del desarrollador.';
    if (genre.trim().isEmpty) return 'Indica un género.';
    if (description.trim().length < 20) {
      return 'La descripción debe tener al menos 20 caracteres.';
    }
    return '';
  }
}

abstract interface class StudioRepository {
  Future<GameDraft> load();
  Future<void> save(GameDraft draft);
  Future<void> clear();
}

class SharedPreferencesStudioRepository implements StudioRepository {
  const SharedPreferencesStudioRepository();

  static const _draftKey = 'foxplay.studio_draft';

  @override
  Future<GameDraft> load() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_draftKey);
    if (encoded == null) return const GameDraft();
    final decoded = jsonDecode(encoded);
    if (decoded is! Map) return const GameDraft();
    return GameDraft.fromJson(decoded.cast<String, Object?>());
  }

  @override
  Future<void> save(GameDraft draft) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_draftKey, jsonEncode(draft.toJson()));
  }

  @override
  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_draftKey);
  }
}
