import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/widgets/app_lifecycle_observer.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('calls onResume after a pause, but not on the pause.', (
    tester,
  ) async {
    var calls = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: AppLifecycleObserver(
          onResume: () => calls++,
          child: const Scaffold(),
        ),
      ),
    );
    tester.binding
      ..handleAppLifecycleStateChanged(.resumed)
      ..handleAppLifecycleStateChanged(.inactive)
      ..handleAppLifecycleStateChanged(.hidden)
      ..handleAppLifecycleStateChanged(.paused);
    await tester.pump();
    expect(calls, 1);

    tester.binding
      ..handleAppLifecycleStateChanged(.hidden)
      ..handleAppLifecycleStateChanged(.inactive)
      ..handleAppLifecycleStateChanged(.resumed);
    await tester.pump();
    expect(calls, 2);
  });

  testWidgets('calls the newest onResume after a rebuild.', (tester) async {
    var calledFirst = false;
    var calledSecond = false;

    Future<void> pump(VoidCallback onResume) => tester.pumpWidget(
      MaterialApp(
        home: AppLifecycleObserver(
          onResume: onResume,
          child: const Scaffold(),
        ),
      ),
    );
    await pump(() => calledFirst = true);
    await pump(() => calledSecond = true);
    tester.binding.handleAppLifecycleStateChanged(.resumed);
    await tester.pump();

    expect(calledFirst, isFalse);
    expect(calledSecond, isTrue);
  });

  testWidgets('stops calling onResume once removed.', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: AppLifecycleObserver(
          onResume: () => calls++,
          child: const Scaffold(),
        ),
      ),
    );

    await tester.pumpWidget(const SizedBox());
    tester.binding.handleAppLifecycleStateChanged(.resumed);
    await tester.pump();

    expect(calls, 0);
  });
}
