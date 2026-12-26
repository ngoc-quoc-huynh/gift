import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Loads a photo to draw on or read from it.
extension ImageProviderExtension on ImageProvider {
  /// The decoded photo, or null if it can't be read. Dispose it after use.
  Future<ImageInfo?> loadInfo(ImageConfiguration configuration) {
    final stream = resolve(configuration);
    final loaded = Completer<ImageInfo?>();
    final listener = ImageStreamListener(
      (photo, _) => loaded.complete(photo),
      onError: (_, _) => loaded.complete(null),
    );
    stream.addListener(listener);
    return loaded.future.whenComplete(() => stream.removeListener(listener));
  }
}
