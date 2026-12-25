import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Keeps assets loading because tests lack native Rive support and photos.
void keepAssetsLoading() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  final previous = messenger.allMessagesHandler;
  final assets = Completer<ByteData?>();
  // Flutter's own asset handler cannot be put back once it is replaced.
  messenger.allMessagesHandler = (channel, handler, message) {
    if (channel == 'flutter/assets') {
      return assets.future;
    }
    return handler == null
        ? messenger.delegate.send(channel, message)
        : handler(message);
  };
  addTearDown(() {
    messenger.allMessagesHandler = previous;
    assets.complete();
    rootBundle.clear();
  });
}
