import 'package:shared_preferences/shared_preferences.dart';

class CompletionStorageService {
  CompletionStorageService({
    Future<SharedPreferences> Function()? preferencesProvider,
  }) : _preferencesProvider =
           preferencesProvider ?? SharedPreferences.getInstance;

  static const String completedIdsKey = 'nz_travel_completed_ids';

  final Future<SharedPreferences> Function() _preferencesProvider;

  Future<Set<String>> loadCompletedIds() async {
    final prefs = await _preferencesProvider();
    final stored = prefs.getStringList(completedIdsKey) ?? const <String>[];
    return stored.toSet();
  }

  Future<void> saveCompletedIds(Set<String> ids) async {
    final prefs = await _preferencesProvider();
    final sorted = ids.toList()..sort();
    await prefs.setStringList(completedIdsKey, sorted);
  }
}
