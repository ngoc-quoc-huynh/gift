# gift_box

Shared Flutter package for gift box domain logic and infrastructure.

## Structure

- `lib/` contains the public package API exported by `package:gift_box/gift_box.dart`.
- `lib/domain.dart` is a pure Dart entry point exposing only the domain layer.
- `test/` contains the package tests.
- `examples/basic/` is a minimal example showing NFC emulation.
- `examples/satisfactory/` is the full example application that consumes this package.

## Usage

Add the package to an app and import:

```dart
import 'package:gift_box/gift_box.dart';
```

This package currently exposes:

- domain models and interfaces
- NFC infrastructure
- logger infrastructure
