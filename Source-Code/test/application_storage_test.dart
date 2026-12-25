import 'package:flutter_test/flutter_test.dart';
import 'package:savevia/data/models/gov_service.dart';
import 'package:savevia/data/repositories/application_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ApplicationStorage', () {
    test('seeds initial tracked applications and persists status updates', () async {
      SharedPreferences.setMockInitialValues({});
      const storage = ApplicationStorage();

      final initial = await storage.loadApplications();
      expect(initial.length, 3);
      expect(initial.first.referenceId, 'SAV-TN-2026-8412');

      final updated = initial.map((app) {
        if (app.referenceId != 'SAV-TN-2026-9188') return app;
        return app.copyWith(
          status: ApplicationStatus.inReview,
          progress: 0.65,
        );
      }).toList();

      await storage.saveApplications(updated);
      final reloaded = await storage.loadApplications();
      final target =
          reloaded.firstWhere((a) => a.referenceId == 'SAV-TN-2026-9188');
      expect(target.status, ApplicationStatus.inReview);
      expect(target.progress, 0.65);
    });
  });
}
