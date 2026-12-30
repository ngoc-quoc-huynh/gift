import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Loads photos no larger than needed.
extension ImageProviderExtension on ImageProvider {
  /// This photo, decoded no taller than the longer side of [viewport].
  ///
  /// A camera photo takes about 50 MB in full size. Always use the same
  /// [viewport] for a photo, so it is decoded only once.
  ImageProvider decodedFor(Size viewport) => ResizeImage(
    this,
    height: viewport.longestSide.ceil(),
    useLogicalSize: true,
  );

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
