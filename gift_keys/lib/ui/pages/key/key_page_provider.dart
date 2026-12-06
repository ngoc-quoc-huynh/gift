import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/key/key_cubit.dart';
import 'package:gift_keys/ui/blocs/nfc_discovery/nfc_discovery_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The provider of the key and NFC discovery blocs for the key pages.
///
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
      child: BlocListener<KeyCubit, KeyState>(
        listener: _onKeyStateChanged,
        child: child,
      ),
    );
  }

  /// Starts discovery for every loaded key, or fails it if loading fails.
  ///
  /// Initialize restarts discovery only for changed credentials, so every load
  /// also sends resume, which ends a pause from the edit page.
  void _onKeyStateChanged(BuildContext context, KeyState state) {
    final nfcDiscoveryBloc = context.read<NfcDiscoveryBloc>();

    switch (state) {
      case KeyLoadOnSuccess(:final keyWithImage):
        nfcDiscoveryBloc
          ..add(
            NfcDiscoveryInitializeEvent(
              aid: keyWithImage.giftKey.aid,
              password: keyWithImage.giftKey.password,
            ),
          )
          ..add(const NfcDiscoveryResumeEvent());
      case KeyLoadOnFailure():
        nfcDiscoveryBloc.add(const NfcDiscoveryFailEvent());
      case KeyLoadInProgress() || KeyReloadInProgress():
        break;
    }
  }
}
