import 'dart:async';

import 'package:file/file.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/image/image_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/utils/build_context_extension.dart';
import 'package:gift_keys/ui/widgets/form_field/image/image_picker_avatar.dart';
import 'package:gift_keys/ui/widgets/form_field/image/image_picker_button.dart';
import 'package:gift_keys/ui/widgets/snack_bar.dart';
import 'package:material_ui/material_ui.dart';

class ImagePickerFormField extends FormField<File> {
  new({
    required super.initialValue,
    required String validationMessage,
    super.onSaved,
    super.key,
  }) : super(
         validator: (value) => switch (value) {
           null => validationMessage,
           File() => null,
         },
         builder: (field) => BlocProvider<ImageCubit>(
           create: (_) => Injector.instance<ImageCubit>(),
           child: _Body(field),
         ),
       );
}

class const _Body(final FormFieldState<File?> field) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    void onImagePicked() => unawaited(
      context.read<ImageCubit>().pick(
        minWidth: context.screenWidth.toInt(),
      ),
    );

    return BlocListener<ImageCubit, ImageState>(
      listener: (context, state) => switch (state) {
        ImagePickOnSuccess(:final file) => field.didChange(file),
        ImagePickOnFailure() => CustomSnackBar.showError(
          context,
          context.t.general.error,
        ),
        ImageInitial() || ImagePickInProgress() => null,
      },
      child: Column(
        children: [
          switch (field.value) {
            null => ImagePickerAvatar.empty(onImagePicked: onImagePicked),
            final file => ImagePickerAvatar.selected(
              file: file,
              onImagePicked: onImagePicked,
            ),
          },
          switch (field.errorText) {
            null => const SizedBox.shrink(),
            final errorText => Text(
              errorText,
              style: TextStyle(
                color: Theme.of(field.context).colorScheme.error,
              ),
            ),
          },
          ImagePickerButton(onImagePicked: onImagePicked),
        ],
      ),
    );
  }
}
