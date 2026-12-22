import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/network_image_cache.dart';
import 'home_skeleton.dart';

class AppNetworkImage extends StatefulWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final IconData placeholderIcon;

  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholderIcon = Icons.image_rounded,
  });

  @override
  State<AppNetworkImage> createState() => _AppNetworkImageState();
}

class _AppNetworkImageState extends State<AppNetworkImage> {
  static final Map<String, Uint8List> _decodedDataUriCache = <String, Uint8List>{};
  static const int _maxDataUriEntries = 24;

  Uint8List? _memoryBytes;
  bool _isLoading = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _resolveSource();
  }

  @override
  void didUpdateWidget(covariant AppNetworkImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      _resolveSource();
    }
  }

  Uint8List? _decodeDataUriCached(String dataUri) {
    final existing = _decodedDataUriCache[dataUri];
    if (existing != null) return existing;
    final bytes = Uri.tryParse(dataUri)?.data?.contentAsBytes();
    if (bytes != null && bytes.isNotEmpty) {
      if (_decodedDataUriCache.length >= _maxDataUriEntries) {
        _decodedDataUriCache.remove(_decodedDataUriCache.keys.first);
      }
      _decodedDataUriCache[dataUri] = bytes;
      return bytes;
    }
    return null;
  }

  void _resolveSource() {
    final trimmed = widget.imageUrl.trim();
    if (trimmed.isEmpty) {
      _memoryBytes = null;
      _isLoading = false;
      _hasError = true;
      return;
    }

    if (trimmed.startsWith('data:image/')) {
      final bytes = _decodeDataUriCached(trimmed);
      _memoryBytes = bytes;
      _isLoading = false;
      _hasError = bytes == null || bytes.isEmpty;
      return;
    }

    if (!supportsDiskImageCache) {
      _memoryBytes = null;
      _isLoading = false;
      _hasError = false;
      return;
    }

    final syncCached = getCachedImageBytesSync(trimmed);
    if (syncCached != null) {
      _memoryBytes = syncCached;
      _isLoading = false;
      _hasError = false;
      return;
    }

    _memoryBytes = null;
    _isLoading = true;
    _hasError = false;
    _fetchFromDiskCache(trimmed);
  }

  Future<void> _fetchFromDiskCache(String url) async {
    final bytes = await fetchAndCacheImageBytes(url);
    if (!mounted || widget.imageUrl.trim() != url) return;
    setState(() {
      _isLoading = false;
      if (bytes != null && bytes.isNotEmpty) {
        _memoryBytes = bytes;
        _hasError = false;
      } else {
        _memoryBytes = null;
        _hasError = true;
      }
    });
  }

  int _resolveCacheWidth(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0);
    final w = widget.width;
    final h = widget.height;
    if (w != null && w.isFinite && w > 0) {
      final maxDim = (h != null && h.isFinite && h > w) ? h : w;
      return (maxDim * dpr).round().clamp(48, 1080);
    }
    final screenW = MediaQuery.sizeOf(context).width;
    return (screenW * dpr).round().clamp(360, 1080);
  }

  Widget _buildPlaceholder({required bool showProgressIcon}) {
    final placeholder = Container(
      width: widget.width,
      height: widget.height,
      color: AppColors.surfaceSunken,
      child: Center(
        child: Icon(
          showProgressIcon ? Icons.image_outlined : widget.placeholderIcon,
          color: AppColors.textSecondary.withAlpha(showProgressIcon ? 80 : 120),
          size: 26,
        ),
      ),
    );

    if (showProgressIcon) {
      return ShimmerEffect(child: placeholder);
    }
    return placeholder;
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = widget.imageUrl.trim();
    final cacheWidth = _resolveCacheWidth(context);

    Widget content;
    if (_hasError || trimmed.isEmpty) {
      content = _buildPlaceholder(showProgressIcon: false);
    } else if (_memoryBytes != null) {
      content = Image.memory(
        _memoryBytes!,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        cacheWidth: cacheWidth,
        gaplessPlayback: true,
        filterQuality: FilterQuality.low,
        errorBuilder: (context, error, stackTrace) =>
            _buildPlaceholder(showProgressIcon: false),
      );
    } else if (_isLoading) {
      content = _buildPlaceholder(showProgressIcon: true);
    } else {
      content = Image.network(
        trimmed,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        cacheWidth: cacheWidth,
        gaplessPlayback: true,
        filterQuality: FilterQuality.low,
        errorBuilder: (context, error, stackTrace) =>
            _buildPlaceholder(showProgressIcon: false),
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return _buildPlaceholder(showProgressIcon: true);
        },
      );
    }

    if (widget.borderRadius != null) {
      return ClipRRect(
        borderRadius: widget.borderRadius!,
        child: content,
      );
    }

    return content;
  }
}
