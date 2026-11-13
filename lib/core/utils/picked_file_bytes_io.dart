import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// Reads raw bytes from [file], falling back to its local filesystem path
/// on mobile/desktop when the picker plugin omits inline bytes.
Future<Uint8List?> readPickedFileBytes(PlatformFile file) async {
  if (file.bytes != null) return file.bytes;
  final path = file.path;
  if (path == null || path.isEmpty) return null;
  try {
    return await File(path).readAsBytes();
  } catch (_) {
    return null;
  }
}
