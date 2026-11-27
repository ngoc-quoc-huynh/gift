import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/static/i18n/translations.g.dart';
import 'package:gift_keys/static/resources/sizes.dart';
import 'package:gift_keys/ui/blocs/key_cubit.dart';
import 'package:gift_keys/ui/blocs/nfc_discovery_bloc.dart';
import 'package:gift_keys/ui/widgets/error_text.dart';
import 'package:material_ui/material_ui.dart';

class KeyPageProvider extends StatelessWidget {
  const KeyPageProvider({required this.id, required this.child, super.key});

  final int id;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<KeyCubit>(
      create: (_) {
        final cubit = Injector.instance<KeyCubit>();
        unawaited(cubit.load(id));

        return cubit;
      },
      child: BlocBuilder<KeyCubit, KeyState>(
        builder: (context, state) => switch (state) {
          KeyLoadInProgress() => const Scaffold(),
          KeyLoadOnSuccess(:final giftKey) => BlocProvider<NfcDiscoveryBloc>(
            create: (_) => Injector.instance<NfcDiscoveryBloc>()
              ..add(
                NfcDiscoveryInitializeEvent(
                  aid: giftKey.aid,
                  password: giftKey.password,
                ),
              ),
            child: child,
          ),
          KeyLoadOnFailure() => Scaffold(
            appBar: AppBar(),
            body: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Sizes.horizontalPadding,
              ),
              child: ErrorText(
                text: context.t.general.error,
              ),
            ),
          ),
        },
      ),
    );
  }
}
