import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/models/gift_key_with_image.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/key/key_cubit.dart';
import 'package:gift_keys/ui/blocs/key_editor/key_editor_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/widgets/key_form/key_form.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class const EditKeyPage({
  required final GiftKeyWithImage keyWithImage,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, _) => _onPopInvoked(context, didPop),
      child: BlocProvider<KeyEditorCubit>(
        create: (_) => Injector.instance<KeyEditorCubit>(),
        child: BlocListener<KeyEditorCubit, KeyEditorState>(
          listener: _onKeyFormStateChanged,
          child: Builder(
            builder: (context) => KeyForm(
              title: context.t.pages.editKey.appBar,
              buttonTitle: context.t.pages.editKey.update,
              initial: keyWithImage,
              onSubmitted:
                  ({
                    required imagePath,
                    required name,
                    required birthday,
                    required aid,
                    required password,
                  }) => unawaited(
                    context.read<KeyEditorCubit>().update(
                      id: keyWithImage.giftKey.id,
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
      ),
    );
  }

  /// Reloads on every pop, so the key shows what was saved, even after a save
  /// that failed halfway. A blocked pop, e.g. during a save, keeps the page.
  /// The key page resumes its paused discovery once the reload ends.
  void _onPopInvoked(BuildContext context, bool didPop) {
    if (didPop) {
      unawaited(context.read<KeyCubit>().load(keyWithImage.giftKey.id));
    }
  }

  void _onKeyFormStateChanged(BuildContext context, KeyEditorState state) {
    if (state case KeyEditorLoadOnSuccess(:final metaWithImage)) {
      unawaited(FileImage(metaWithImage.image).evict());
      context.pop();
    }
  }
}
