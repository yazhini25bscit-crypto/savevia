import 'package:shared_preferences/shared_preferences.dart';

/// Persists bookmarked government scheme IDs across app restarts.
class BookmarkStorage {
  const BookmarkStorage({
    this.defaults = const {'srv_community_cert', 'srv_patta_chitta'},
  });

  static const String storageKey = 'savevia_bookmarked_scheme_ids';

  final Set<String> defaults;

  /// Loads saved scheme IDs, seeding defaults only on first launch.
  Future<Set<String>> loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(storageKey)) {
      final seeded = defaults.toList();
      await prefs.setStringList(storageKey, seeded);
      return {...defaults};
    }
    final stored = prefs.getStringList(storageKey) ?? const <String>[];
    return stored.toSet();
  }

  /// Writes the current set of bookmarked scheme IDs to persistent storage.
  Future<void> saveBookmarks(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(storageKey, ids.toList());
  }
}
