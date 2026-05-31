import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum MapProviderType { osm, google }
enum InputTab { image, video, stream }

final inputTabProvider = StateProvider<InputTab>((ref) => InputTab.image);

final confidenceProvider = StateProvider<double>((ref) => 0.25);
final iouThresholdProvider = StateProvider<double>((ref) => 0.45);

final mapProviderTypeProvider =
    StateProvider<MapProviderType>((ref) => MapProviderType.osm);

final selectedAnomalyIdsProvider =
    StateProvider<Set<String>>((ref) => {});

final historySearchProvider = StateProvider<String>((ref) => '');
final historySeverityFilterProvider =
    StateProvider<String>((ref) => 'all');
final historyPageProvider = StateProvider<int>((ref) => 0);

// Settings backed by SharedPreferences
final sharedPreferencesProvider =
    FutureProvider<SharedPreferences>((ref) async {
  return SharedPreferences.getInstance();
});

class SettingsNotifier extends StateNotifier<Map<String, dynamic>> {
  SettingsNotifier()
      : super({
          'defaultConfidence': 0.25,
          'defaultIou': 0.45,
          'selectedModel': 'yolov8',
        });

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    state = {
      'defaultConfidence': prefs.getDouble('defaultConfidence') ?? 0.25,
      'defaultIou': prefs.getDouble('defaultIou') ?? 0.45,
      'selectedModel': prefs.getString('selectedModel') ?? 'yolov8',
    };
  }

  Future<void> setConfidence(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('defaultConfidence', value);
    state = {...state, 'defaultConfidence': value};
  }

  Future<void> setIou(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('defaultIou', value);
    state = {...state, 'defaultIou': value};
  }

  Future<void> setModel(String modelId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selectedModel', modelId);
    state = {...state, 'selectedModel': modelId};
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, Map<String, dynamic>>(
  (ref) {
    final n = SettingsNotifier();
    n.load();
    return n;
  },
);
