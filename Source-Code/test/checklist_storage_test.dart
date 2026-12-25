import 'package:flutter_test/flutter_test.dart';
import 'package:savevia/data/repositories/checklist_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ChecklistStorage', () {
    test('returns empty map initially and automatically persists checked items', () async {
      SharedPreferences.setMockInitialValues({});
      const storage = ChecklistStorage();

      expect(await storage.loadProgress(), isEmpty);

      final progress = {
        'srv_community_cert': {0, 2},
        'srv_patta_chitta': {1},
      };
      await storage.saveProgress(progress);

      final reloaded = await storage.loadProgress();
      expect(reloaded['srv_community_cert'], {0, 2});
      expect(reloaded['srv_patta_chitta'], {1});
    });

    test('persists removing individual checks and resetting a scheme', () async {
      SharedPreferences.setMockInitialValues({});
      const storage = ChecklistStorage();

      await storage.saveProgress({
        'srv_patta_chitta': {0, 1, 2},
      });
      final reloaded = await storage.loadProgress();
      expect(reloaded['srv_patta_chitta'], {0, 1, 2});

      reloaded.remove('srv_patta_chitta');
      await storage.saveProgress(reloaded);

      expect(await storage.loadProgress(), isEmpty);
    });
  });
}
