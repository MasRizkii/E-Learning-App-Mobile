import 'dart:io';
import 'dart:typed_data';

bool get supportsDiskImageCache => true;

final Map<String, Uint8List> _memoryBytesCache = <String, Uint8List>{};
final Map<String, Future<Uint8List?>> _inFlightRequests = <String, Future<Uint8List?>>{};
const int _maxMemoryEntries = 32;
const int _maxMemoryEntryBytes = 2 * 1024 * 1024; // 2 MB

String _stableCacheKey(String url) {
  // 64-bit FNV-1a hash + length to avoid filesystem-unsafe characters in cache filenames.
  var hash = 0xcbf29ce484222325;
  for (final unit in url.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x100000001b3) & 0xFFFFFFFFFFFFFFFF;
  }
  return '${hash.toRadixString(16)}_${url.length}';
}

File _cacheFileForUrl(String url) {
  final dirPath = '${Directory.systemTemp.path}${Platform.pathSeparator}elearning_img_cache';
  return File('$dirPath${Platform.pathSeparator}${_stableCacheKey(url)}.bin');
}

void _putMemory(String url, Uint8List bytes) {
  if (bytes.isEmpty || bytes.length > _maxMemoryEntryBytes) return;
  if (_memoryBytesCache.length >= _maxMemoryEntries) {
    _memoryBytesCache.remove(_memoryBytesCache.keys.first);
  }
  _memoryBytesCache[url] = bytes;
}

/// Synchronously returns cached image bytes from RAM or local temp disk cache.
Uint8List? getCachedImageBytesSync(String url) {
  final inRam = _memoryBytesCache[url];
  if (inRam != null && inRam.isNotEmpty) return inRam;

  try {
    final file = _cacheFileForUrl(url);
    if (file.existsSync()) {
      final bytes = file.readAsBytesSync();
      if (bytes.isNotEmpty) {
        _putMemory(url, bytes);
        return bytes;
      }
    }
  } catch (_) {}
  return null;
}

/// Seeds RAM (and temp disk) cache with already-available bytes such as a newly uploaded banner.
void seedCachedImageBytes(String url, Uint8List bytes) {
  if (url.trim().isEmpty || bytes.isEmpty) return;
  _putMemory(url, bytes);
  try {
    final file = _cacheFileForUrl(url);
    if (!file.parent.existsSync()) {
      file.parent.createSync(recursive: true);
    }
    file.writeAsBytes(bytes, flush: false);
  } catch (_) {}
}

/// Downloads an image once (deduplicating concurrent callers) and persists it to disk cache.
Future<Uint8List?> fetchAndCacheImageBytes(String url) {
  final existing = _inFlightRequests[url];
  if (existing != null) return existing;

  final future = _downloadAndPersist(url).whenComplete(() {
    _inFlightRequests.remove(url);
  });
  _inFlightRequests[url] = future;
  return future;
}

Future<Uint8List?> _downloadAndPersist(String url) async {
  final cached = getCachedImageBytesSync(url);
  if (cached != null) return cached;

  final uri = Uri.tryParse(url);
  if (uri == null || (!uri.isScheme('http') && !uri.isScheme('https'))) {
    return null;
  }

  final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  try {
    final request = await client.getUrl(uri).timeout(const Duration(seconds: 10));
    final response = await request.close().timeout(const Duration(seconds: 20));
    if (response.statusCode != HttpStatus.ok) {
      await response.drain<void>();
      return null;
    }

    final builder = BytesBuilder(copy: false);
    await for (final chunk in response.timeout(const Duration(seconds: 20))) {
      builder.add(chunk);
    }
    final bytes = builder.takeBytes();
    if (bytes.isEmpty) return null;

    _putMemory(url, bytes);
    try {
      final file = _cacheFileForUrl(url);
      if (!file.parent.existsSync()) {
        file.parent.createSync(recursive: true);
      }
      await file.writeAsBytes(bytes, flush: false);
    } catch (_) {}

    return bytes;
  } catch (_) {
    return null;
  } finally {
    client.close(force: false);
  }
}
