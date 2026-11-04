import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final themePreferenceStoreProvider = Provider<ThemePreferenceStore>(
  (ref) => SharedPreferencesThemePreferenceStore(SharedPreferencesAsync()),
);

final themePreferenceProvider =
    AsyncNotifierProvider<ThemePreferenceController, AreneThemePreference>(
      ThemePreferenceController.new,
      retry: (_, _) => null,
    );

enum AreneThemePreference {
  nuit,
  clair,
  systeme;

  static AreneThemePreference? fromStorageValue(String? value) {
    for (final preference in values) {
      if (preference.name == value) return preference;
    }
    return null;
  }

  ThemeMode get themeMode => switch (this) {
    AreneThemePreference.nuit => ThemeMode.dark,
    AreneThemePreference.clair => ThemeMode.light,
    AreneThemePreference.systeme => ThemeMode.system,
  };
}

abstract interface class ThemePreferenceStore {
  Future<AreneThemePreference?> readPreference();

  Future<void> writePreference(AreneThemePreference preference);
}

class SharedPreferencesThemePreferenceStore implements ThemePreferenceStore {
  const SharedPreferencesThemePreferenceStore(this.preferences);

  static const _key = 'theme_preference';

  final SharedPreferencesAsync preferences;

  @override
  Future<AreneThemePreference?> readPreference() async {
    final value = await preferences.getString(_key);
    return AreneThemePreference.fromStorageValue(value);
  }

  @override
  Future<void> writePreference(AreneThemePreference preference) =>
      preferences.setString(_key, preference.name);
}

class ThemePreferenceController extends AsyncNotifier<AreneThemePreference> {
  @override
  Future<AreneThemePreference> build() async =>
      await ref.read(themePreferenceStoreProvider).readPreference() ??
      AreneThemePreference.nuit;

  Future<void> setPreference(AreneThemePreference preference) async {
    await ref.read(themePreferenceStoreProvider).writePreference(preference);
    state = AsyncData(preference);
  }
}
