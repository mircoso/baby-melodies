/// A lullaby bundled with the app under `assets/audio/`.
class Melody {
  const Melody(this.fileName, this.title);

  final String fileName;
  final String title;

  String get assetPath => 'assets/audio/$fileName';

  @override
  bool operator ==(Object other) =>
      other is Melody && other.fileName == fileName && other.title == title;

  @override
  int get hashCode => Object.hash(fileName, title);

  @override
  String toString() => 'Melody($fileName)';
}
