import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show compute;
import 'package:gift_box/src/ui/utils/countdown_colors.dart';
import 'package:material_color_utilities/material_color_utilities.dart';
import 'package:material_ui/material_ui.dart';

/// Colors and a soft copy of the part of a photo that fills the screen.
extension ImageExtension on ui.Image {
  /// Derives colors from the bottom third of the photo visible in [viewport].
  ///
  /// Assumes a centered image scaled to cover the viewport.
  Future<CountdownColors> readMutedColors(Size viewport) async {
    final visible = _visibleIn(viewport);
    final recorder = ui.PictureRecorder();
    // Match ColorScheme.fromImageProvider's sample size.
    const size = 112;
    Canvas(recorder).drawImageRect(
      this,
      Rect.fromLTWH(
        visible.left,
        visible.bottom - visible.height / 3,
        visible.width,
        visible.height / 3,
      ),
      Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()),
      Paint(),
    );
    final picture = recorder.endRecording();
    final sample = picture.toImageSync(size, size);
    picture.dispose();
    final bytes = await sample.toByteData().whenComplete(sample.dispose);
    final seed = await compute(
      _seedColor,
      Uint32List.sublistView(bytes!),
    );

    return Color(seed).mutedCountdownColors;
  }

  /// A blurred copy of the part visible in [viewport]: clear at the top, opaque
  /// from the middle on.
  ui.Image drawSoftCopy(Size viewport) {
    final size = Size(
      viewport.width.ceilToDouble(),
      viewport.height.ceilToDouble(),
    );
    final area = Offset.zero & size;
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..drawImageRect(
        this,
        _visibleIn(viewport),
        area,
        Paint()
          ..filterQuality = .medium
          // Keep the edges opaque: Impeller needs the bounds for that, and
          // Skia, which ignores them, the tile mode.
          ..imageFilter = ui.ImageFilter.blur(
            sigmaX: 14,
            sigmaY: 14,
            tileMode: .clamp,
            bounds: area,
          ),
      )
      ..drawRect(
        area,
        Paint()
          ..blendMode = .dstIn
          ..shader = const LinearGradient(
            begin: .topCenter,
            end: .bottomCenter,
            colors: [Colors.transparent, Colors.black],
            stops: [0.25, 0.47],
          ).createShader(area),
      );
    final picture = recorder.endRecording();
    final copy = picture.toImageSync(size.width.toInt(), size.height.toInt());
    picture.dispose();
    return copy;
  }

  Rect _visibleIn(Size viewport) {
    final source = Size(width.toDouble(), height.toDouble());
    final crop = applyBoxFit(.cover, source, viewport).source;
    return Alignment.center.inscribe(crop, Offset.zero & source);
  }

  static Future<int> _seedColor(Uint32List pixels) async {
    final result = await QuantizerCelebi().quantize(pixels, 128);
    // Flutter quantizes raw RGBA as little-endian ABGR, then scores ARGB.
    final colors = result.colorToCount.map((abgr, count) {
      final argb =
          (abgr & 0xff00ff00) | ((abgr & 0xff) << 16) | ((abgr >> 16) & 0xff);
      return MapEntry(argb, count);
    });
    return Score.score(colors, desired: 1).first;
  }
}
