import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/models/gift_key_with_image.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/key/key_cubit.dart';
import 'package:gift_keys/ui/blocs/key_form/key_form_cubit.dart';
import 'package:gift_keys/ui/blocs/nfc_discovery/nfc_discovery_bloc.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/key/key_menu_anchor.dart';
import 'package:gift_keys/ui/pages/key/key_nfc_status.dart';
import 'package:gift_keys/ui/pages/key/rive_key.dart';
import 'package:gift_keys/ui/resources/sizes.dart';
import 'package:gift_keys/ui/utils/build_context_extension.dart';
import 'package:gift_keys/ui/utils/date_time_extension.dart';
import 'package:gift_keys/ui/widgets/responsive_box.dart';
import 'package:gift_keys/ui/widgets/snack_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class const KeyPage({required final GiftKey giftKey, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider<KeyFormCubit>(
      create: (_) => Injector.instance<KeyFormCubit>(),
      child: MultiBlocListener(
        listeners: [
          BlocListener<KeyFormCubit, KeyFormState>(
            listener: _onKeyFormStateChanged,
          ),
          BlocListener<KeyCubit, KeyState>(listener: _onKeyStateChanged),
          BlocListener<NfcDiscoveryBloc, NfcDiscoveryState>(
            listener: _onNfcDiscoveryStateChanged,
          ),
        ],
        child: Scaffold(
          appBar: AppBar(
            // The default back does nothing on the first route of a nested
            // navigator. This pops like system back and honors PopScope.
            leading: BackButton(
              onPressed: () =>
                  unawaited(GoRouter.of(context).routerDelegate.popRoute()),
            ),
            title: Text(context.t.pages.key.appBar),
            actions: [KeyMenuAnchor(id: giftKey.id)],
          ),
          body: _Body(giftKey),
        ),
      ),
    );
  }

  void _onKeyStateChanged(
    BuildContext context,
    KeyState state,
  ) => switch (state) {
    KeyLoadOnSuccess(
      keyWithImage: GiftKeyWithImage(
        giftKey: GiftKey(:final aid, :final password),
      ),
    ) =>
      context.read<NfcDiscoveryBloc>().add(
        NfcDiscoveryInitializeEvent(aid: aid, password: password),
      ),
    _ => null,
  };

  void _onKeyFormStateChanged(BuildContext context, KeyFormState state) =>
      switch (state) {
        KeyFormLoadOnFailure() => CustomSnackBar.showError(
          context,
          context.t.general.error,
        ),
        KeyFormDeleteOnSuccess() => _onDeleted(context),
        _ => null,
      };

  void _onNfcDiscoveryStateChanged(
    BuildContext context,
    NfcDiscoveryState state,
  ) => switch (state) {
    NfcDiscoveryLoadOnFailure() => CustomSnackBar.showError(
      context,
      context.t.general.error,
    ),
    _ => null,
  };

  void _onDeleted(BuildContext context) {
    CustomSnackBar.showSuccess(context, context.t.pages.keys.deleteSuccess);
    context.pop();
  }
}

class const _Body(final GiftKey giftKey) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final primaryColor = context.colorScheme.primary;

    return SafeArea(
      child: Column(
        mainAxisAlignment: .end,
        children: [
          BlocSelector<KeyFormCubit, KeyFormState, bool>(
            selector: (state) => state is KeyFormLoadInProgress,
            builder: (context, isDeleting) => PopScope(
              canPop: !isDeleting,
              child: const Align(
                alignment: .topRight,
                child: KeyNfcStatus(),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const .symmetric(
                horizontal: Sizes.horizontalPadding,
                vertical: Sizes.verticalPadding,
              ),
              child: ResponsiveBox(
                child: Column(
                  mainAxisAlignment: .end,
                  children: [
                    Expanded(
                      child: RiveKey(
                        aid: giftKey.aid,
                        password: giftKey.password,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      giftKey.name,
                      style: textTheme.displayLarge?.copyWith(
                        color: primaryColor,
                      ),
                    ),
                    Text(
                      giftKey.birthday.formatDate(context.t.$meta.locale),
                      style: textTheme.displaySmall?.copyWith(
                        color: primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
