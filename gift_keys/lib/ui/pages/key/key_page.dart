import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/models/gift_key_with_image.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/key/key_cubit.dart';
import 'package:gift_keys/ui/blocs/key_editor/key_editor_cubit.dart';
import 'package:gift_keys/ui/blocs/nfc_discovery/nfc_discovery_bloc.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/key/key_back_button.dart';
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

class const KeyPage({
  required final GiftKeyWithImage keyWithImage,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final giftKey = keyWithImage.giftKey;

    return BlocProvider<KeyEditorCubit>(
      create: (_) => Injector.instance<KeyEditorCubit>(),
      child: MultiBlocListener(
        listeners: [
          BlocListener<KeyEditorCubit, KeyEditorState>(
            listener: _onKeyFormStateChanged,
          ),
          BlocListener<NfcDiscoveryBloc, NfcDiscoveryState>(
            listener: _onNfcDiscoveryStateChanged,
          ),
        ],
        child: BlocSelector<KeyEditorCubit, KeyEditorState, bool>(
          selector: (state) => state is KeyEditorLoadInProgress,
          builder: (context, isDeleting) => PopScope(
            canPop: !isDeleting,
            child: Scaffold(
              appBar: AppBar(
                leading: const KeyBackButton(),
                title: Text(context.t.pages.key.appBar),
                actions: [
                  BlocSelector<KeyCubit, KeyState, bool>(
                    selector: (state) => state is KeyReloadInProgress,
                    builder: (context, isReloading) => KeyMenuAnchor(
                      id: giftKey.id,
                      isEnabled: !isDeleting && !isReloading,
                    ),
                  ),
                ],
              ),
              body: _Body(giftKey),
            ),
          ),
        ),
      ),
    );
  }

  void _onKeyFormStateChanged(BuildContext context, KeyEditorState state) {
    switch (state) {
      case KeyEditorLoadOnFailure():
        CustomSnackBar.showError(context, context.t.general.error);
        context.read<NfcDiscoveryBloc>().add(const NfcDiscoveryResumeEvent());
      case KeyEditorDeleteOnSuccess():
        unawaited(FileImage(keyWithImage.image).evict());
        CustomSnackBar.showSuccess(context, context.t.pages.key.deleteSuccess);
        context.pop();
      case KeyEditorInitial() ||
          KeyEditorLoadInProgress() ||
          KeyEditorLoadOnSuccess():
        break;
    }
  }

  void _onNfcDiscoveryStateChanged(
    BuildContext context,
    NfcDiscoveryState state,
  ) {
    switch (state) {
      case NfcDiscoveryLoadOnFailure():
        CustomSnackBar.showError(context, context.t.general.error);
      case NfcDiscoveryConnectInterrupted():
        CustomSnackBar.showInfo(context, context.t.pages.key.nfcInterrupted);
      case NfcDiscoveryLoadInProgress() ||
          NfcDiscoveryConnectInProgress() ||
          NfcDiscoveryConnectOnSuccess() ||
          NfcDiscoveryConnectOnFailure():
        break;
    }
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
          const Align(alignment: .topRight, child: KeyNfcStatus()),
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
                    const Expanded(child: RiveKey()),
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
