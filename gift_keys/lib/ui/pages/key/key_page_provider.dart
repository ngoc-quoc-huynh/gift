import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/models/gift_key_with_image.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/key/key_cubit.dart';
import 'package:gift_keys/ui/blocs/nfc_discovery/nfc_discovery_bloc.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/resources/sizes.dart';
import 'package:gift_keys/ui/widgets/error_text.dart';
import 'package:material_ui/material_ui.dart';

class const KeyPageProvider({
  required final int id,
  required final Widget child,
  super.key,
}) extends StatelessWidget {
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
          KeyLoadOnSuccess(
            keyWithImage: GiftKeyWithImage(:final giftKey),
          ) =>
            BlocProvider<NfcDiscoveryBloc>(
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
              padding: const .symmetric(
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
