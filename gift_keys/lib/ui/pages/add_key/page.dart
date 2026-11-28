import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/key_form/key_form_cubit.dart';
import 'package:gift_keys/ui/blocs/key_metas/key_metas_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/widgets/form_field/page/page.dart';
import 'package:gift_keys/ui/widgets/snack_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class const AddKeyPage({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider<KeyFormCubit>(
      create: (_) => Injector.instance<KeyFormCubit>(),
      child: BlocListener<KeyFormCubit, KeyFormState>(
        listener: _onKeyFormStateChanged,
        child: Builder(
          builder: (context) => FormFieldPage(
            title: context.t.pages.addKey.appBar,
            buttonTitle: context.t.pages.addKey.create,
            onSubmitted: (imagePath, name, birthday, aid, password) =>
                unawaited(
                  context.read<KeyFormCubit>().add(
                    imagePath: imagePath,
                    name: name,
                    birthday: birthday,
                    aid: aid,
                    password: password,
                  ),
                ),
          ),
        ),
      ),
    );
  }

  void _onKeyFormStateChanged(BuildContext context, KeyFormState state) =>
      switch (state) {
        KeyFormLoadOnSuccess(:final meta) => _onSaved(context, meta),
        KeyFormLoadOnFailure() => CustomSnackBar.showError(
          context,
          context.t.general.error,
        ),
        _ => null,
      };

  void _onSaved(BuildContext context, GiftKeyMeta meta) {
    // The list may have resolved the image before it was moved.
    unawaited(FileImage(context.read<KeyMetasCubit>().image(meta.id)).evict());
    context.pop();
  }
}
