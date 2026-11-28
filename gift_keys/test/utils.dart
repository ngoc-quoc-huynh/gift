import 'package:gift_keys/static/resources/theme.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class const TestGoRouter({
  required final void Function(BuildContext) onTestSetup,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      theme: CustomTheme.lightTheme(const TextTheme()),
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
