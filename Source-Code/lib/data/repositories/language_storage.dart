import '../../core/localization/app_language.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists the user's selected UI language (English or Tamil) across restarts.
class LanguageStorage {
  const LanguageStorage();

  static const String storageKey = 'savevia_app_language';

  Future<AppLanguage> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(storageKey);
    if (code == AppLanguage.tamil.code) {
      return AppLanguage.tamil;
    }
    return AppLanguage.english;
  }

  Future<void> saveLanguage(AppLanguage language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, language.code);
  }
}
