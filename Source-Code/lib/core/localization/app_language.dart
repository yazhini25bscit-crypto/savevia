/// Supported UI languages for Savevia.
enum AppLanguage {
  english('en', 'EN', 'English'),
  tamil('ta', 'தமிழ்', 'தமிழ்');

  const AppLanguage(this.code, this.shortLabel, this.displayName);

  final String code;
  final String shortLabel;
  final String displayName;
}
