import 'package:material_ui/material_ui.dart';

class const AppLifecycleObserver({
  required final Widget child,
  required final VoidCallback onResume,
  super.key,
}) extends StatefulWidget {
  @override
  State<AppLifecycleObserver> createState() => _AppLifecycleObserverState();
}

class _AppLifecycleObserverState() extends State<AppLifecycleObserver> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    // Calls the current widget's callback, so a rebuild with a new one counts.
    _listener = AppLifecycleListener(
      onResume: () => widget.onResume(),
    );
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
