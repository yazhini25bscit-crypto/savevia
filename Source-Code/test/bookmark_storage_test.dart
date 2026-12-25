import 'package:flutter_test/flutter_test.dart';
import 'package:savevia/data/repositories/bookmark_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('BookmarkStorage', () {
    test('seeds default bookmarks on first run and persists additions', () async {
      SharedPreferences.setMockInitialValues({});
      const storage = BookmarkStorage();

      final initial = await storage.loadBookmarks();
      expect(initial, {'srv_community_cert', 'srv_patta_chitta'});

      final updated = {...initial, 'srv_driving_license'};
      await storage.saveBookmarks(updated);

      final reloaded = await storage.loadBookmarks();
      expect(reloaded, {
        'srv_community_cert',
        'srv_patta_chitta',
        'srv_driving_license',
      });
    });

    test('persists removing bookmarks including empty set across reload', () async {
      SharedPreferences.setMockInitialValues({
        BookmarkStorage.storageKey: ['srv_community_cert', 'srv_patta_chitta'],
      });
      const storage = BookmarkStorage();

      final loaded = await storage.loadBookmarks();
      loaded.remove('srv_patta_chitta');
      await storage.saveBookmarks(loaded);

      expect(await storage.loadBookmarks(), {'srv_community_cert'});

      await storage.saveBookmarks(<String>{});
      expect(await storage.loadBookmarks(), isEmpty);
    });
  });
}
