import 'package:flutter_test/flutter_test.dart';
import 'package:savevia/core/localization/app_language.dart';
import 'package:savevia/data/repositories/language_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('LanguageStorage', () {
    test('defaults to English and persists Tamil selection across reloads', () async {
      SharedPreferences.setMockInitialValues({});
      const storage = LanguageStorage();

      expect(await storage.loadLanguage(), AppLanguage.english);

      await storage.saveLanguage(AppLanguage.tamil);
      expect(await storage.loadLanguage(), AppLanguage.tamil);

      await storage.saveLanguage(AppLanguage.english);
      expect(await storage.loadLanguage(), AppLanguage.english);
    });
  });
}
