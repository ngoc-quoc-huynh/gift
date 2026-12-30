import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/blocs/nfc_discovery/nfc_discovery_bloc.dart';
import 'package:gift_keys/ui/pages/key/rive_key.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rive/rive.dart';

import '../../../mocks.dart';

void main() {
  late StreamController<NfcDiscoveryState> states;
  late _Machine machine;
  late _Input correct;
  late _Input wrong;

  setUpAll(() => registerFallbackValue((Event _) {}));
  setUp(() {
    states = StreamController();
    machine = _Machine();
    correct = _Input();
    wrong = _Input();
    // ignore: deprecated_member_use, until key.riv supports Data Binding.
    when(() => machine.boolean('Is key correct')).thenReturn(correct);
    // ignore: deprecated_member_use, until key.riv supports Data Binding.
    when(() => machine.boolean('Is key wrong')).thenReturn(wrong);
  });
  tearDown(() => states.close());

  Future<void> pumpKey(WidgetTester tester) async {
    final bloc = MockNfcDiscoveryBloc();
    whenListen(
      bloc,
      states.stream,
      initialState: const NfcDiscoveryConnectInProgress(),
    );
    await tester.pumpWidget(
      BlocProvider<NfcDiscoveryBloc>.value(
        value: bloc,
        child: const RiveKey(),
      ),
    );
  }

  void finishLoading(WidgetTester tester) =>
      tester.state<RiveKeyState>(find.byType(RiveKey)).onLoaded(machine);

  for (final (name, result, accepted) in const [
    ('correct', NfcDiscoveryConnectOnSuccess(), true),
    ('wrong', NfcDiscoveryConnectOnFailure(), false),
  ]) {
    testWidgets('plays the $name key result received while loading.', (
      tester,
    ) async {
      await pumpKey(tester);
      states.add(result);
      await tester.pump();
      finishLoading(tester);

      expect(correct.value, accepted);
      expect(wrong.value, !accepted);
    });

    testWidgets('plays the $name key again after the animation ends.', (
      tester,
    ) async {
      await pumpKey(tester);
      finishLoading(tester);
      final listener =
          verify(() => machine.addEventListener(captureAny())).captured.single
              as OnRiveEvent;
      final end = _Event();
      when(() => end.name).thenReturn('Animation end event');

      states.add(result);
      await tester.pump();
      expect(correct.value, accepted);
      expect(wrong.value, !accepted);

      listener(end);
      expect(correct.value, isFalse);
      expect(wrong.value, isFalse);

      states
        ..add(const NfcDiscoveryConnectInProgress())
        ..add(result);
      await tester.pump();
      expect(correct.value, accepted);
      expect(wrong.value, !accepted);
    });
  }

  testWidgets('pauses the animation while the app is hidden.', (tester) async {
    await pumpKey(tester);
    bool isPlaying() =>
        TickerMode.valuesOf(tester.element(find.byType(SizedBox))).enabled;
    expect(isPlaying(), isTrue);

    tester.binding
      ..handleAppLifecycleStateChanged(.inactive)
      ..handleAppLifecycleStateChanged(.hidden)
      // Rive asks for frames even while the app is hidden.
      ..scheduleForcedFrame();
    await tester.pump();
    expect(isPlaying(), isFalse);

    tester.binding
      ..handleAppLifecycleStateChanged(.inactive)
      ..handleAppLifecycleStateChanged(.resumed);
    await tester.pump();
    expect(isPlaying(), isTrue);
  });
}

final class _Machine() extends Mock implements StateMachine;
final class _Event() extends Mock implements GeneralEvent;

final class _Input() extends Fake implements BooleanInput {
  @override
  bool value = false;

  @override
  void dispose() {}
}
