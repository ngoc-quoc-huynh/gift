import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show compute;
import 'package:gift_box/src/ui/utils/countdown_colors.dart';
import 'package:material_color_utilities/material_color_utilities.dart';
import 'package:material_ui/material_ui.dart';

/// Color sampling for the area behind the countdown.
extension ImageExtension on ui.Image {
  /// Derives colors from the bottom third of the photo visible in [viewport].
  ///
  /// Assumes a centered image scaled to cover the viewport.
  Future<CountdownColors> readMutedColors(Size viewport) async {
    final source = Size(width.toDouble(), height.toDouble());
    final crop = applyBoxFit(.cover, source, viewport).source;
    final visible = Alignment.center.inscribe(crop, Offset.zero & source);
    final recorder = ui.PictureRecorder();
    // Match ColorScheme.fromImageProvider's sample size.
    const size = 112;
    Canvas(recorder).drawImageRect(
      this,
      Rect.fromLTWH(
        visible.left,
        visible.bottom - crop.height / 3,
        crop.width,
        crop.height / 3,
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
