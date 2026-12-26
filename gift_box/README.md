# gift_box

Shared Flutter package for gift box logic, NFC, and UI.

## Structure

- `lib/` contains the public package API exported by `package:gift_box/gift_box.dart`.
- `lib/domain.dart` is a pure Dart entry point exposing only the domain layer.
- `lib/ui.dart` exposes only the UI layer.
- `assets/` contains the gift animation.
- `test/` contains the package tests.
- `examples/basic/` is a minimal example: a countdown, then a gift that opens over NFC.
- `examples/satisfactory/` is the full example application that consumes this package.

## Usage

Add the package to an app and import:

```dart
import 'package:gift_box/gift_box.dart';
```

This package currently exposes:

- domain models, interfaces, and use cases
- NFC infrastructure
- logger infrastructure
- countdown with a photo carousel; the photos come from `assets/images/carousel/` of the app
- gift screen in front of the chosen photo
