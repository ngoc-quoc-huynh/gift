import 'package:gift_box_satisfactory/ui/router/app_route.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Route;

extension BuildContextExtension on BuildContext {
  ColorScheme get colorScheme => ColorScheme.of(this);

  TextTheme get textTheme => TextTheme.of(this);

  ThemeData get theme => Theme.of(this);

  Size get screenSize => MediaQuery.sizeOf(this);

  void goRoute(
    AppRoute route, {
    Map<String, String> pathParameters = const {},
  }) => goNamed(route(), pathParameters: pathParameters);

  void pushRoute(
    AppRoute route, {
    Map<String, String> pathParameters = const {},
  }) => pushNamed(route(), pathParameters: pathParameters);
}
