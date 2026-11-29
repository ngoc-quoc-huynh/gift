import 'dart:async';

import 'package:gift_keys/ui/resources/theme.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class const TestGoRouter({
  required final void Function(BuildContext) onTestSetup,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      theme: CustomTheme.lightTheme,
      routerConfig: GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, _) {
              onTestSetup.call(context);

              return const Scaffold();
            },
          ),
        ],
      ),
    );
  }
}

/// Adds an image that never finishes loading, so it stays in [imageCache].
void addPendingImage() => imageCache.putIfAbsent(
  Object(),
  () => OneFrameImageStreamCompleter(Completer<ImageInfo>().future),
);
