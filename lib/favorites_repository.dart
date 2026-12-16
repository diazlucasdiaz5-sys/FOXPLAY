import 'package:shared_preferences/shared_preferences.dart';

abstract interface class FavoritesRepository {
  Future<Set<String>> load();
  Future<void> save(Set<String> gameIds);
}

class SharedPreferencesFavoritesRepository implements FavoritesRepository {
  const SharedPreferencesFavoritesRepository();

  static const _storageKey = 'foxplay.favorite_game_ids';

  @override
  Future<Set<String>> load() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getStringList(_storageKey)?.toSet() ?? <String>{};
  }

  @override
  Future<void> save(Set<String> gameIds) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(_storageKey, gameIds.toList());
  }
}
