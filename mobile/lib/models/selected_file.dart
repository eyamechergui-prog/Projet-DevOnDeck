/// Un fichier choisi par l'utilisateur (photo, logo ou CV).
class SelectedFile {
  const SelectedFile({
    required this.path,
    required this.name,
    required this.size,
  });

  final String path;
  final String name;
  final int size;

  /// Extension en minuscules, avec le point (ex: ".pdf"), ou "" si absente.
  String get extension {
    final dotIndex = name.lastIndexOf('.');
    if (dotIndex < 0) return '';
    return name.substring(dotIndex).toLowerCase();
  }
}
