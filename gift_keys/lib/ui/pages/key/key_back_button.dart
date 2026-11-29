import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The default [BackButton] does nothing on the first route of a nested
/// navigator. This pops like system back and honors [PopScope].
class const KeyBackButton({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BackButton(
      onPressed: () =>
          unawaited(GoRouter.of(context).routerDelegate.popRoute()),
    );
  }
}
