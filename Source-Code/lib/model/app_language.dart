enum AppLanguage {
  english('en', 'English', 'EN'),
  tamil('ta', 'தமிழ்', 'TA');

  const AppLanguage(this.code, this.nativeLabel, this.shortLabel);

  final String code;
  final String nativeLabel;
  final String shortLabel;

  static AppLanguage fromCode(String? code) {
    if (code == tamil.code) return AppLanguage.tamil;
    return AppLanguage.english;
  }
}
