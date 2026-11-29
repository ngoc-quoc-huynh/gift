import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/ui/blocs/nfc_discovery/nfc_discovery_bloc.dart';
import 'package:gift_keys/ui/resources/assets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';

class const RiveKey({
  required final String aid,
  required final String password,
  super.key,
}) extends StatefulWidget {
  @override
  State<RiveKey> createState() => _RiveKeyState();
}

class _RiveKeyState() extends State<RiveKey> {
  BooleanInput? _isCorrect;
  BooleanInput? _isWrong;

  @override
  void dispose() {
    _isCorrect?.dispose();
    _isWrong?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<NfcDiscoveryBloc, NfcDiscoveryState>(
      listener: _onNfcDiscoveryStateChanged,
      child: RiveWidgetBuilder(
        fileLoader: .fromAsset(
          Assets.key,
          riveFactory: .rive,
        ),
        onLoaded: _onLoaded,
        builder: (context, state) => switch (state) {
          RiveLoaded() => RiveWidget(
            controller: state.controller,
          ),
          _ => const SizedBox.shrink(),
        },
      ),
    );
  }

  // TODO: Migrate to Rive Data Binding once key.riv defines a view model.
  void _onLoaded(RiveLoaded state) {
    final stateMachine = state.controller.stateMachine;
    // ignore: deprecated_member_use, until key.riv supports Data Binding.
    _isCorrect = stateMachine.boolean('Is key correct');
    // ignore: deprecated_member_use, until key.riv supports Data Binding.
    _isWrong = stateMachine.boolean('Is key wrong');
    stateMachine.addEventListener(_onRiveEvent);
  }

  void _onRiveEvent(Event event) => switch (event.name) {
    'Animation end event' => null,
    _ => null,
  };

  bool? _onNfcDiscoveryStateChanged(BuildContext _, NfcDiscoveryState state) =>
      switch (state) {
        NfcDiscoveryConnectOnSuccess() => _isCorrect?.value = true,
        NfcDiscoveryConnectOnFailure() => _isWrong?.value = true,
        NfcDiscoveryLoadInProgress() ||
        NfcDiscoveryLoadOnFailure() ||
        NfcDiscoveryConnectInProgress() ||
        NfcDiscoveryConnectInterrupted() => null,
      };
}
