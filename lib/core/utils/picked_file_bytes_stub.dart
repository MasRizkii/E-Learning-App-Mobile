import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// Reads raw bytes from [file] on platforms without direct `dart:io` access.
Future<Uint8List?> readPickedFileBytes(PlatformFile file) async => file.bytes;
