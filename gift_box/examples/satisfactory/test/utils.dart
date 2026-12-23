import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Keeps every asset loading: Rive files need native code, which is missing in
/// tests, and test photos do not exist.
void keepAssetsLoading() => TestWidgetsFlutterBinding.ensureInitialized()
    .defaultBinaryMessenger
    .setMockMessageHandler(
      'flutter/assets',
      (_) => Completer<ByteData?>().future,
    );
