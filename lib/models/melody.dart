/// A lullaby or a noise bundled with the app, by default under `assets/audio/`.
class Melody {
  const Melody(
    this.fileName,
    this.title, {
    this.translations = const {},
    this.folder = 'audio',
    this.optional = false,
  });

  final String fileName;

  /// Italian title, also used where there is no translation.
  final String title;

  /// Titles in other languages, by language code.
  final Map<String, String> translations;
  final String folder;

  /// Played only if the user adds it.
  final bool optional;

  String get assetPath => 'assets/$folder/$fileName';

  String titleIn(String languageCode) =>
      languageCode == 'it' ? title : translations[languageCode] ?? translations['en'] ?? title;

  @override
  bool operator ==(Object other) =>
      other is Melody && other.assetPath == assetPath && other.title == title;

  @override
  int get hashCode => Object.hash(assetPath, title);

  @override
  String toString() => 'Melody($fileName)';
}
