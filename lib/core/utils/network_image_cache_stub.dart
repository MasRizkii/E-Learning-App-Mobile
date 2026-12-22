import 'dart:typed_data';

/// Web stub: browser handles HTTP caching natively via Image.network.
bool get supportsDiskImageCache => false;

Uint8List? getCachedImageBytesSync(String url) => null;

void seedCachedImageBytes(String url, Uint8List bytes) {}

Future<Uint8List?> fetchAndCacheImageBytes(String url) async => null;
