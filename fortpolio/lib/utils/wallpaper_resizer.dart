import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

enum WallpaperFitMode { cover, contain }

class WallpaperPreset {
  final String id;
  final String label;
  final String subtitle;
  final int width;
  final int height;
  final IconData icon;

  const WallpaperPreset({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.width,
    required this.height,
    required this.icon,
  });

  bool get isOriginal => width == 0 || height == 0;

  String get resolutionLabel =>
      isOriginal ? 'Original' : '$width × $height';
}

const List<WallpaperPreset> wallpaperPresets = [
  WallpaperPreset(
    id: 'original',
    label: 'Original',
    subtitle: 'Full source resolution',
    width: 0,
    height: 0,
    icon: Icons.high_quality_rounded,
  ),
  WallpaperPreset(
    id: 'mobile_hd',
    label: 'Mobile HD',
    subtitle: '9:16 Portrait',
    width: 1080,
    height: 1920,
    icon: Icons.smartphone_rounded,
  ),
  WallpaperPreset(
    id: 'mobile_qhd',
    label: 'Mobile QHD+',
    subtitle: 'Tall OLED',
    width: 1440,
    height: 3120,
    icon: Icons.phone_iphone_rounded,
  ),
  WallpaperPreset(
    id: 'desktop_fhd',
    label: 'Desktop FHD',
    subtitle: '16:9 Widescreen',
    width: 1920,
    height: 1080,
    icon: Icons.desktop_windows_rounded,
  ),
  WallpaperPreset(
    id: 'desktop_4k',
    label: 'Desktop 4K',
    subtitle: '16:9 Ultra HD',
    width: 3840,
    height: 2160,
    icon: Icons.tv_rounded,
  ),
  WallpaperPreset(
    id: 'ultrawide',
    label: 'Ultrawide',
    subtitle: '21:9 Monitor',
    width: 3440,
    height: 1440,
    icon: Icons.panorama_wide_angle_rounded,
  ),
  WallpaperPreset(
    id: 'square',
    label: 'Tablet / Square',
    subtitle: '1:1 Crisp',
    width: 2048,
    height: 2048,
    icon: Icons.tablet_mac_rounded,
  ),
];

/// Sanitizes [title] and formats a filename with target dimensions.
String buildWallpaperFileName({
  required String title,
  required int width,
  required int height,
}) {
  final sanitized = title
      .trim()
      .replaceAll(RegExp(r'[^a-zA-Z0-9_-]+'), '_')
      .replaceAll(RegExp(r'_+'), '_')
      .replaceAll(RegExp(r'^_|_$'), '');
  final base = sanitized.isEmpty ? 'wallpaper' : sanitized;
  return '${base}_${width}x$height.png';
}

/// Decodes [sourceBytes], resizes to [targetWidth] x [targetHeight] using
/// [fitMode], and encodes the result as PNG bytes.
Future<Uint8List> resizeImageBytes({
  required Uint8List sourceBytes,
  required int targetWidth,
  required int targetHeight,
  WallpaperFitMode fitMode = WallpaperFitMode.cover,
}) async {
  final codec = await ui.instantiateImageCodec(sourceBytes);
  final frame = await codec.getNextFrame();
  final srcImage = frame.image;

  try {
    final srcSize = Size(srcImage.width.toDouble(), srcImage.height.toDouble());
    final dstSize = Size(targetWidth.toDouble(), targetHeight.toDouble());

    final fitted = applyBoxFit(
      fitMode == WallpaperFitMode.cover ? BoxFit.cover : BoxFit.contain,
      srcSize,
      dstSize,
    );

    final srcRect = Alignment.center.inscribe(
      fitted.source,
      Offset.zero & srcSize,
    );
    final dstRect = Alignment.center.inscribe(
      fitted.destination,
      Offset.zero & dstSize,
    );

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Offset.zero & dstSize);

    // Fill background for contain mode so letterboxed areas are clean
    if (fitMode == WallpaperFitMode.contain) {
      canvas.drawRect(
        Offset.zero & dstSize,
        Paint()..color = const Color(0xFF0E0F12),
      );
    }

    canvas.drawImageRect(
      srcImage,
      srcRect,
      dstRect,
      Paint()..filterQuality = FilterQuality.high,
    );

    final picture = recorder.endRecording();
    final outImage = await picture.toImage(targetWidth, targetHeight);
    try {
      final byteData = await outImage.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (byteData == null) {
        throw StateError('Failed to encode resized wallpaper.');
      }
      return byteData.buffer.asUint8List();
    } finally {
      outImage.dispose();
      picture.dispose();
    }
  } finally {
    srcImage.dispose();
    codec.dispose();
  }
}
