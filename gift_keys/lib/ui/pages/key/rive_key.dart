import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/ui/blocs/nfc_discovery/nfc_discovery_bloc.dart';
import 'package:gift_keys/ui/resources/assets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';

class const RiveKey({super.key}) extends StatefulWidget {
  @override
  State<RiveKey> createState() => RiveKeyState();
}

@visibleForTesting
class RiveKeyState() extends State<RiveKey> {
  // Without the native library, loading throws an Error that
  // RiveWidgetBuilder does not catch.
  final _fileLoader = RiveNative.isInitialized
      ? FileLoader.fromAsset(Assets.key, riveFactory: .rive)
      : null;
  late final AppLifecycleListener _lifecycle;
  bool _isAppVisible = true;
  BooleanInput? _isCorrect;
  BooleanInput? _isWrong;

  @override
  void initState() {
    super.initState();
    // On Android, Rive keeps drawing while the app is hidden.
    // TODO: Check if still needed once this is released:
    // https://github.com/flutter/flutter/pull/196454
    _lifecycle = AppLifecycleListener(
      onHide: () => setState(() => _isAppVisible = false),
      onShow: () => setState(() => _isAppVisible = true),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _isCorrect?.dispose();
    _isWrong?.dispose();
    _fileLoader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<NfcDiscoveryBloc, NfcDiscoveryState>(
      listener: (_, state) => _playResult(state),
      child: TickerMode(
        enabled: _isAppVisible,
        child: switch (_fileLoader) {
          null => const SizedBox.shrink(),
          final fileLoader => RiveWidgetBuilder(
            fileLoader: fileLoader,
            onLoaded: (state) => onLoaded(state.controller.stateMachine),
            builder: (context, state) => switch (state) {
              RiveLoaded(:final controller) => RiveWidget(
                controller: controller,
              ),
              RiveLoading() || RiveFailed() => const SizedBox.shrink(),
            },
          ),
        },
      ),
    );
  }

  // TODO: Migrate to Rive Data Binding once key.riv defines a view model.
  @visibleForTesting
  void onLoaded(StateMachine stateMachine) {
    // ignore: deprecated_member_use, until key.riv supports Data Binding.
    _isCorrect = stateMachine.boolean('Is key correct');
    // ignore: deprecated_member_use, until key.riv supports Data Binding.
    _isWrong = stateMachine.boolean('Is key wrong');
    stateMachine.addEventListener(_onRiveEvent);
    // Discovery may have finished before the animation loaded.
    _playResult(context.read<NfcDiscoveryBloc>().state);
  }

  /// Resets the inputs after an animation, so the next result plays again.
  void _onRiveEvent(Event event) {
    if (event.name == 'Animation end event') {
      _isCorrect?.value = false;
      _isWrong?.value = false;
    }
  }

  void _playResult(NfcDiscoveryState state) {
    switch (state) {
      case NfcDiscoveryConnectOnSuccess():
        _isCorrect?.value = true;
      case NfcDiscoveryConnectOnFailure():
        _isWrong?.value = true;
      case NfcDiscoveryLoadInProgress() ||
          NfcDiscoveryLoadOnFailure() ||
          NfcDiscoveryConnectInProgress() ||
          NfcDiscoveryConnectInterrupted():
        break;
    }
  }
}
