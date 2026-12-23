import 'package:file_picker/file_picker.dart';

import '../models/selected_file.dart';

/// Ouvre le sélecteur de fichiers du téléphone.
/// Renvoie null si l'utilisateur annule. Lance une [FilePickingException]
/// si le fichier n'a pas pu être chargé.
class FilePickingException implements Exception {
  const FilePickingException();

  String get message => 'Erreur de chargement du fichier. Veuillez réessayer.';
}

Future<SelectedFile?> pickFile({
  required List<String> allowedExtensions,
}) async {
  try {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
    );
    if (result == null || result.files.isEmpty) return null;

    final file = result.files.first;
    final path = file.path;
    if (path == null) throw const FilePickingException();

    return SelectedFile(path: path, name: file.name, size: file.size);
  } on FilePickingException {
    rethrow;
  } catch (_) {
    throw const FilePickingException();
  }
}

/// Extensions autorisées (identiques au backend).
const List<String> imageExtensions = ['png', 'jpg', 'jpeg', 'webp'];
const List<String> resumeExtensions = ['pdf', 'doc', 'docx'];
