import 'package:shared_preferences/shared_preferences.dart';

class FoxplayPreferences {
  const FoxplayPreferences({
    this.profileName = 'Jugador',
    this.platform = 'Todos',
  });

  final String profileName;
  final String platform;
}

abstract interface class SettingsRepository {
  Future<FoxplayPreferences> load();
  Future<void> save(FoxplayPreferences preferences);
}

class SharedPreferencesSettingsRepository implements SettingsRepository {
  const SharedPreferencesSettingsRepository();

  static const _profileNameKey = 'foxplay.profile_name';
  static const _platformKey = 'foxplay.platform';
  static const _platforms = {'Todos', 'Android', 'PC'};

  @override
  Future<FoxplayPreferences> load() async {
    final preferences = await SharedPreferences.getInstance();
    final platform = preferences.getString(_platformKey);
    return FoxplayPreferences(
      profileName: preferences.getString(_profileNameKey) ?? 'Jugador',
      platform: platform != null && _platforms.contains(platform)
          ? platform
          : 'Todos',
    );
  }

  @override
  Future<void> save(FoxplayPreferences preferences) async {
    final preferencesStore = await SharedPreferences.getInstance();
    await preferencesStore.setString(_profileNameKey, preferences.profileName);
    await preferencesStore.setString(_platformKey, preferences.platform);
  }
}
