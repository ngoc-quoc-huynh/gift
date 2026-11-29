import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/models/gift_key_with_image.dart';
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
      child: BlocListener<KeyCubit, KeyState>(
        listenWhen: (previous, current) {
          final credentials = _credentials(current);

          return credentials != null && credentials != _credentials(previous);
        },
        listener: (context, state) {
          if (_credentials(state) case (:final aid, :final password)) {
            context.read<NfcDiscoveryBloc>().add(
              NfcDiscoveryInitializeEvent(aid: aid, password: password),
            );
          }
        },
        child: child,
      ),
    );
  }

  static ({String aid, String password})? _credentials(KeyState state) =>
      switch (state) {
        KeyLoadOnSuccess(
          keyWithImage: GiftKeyWithImage(
            giftKey: GiftKey(:final aid, :final password),
          ),
        ) =>
          (aid: aid, password: password),
        KeyLoadInProgress() || KeyLoadOnFailure() => null,
      };
}
