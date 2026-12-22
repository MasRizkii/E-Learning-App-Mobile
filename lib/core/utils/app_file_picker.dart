import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'picked_file_bytes.dart';

class PickedFileData {
  final String name;
  final Uint8List bytes;
  final int sizeBytes;
  final String formattedSize;

  const PickedFileData({
    required this.name,
    required this.bytes,
    required this.sizeBytes,
    required this.formattedSize,
  });
}

class AppFilePickException implements Exception {
  final String title;
  final String message;

  const AppFilePickException(this.title, this.message);

  @override
  String toString() => message;
}

String formatFileSize(
  int bytes, {
  int mbDecimals = 1,
  int kbDecimals = 0,
}) {
  if (bytes > 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(mbDecimals)} MB';
  }
  return '${(bytes / 1024).toStringAsFixed(kbDecimals)} KB';
}

/// Picks a single file with optional extension and byte-size validation.
/// Returns `null` when the user cancels the picker.
Future<PickedFileData?> pickValidatedFile({
  FileType type = FileType.custom,
  List<String>? allowedExtensions,
  int? maxBytes,
  String unreadableTitle = 'Berkas Tidak Terbaca',
  String unreadableMessage = 'Berkas tidak dapat dibaca. Silakan pilih ulang berkas.',
  String oversizedTitle = 'Berkas Terlalu Besar',
  String? oversizedMessage,
  String invalidExtensionTitle = 'Format File Tidak Sesuai',
  String? invalidExtensionMessage,
  int mbDecimals = 1,
  int kbDecimals = 0,
}) async {
  final result = await FilePicker.platform.pickFiles(
    type: type,
    withData: true,
    allowedExtensions: type == FileType.custom ? allowedExtensions : null,
  );
  if (result == null || result.files.isEmpty) return null;

  final file = result.files.first;
  final fileName = file.name.trim();

  if (allowedExtensions != null && allowedExtensions.isNotEmpty) {
    final dotIdx = fileName.lastIndexOf('.');
    final ext = dotIdx >= 0 ? fileName.substring(dotIdx + 1).toLowerCase() : '';
    final normalizedAllowed = allowedExtensions.map((e) => e.toLowerCase()).toSet();
    if (ext.isEmpty || !normalizedAllowed.contains(ext)) {
      throw AppFilePickException(
        invalidExtensionTitle,
        invalidExtensionMessage ??
            'Format yang diizinkan: ${allowedExtensions.map((e) => e.toUpperCase()).join(', ')}.',
      );
    }
  }

  final bytes = await readPickedFileBytes(file);
  if (bytes == null) {
    throw AppFilePickException(unreadableTitle, unreadableMessage);
  }

  final actualBytes = bytes.isNotEmpty ? bytes.length : file.size;
  if (maxBytes != null && actualBytes > maxBytes) {
    throw AppFilePickException(
      oversizedTitle,
      oversizedMessage ?? 'Ukuran berkas melebihi batas maksimal ${formatFileSize(maxBytes)}.',
    );
  }

  return PickedFileData(
    name: fileName,
    bytes: bytes,
    sizeBytes: actualBytes,
    formattedSize: formatFileSize(
      actualBytes,
      mbDecimals: mbDecimals,
      kbDecimals: kbDecimals,
    ),
  );
}
