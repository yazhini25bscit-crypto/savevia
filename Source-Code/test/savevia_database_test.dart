import 'package:flutter_test/flutter_test.dart';
import 'package:savevia/core/security/password_hasher.dart';
import 'package:savevia/data/database/savevia_database.dart';
import 'package:savevia/data/models/gov_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('PasswordHasher Security', () {
    test('generates unique salts and verifies salted password hashes', () {
      final salt1 = PasswordHasher.generateSalt();
      final salt2 = PasswordHasher.generateSalt();
      expect(salt1, isNot(equals(salt2)));

      const secret = 'CitizenPass123';
      final hash1 = PasswordHasher.hashPassword(secret, salt1);
      final hash2 = PasswordHasher.hashPassword(secret, salt2);

      expect(hash1, isNot(equals(secret)));
      expect(hash1, isNot(equals(hash2)));
      expect(PasswordHasher.verifyPassword(secret, salt1, hash1), isTrue);
      expect(PasswordHasher.verifyPassword('WrongPass123', salt1, hash1), isFalse);
    });
  });

  group('SaveviaDatabase SQLite Persistence', () {
    test('registers, authenticates, rejects duplicates/wrong passwords, and resets password', () async {
      final db = SaveviaDatabase();
      addTearDown(db.close);

      // Demo citizen account seeded on DB creation
      final demoLogin = await db.authenticateUser(
        contact: SaveviaDatabase.defaultDemoContact,
        password: SaveviaDatabase.defaultDemoPassword,
      );
      expect(demoLogin.isSuccess, isTrue);

      // Register new user
      final reg = await db.registerUser(
        fullName: 'Ananya Mani',
        contact: 'ananya@example.com',
        password: 'MyPassword99',
      );
      expect(reg.isSuccess, isTrue);
      expect(reg.user?.fullName, 'Ananya Mani');

      // Reject duplicate registration
      final dup = await db.registerUser(
        fullName: 'Ananya Duplicate',
        contact: 'ANANYA@example.com',
        password: 'AnotherPassword1',
      );
      expect(dup.isSuccess, isFalse);

      // Reject wrong password
      final badAuth = await db.authenticateUser(
        contact: 'ananya@example.com',
        password: 'WrongPassword1',
      );
      expect(badAuth.isSuccess, isFalse);

      // Reset password and authenticate with new password
      final resetOk = await db.resetPassword(
        contact: 'ananya@example.com',
        newPassword: 'UpdatedPass456',
      );
      expect(resetOk, isTrue);
      final newAuth = await db.authenticateUser(
        contact: 'ananya@example.com',
        password: 'UpdatedPass456',
      );
      expect(newAuth.isSuccess, isTrue);
    });

    test('persists schemes, bookmarks, checklists, preferences, and activity history', () async {
      final db = SaveviaDatabase();
      addTearDown(db.close);

      // Schemes
      final schemes = await db.loadSchemes();
      expect(schemes.length, 13);

      // Preferences
      await db.setPreference('language', 'ta');
      await db.setPreference('dark_mode', 'true');
      expect(await db.getPreference('language'), 'ta');
      expect(await db.getPreference('dark_mode'), 'true');

      // Bookmarks
      const user = 'ananya@example.com';
      final initialBookmarks = await db.loadBookmarks(user);
      expect(initialBookmarks, {'srv_community_cert', 'srv_patta_chitta'});
      await db.saveBookmarks(user, {'srv_education_scholarship'});
      expect(await db.loadBookmarks(user), {'srv_education_scholarship'});

      // Checklists
      await db.saveChecklists(user, {
        'srv_education_scholarship': {0, 2},
      });
      final checklists = await db.loadChecklists(user);
      expect(checklists['srv_education_scholarship'], {0, 2});

      // Tracked applications & Activity history
      final apps = await db.loadApplications(user);
      expect(apps.length, 3);
      final updatedApps = apps
          .map(
            (a) => a.referenceId == 'SAV-TN-2026-9188'
                ? a.copyWith(status: ApplicationStatus.approved, progress: 1.0)
                : a,
          )
          .toList();
      await db.saveApplications(user, updatedApps);
      final reloadedApps = await db.loadApplications(user);
      expect(
        reloadedApps
            .firstWhere((a) => a.referenceId == 'SAV-TN-2026-9188')
            .status,
        ApplicationStatus.approved,
      );

      await db.logActivity(
        userContact: user,
        eventType: 'bookmark_added',
        titleEn: 'Scheme Bookmarked',
        titleTa: 'திட்டம் சேமிப்பட்டது',
        detailEn: 'srv_education_scholarship',
        detailTa: 'srv_education_scholarship',
      );
      final history = await db.loadActivityHistory(user);
      expect(history, isNotEmpty);
      expect(history.first.eventType, 'bookmark_added');
    });

    test('updates user profile details and rejects duplicate contact conflicts', () async {
      final db = SaveviaDatabase();
      addTearDown(db.close);

      await db.registerUser(
        fullName: 'Karthik Selvam',
        contact: 'karthik@example.com',
        password: 'Password123!',
      );

      final conflict = await db.updateUserProfile(
        currentContact: 'karthik@example.com',
        newFullName: 'Karthik Updated',
        newContact: SaveviaDatabase.defaultDemoContact,
      );
      expect(conflict.isSuccess, isFalse);

      final updated = await db.updateUserProfile(
        currentContact: 'karthik@example.com',
        newFullName: 'Karthik Raja',
        newContact: 'karthik.raja@example.com',
      );
      expect(updated.isSuccess, isTrue);
      expect(updated.user?.fullName, 'Karthik Raja');
      expect(updated.user?.contact, 'karthik.raja@example.com');

      final loginUpdated = await db.authenticateUser(
        contact: 'karthik.raja@example.com',
        password: 'Password123!',
      );
      expect(loginUpdated.isSuccess, isTrue);
      expect(loginUpdated.user?.fullName, 'Karthik Raja');
    });
  });
}
