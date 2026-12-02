import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/key/key_cubit.dart';
import 'package:gift_keys/ui/blocs/nfc_discovery/nfc_discovery_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// [child] is the nested navigator. It stays mounted, so back works in every
/// state.
class const KeyPageProvider({
  required final int id,
  required final Widget child,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<KeyCubit>(
          create: (_) {
            final cubit = Injector.instance<KeyCubit>();
            unawaited(cubit.load(id));

            return cubit;
          },
        ),
        BlocProvider<NfcDiscoveryBloc>(
          create: (_) => Injector.instance<NfcDiscoveryBloc>(),
        ),
      ],
      child: _NfcDiscoveryListener(child: child),
    );
  }
}

/// Drives discovery from the key. One listener adds the events, so a reload
/// initializes changed credentials before it resumes.
class const _NfcDiscoveryListener({required final Widget child})
    extends StatefulWidget {
  @override
  State<_NfcDiscoveryListener> createState() => _NfcDiscoveryListenerState();
}

class _NfcDiscoveryListenerState() extends State<_NfcDiscoveryListener> {
  late KeyState _previous;

  @override
  void initState() {
    super.initState();
    _previous = context.read<KeyCubit>().state;
  }

  @override
  Widget build(BuildContext context) => BlocListener<KeyCubit, KeyState>(
    listener: _onKeyStateChanged,
    child: widget.child,
  );

  void _onKeyStateChanged(BuildContext context, KeyState state) {
    final previous = _previous;
    _previous = state;
    final nfcDiscoveryBloc = context.read<NfcDiscoveryBloc>();

    final credentials = _credentials(state);
    if (credentials != null && credentials != _credentials(previous)) {
      nfcDiscoveryBloc.add(
        NfcDiscoveryInitializeEvent(
          aid: credentials.aid,
          password: credentials.password,
        ),
      );
    }
    // Only the edit page reloads, and it pauses discovery first.
    if (previous is KeyReloadInProgress) {
      nfcDiscoveryBloc.add(
        state is KeyLoadOnSuccess
            ? const NfcDiscoveryResumeEvent()
            : const NfcDiscoveryFailEvent(),
      );
    }
  }

  static ({String aid, String password})? _credentials(KeyState state) =>
      switch (state) {
        KeyLoadOnSuccess(:final keyWithImage) ||
        KeyReloadInProgress(:final keyWithImage) => (
          aid: keyWithImage.giftKey.aid,
          password: keyWithImage.giftKey.password,
        ),
        KeyLoadInProgress() || KeyLoadOnFailure() => null,
      };
}
