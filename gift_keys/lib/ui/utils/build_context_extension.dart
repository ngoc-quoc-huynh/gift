import 'dart:async';

import 'package:gift_keys/ui/router/route.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Route;

extension BuildContextExtension on BuildContext {
  ColorScheme get colorScheme => .of(this);

  DialogThemeData get dialogTheme => DialogTheme.of(this);

  ThemeData get theme => Theme.of(this);

  TextTheme get textTheme => .of(this);

  double get screenWidth => MediaQuery.widthOf(this);

  void goRoute(
    Route route, {
    Map<String, String> pathParameters = const {},
  }) => goNamed(route.name, pathParameters: pathParameters);

  void pushRoute(Route route) => unawaited(pushNamed(route.name));
}
