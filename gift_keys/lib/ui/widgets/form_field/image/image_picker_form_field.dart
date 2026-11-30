import 'dart:async';

import 'package:file/file.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
         builder: _Body.new,
       );
}

class const _Body(final FormFieldState<File?> field) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    void onImagePicked() => unawaited(
      context.read<ImageCubit>().pick(
        minSide: (context.screenWidth * MediaQuery.devicePixelRatioOf(context))
            .toInt(),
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
          BlocSelector<ImageCubit, ImageState, bool>(
            selector: (state) => state is ImagePickInProgress,
            builder: (context, isPicking) => ImagePickerAvatar(
              file: field.value,
              isPicking: isPicking,
              onImagePicked: onImagePicked,
            ),
          ),
          if (field.errorText case final errorText?)
            Text(
              errorText,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.error,
              ),
            ),
          ImagePickerButton(onImagePicked: onImagePicked),
        ],
      ),
    );
  }
}
