import 'package:arene_mobile/core/settings/theme_preference.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('la préférence absente utilise Nuit par défaut', () async {
    final store = _MemoryThemePreferenceStore();
    final container = _container(store);
    addTearDown(container.dispose);

    expect(
      await container.read(themePreferenceProvider.future),
      AreneThemePreference.nuit,
    );
    expect(AreneThemePreference.nuit.themeMode, ThemeMode.dark);
  });

  test('le choix est sauvegardé et relu au prochain démarrage', () async {
    final store = _MemoryThemePreferenceStore();
    final container = _container(store);
    addTearDown(container.dispose);
    await container.read(themePreferenceProvider.future);

    await container
        .read(themePreferenceProvider.notifier)
        .setPreference(AreneThemePreference.clair);
    expect(AreneThemePreference.clair.themeMode, ThemeMode.light);

    final nextContainer = _container(store);
    addTearDown(nextContainer.dispose);
    expect(
      await nextContainer.read(themePreferenceProvider.future),
      AreneThemePreference.clair,
    );
  });

  test('Comme le téléphone suit ThemeMode.system', () {
    expect(AreneThemePreference.systeme.themeMode, ThemeMode.system);
  });

  test('une valeur de préférence inconnue est ignorée', () {
    expect(AreneThemePreference.fromStorageValue('inconnue'), isNull);
  });
}

ProviderContainer _container(ThemePreferenceStore store) => ProviderContainer(
  overrides: [themePreferenceStoreProvider.overrideWithValue(store)],
);

class _MemoryThemePreferenceStore implements ThemePreferenceStore {
  AreneThemePreference? preference;

  @override
  Future<AreneThemePreference?> readPreference() async => preference;

  @override
  Future<void> writePreference(AreneThemePreference preference) async {
    this.preference = preference;
  }
}
