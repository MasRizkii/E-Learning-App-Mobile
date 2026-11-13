import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../../core/theme/theme.dart';

/// Displays an interactive pan & zoom crop dialog for profile photos
/// and returns the cropped PNG bytes.
Future<Uint8List?> showAvatarCropDialog(
  BuildContext context,
  Uint8List sourceBytes,
) {
  return showDialog<Uint8List>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _AvatarCropDialog(sourceBytes: sourceBytes),
  );
}

class _AvatarCropDialog extends StatefulWidget {
  final Uint8List sourceBytes;

  const _AvatarCropDialog({required this.sourceBytes});

  @override
  State<_AvatarCropDialog> createState() => _AvatarCropDialogState();
}

class _AvatarCropDialogState extends State<_AvatarCropDialog> {
  final GlobalKey _cropBoundaryKey = GlobalKey();
  final TransformationController _transformController =
      TransformationController();
  double _zoom = 1.0;
  bool _isCropping = false;

  static const double _viewportSize = 240.0;

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  void _applyZoom(double newZoom) {
    final currentMatrix = _transformController.value.clone();
    final translation = currentMatrix.getTranslation();
    final center = _viewportSize / 2;

    final dx = center - (center - translation.x) * (newZoom / _zoom);
    final dy = center - (center - translation.y) * (newZoom / _zoom);

    setState(() {
      _zoom = newZoom;
      _transformController.value = Matrix4.identity()
        ..translateByDouble(dx, dy, 0, 1)
        ..scaleByDouble(newZoom, newZoom, 1, 1);
    });
  }

  void _resetTransform() {
    setState(() {
      _zoom = 1.0;
      _transformController.value = Matrix4.identity();
    });
  }

  Future<void> _confirmCrop() async {
    if (_isCropping) return;
    setState(() => _isCropping = true);

    try {
      final boundary =
          _cropBoundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary != null) {
        final ui.Image image = await boundary.toImage(pixelRatio: 1.5);
        try {
          final byteData = await image.toByteData(
            format: ui.ImageByteFormat.png,
          );
          if (byteData != null && mounted) {
            Navigator.of(context).pop(byteData.buffer.asUint8List());
            return;
          }
        } finally {
          image.dispose();
        }
      }
      if (mounted) {
        Navigator.of(context).pop(widget.sourceBytes);
      }
    } catch (_) {
      if (mounted) {
        Navigator.of(context).pop(widget.sourceBytes);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppDimensions.roundedLg),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Potong Foto Profil',
                    style: AppTypography.h2.copyWith(fontSize: 17),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                    onPressed: _isCropping
                        ? null
                        : () => Navigator.of(context).pop(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Geser dan perbesar foto agar pas di dalam lingkaran profil.',
                style: AppTypography.bodySm.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),

              // Square Crop Viewport with Circular Guide Overlay
              Center(
                child: Container(
                  width: _viewportSize,
                  height: _viewportSize,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: AppDimensions.roundedMd,
                    border: Border.all(color: AppColors.border, width: 1.5),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      RepaintBoundary(
                        key: _cropBoundaryKey,
                        child: SizedBox(
                          width: _viewportSize,
                          height: _viewportSize,
                          child: InteractiveViewer(
                            transformationController: _transformController,
                            minScale: 1.0,
                            maxScale: 4.0,
                            panEnabled: true,
                            scaleEnabled: true,
                            boundaryMargin: const EdgeInsets.all(120),
                            onInteractionEnd: (_) {
                              final currentScale = _transformController.value
                                  .getMaxScaleOnAxis()
                                  .clamp(1.0, 4.0);
                              if ((currentScale - _zoom).abs() > 0.02) {
                                setState(() => _zoom = currentScale);
                              }
                            },
                            child: Image.memory(
                              widget.sourceBytes,
                              width: _viewportSize,
                              height: _viewportSize,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      IgnorePointer(
                        child: CustomPaint(
                          size: const Size(_viewportSize, _viewportSize),
                          painter: _CircleCropOverlayPainter(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Zoom Slider & Reset Button
              Row(
                children: [
                  const Icon(
                    Icons.zoom_out_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  Expanded(
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: AppColors.primary,
                        inactiveTrackColor: AppColors.border,
                        thumbColor: AppColors.primary,
                      ),
                      child: Slider(
                        value: _zoom.clamp(1.0, 4.0),
                        min: 1.0,
                        max: 4.0,
                        onChanged: _isCropping ? null : _applyZoom,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.zoom_in_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  TextButton(
                    onPressed: _isCropping ? null : _resetTransform,
                    child: Text(
                      'Reset',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isCropping
                          ? null
                          : () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        side: const BorderSide(color: AppColors.border),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppDimensions.roundedMd,
                        ),
                      ),
                      child: Text(
                        'Batal',
                        style: AppTypography.labelMd.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isCropping ? null : _confirmCrop,
                      icon: _isCropping
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.crop_rounded,
                              size: 18,
                              color: Colors.white,
                            ),
                      label: Text(
                        'Potong & Gunakan',
                        style: AppTypography.labelMd.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        minimumSize: const Size(0, 44),
                        elevation: 0,
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppDimensions.roundedMd,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleCropOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final overlayPaint = Paint()
      ..color = Colors.black.withAlpha(110)
      ..style = PaintingStyle.fill;

    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addOval(
        Rect.fromCircle(
          center: Offset(size.width / 2, size.height / 2),
          radius: (size.width / 2) - 8,
        ),
      )
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(path, overlayPaint);

    final borderPaint = Paint()
      ..color = Colors.white.withAlpha(220)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      (size.width / 2) - 8,
      borderPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
