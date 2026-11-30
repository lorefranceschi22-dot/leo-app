import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:file_saver/file_saver.dart';

/// Salvataggio e scelta di file. Nel browser il salvataggio è un download;
/// su telefono la cartella di sistema. Isolato qui per poterlo sostituire
/// nei test.
class FileIo {
  const FileIo();

  /// Implementazione in uso (i test la sostituiscono).
  static FileIo current = const FileIo();

  Future<void> save(String name, String ext, Uint8List bytes, {String? mime}) =>
      FileSaver.instance.saveFile(
        name: name,
        bytes: bytes,
        fileExtension: ext,
        mimeType: mime == null ? MimeType.other : MimeType.custom,
        customMimeType: mime,
      );

  /// Restituisce i byte del file scelto, o null se l'utente annulla.
  Future<Uint8List?> pick(String ext) async {
    final f = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: [ext],
    );
    return f?.readAsBytes();
  }
}
