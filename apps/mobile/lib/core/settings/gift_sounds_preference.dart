import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final giftSoundsPreferenceStoreProvider = Provider<GiftSoundsPreferenceStore>(
  (ref) => SharedPreferencesGiftSoundsPreferenceStore(SharedPreferencesAsync()),
);

final giftSoundsEnabledProvider =
    AsyncNotifierProvider<GiftSoundsEnabledController, bool>(
      GiftSoundsEnabledController.new,
      retry: (_, _) => null,
    );

abstract interface class GiftSoundsPreferenceStore {
  Future<bool?> readEnabled();

  Future<void> writeEnabled(bool enabled);
}

class SharedPreferencesGiftSoundsPreferenceStore
    implements GiftSoundsPreferenceStore {
  const SharedPreferencesGiftSoundsPreferenceStore(this.preferences);

  static const _key = 'gift_sounds_enabled';

  final SharedPreferencesAsync preferences;

  @override
  Future<bool?> readEnabled() => preferences.getBool(_key);

  @override
  Future<void> writeEnabled(bool enabled) => preferences.setBool(_key, enabled);
}

class GiftSoundsEnabledController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async =>
      await ref.read(giftSoundsPreferenceStoreProvider).readEnabled() ?? true;

  Future<void> setEnabled(bool enabled) async {
    await ref.read(giftSoundsPreferenceStoreProvider).writeEnabled(enabled);
    state = AsyncData(enabled);
  }
}
