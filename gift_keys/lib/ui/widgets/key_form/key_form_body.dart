import 'package:file/file.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/models/gift_key_with_image.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/image/image_cubit.dart';
import 'package:gift_keys/ui/blocs/key_form/key_form_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/resources/sizes.dart';
import 'package:gift_keys/ui/utils/form_validators.dart';
import 'package:gift_keys/ui/widgets/form_field/date_form_field.dart';
import 'package:gift_keys/ui/widgets/form_field/image/image_picker_form_field.dart';
import 'package:gift_keys/ui/widgets/form_field/text_form_field.dart';
import 'package:material_ui/material_ui.dart';

typedef KeyFormSubmitCallback = void Function({
  required String imagePath,
  required String name,
  required DateTime birthday,
  required String aid,
  required String password,
});

class const KeyFormBody({
  required final String buttonTitle,
  required final GiftKeyWithImage? initial,
  required final KeyFormSubmitCallback onSubmitted,
  super.key,
}) extends StatefulWidget {
  @override
  State<KeyFormBody> createState() => _KeyFormBodyState();
}

class _KeyFormBodyState() extends State<KeyFormBody> {
  File? _image;
  String? _name;
  DateTime? _birthday;
  String? _aid;
  String? _password;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ImageCubit>(
      create: (_) => Injector.instance<ImageCubit>(),
      child: BlocSelector<KeyFormCubit, KeyFormState, bool>(
        selector: (state) => state is KeyFormLoadInProgress,
        builder: (context, isLoading) =>
            BlocSelector<ImageCubit, ImageState, bool>(
              selector: (state) => state is ImagePickInProgress,
              builder: (context, isPicking) {
                final translations = context.t.widgets.form;
                final validators = FormValidators(translations);
                final giftKey = widget.initial?.giftKey;
                final canSubmit = !isLoading && !isPicking;
                return PopScope(
                  canPop: !isLoading,
                  child: IgnorePointer(
                    ignoring: isLoading,
                    // A ListView would dispose offscreen fields, which then
                    // drop out of the form and lose their input.
                    child: SingleChildScrollView(
                      padding: const .symmetric(
                        horizontal: Sizes.horizontalPadding,
                        vertical: Sizes.verticalPadding,
                      ),
                      child: Column(
                        crossAxisAlignment: .stretch,
                        children: [
                          ImagePickerFormField(
                            initialValue: widget.initial?.image,
                            validationMessage: translations.image.validation,
                            onSaved: (image) => _image = image,
                          ),
                          const SizedBox(height: 10),
                          CustomTextFormField(
                            initialValue: giftKey?.name,
                            icon: Icons.person,
                            label: translations.name.hint,
                            autofillHints: const [AutofillHints.name],
                            keyboardType: .name,
                            textCapitalization: .words,
                            textInputAction: .next,
                            validator: validators.validateName,
                            onSaved: (name) => _name = name?.trim(),
                          ),
                          const SizedBox(height: 10),
                          DateFormField(
                            labelText: translations.birthday.hint,
                            initialValue: giftKey?.birthday,
                            onSaved: (date) => _birthday = date,
                            validator: validators.validateBirthday,
                          ),
                          const SizedBox(height: 10),
                          CustomTextFormField(
                            initialValue: giftKey?.aid,
                            label: translations.aid.hint,
                            icon: Icons.badge,
                            keyboardType: .visiblePassword,
                            textInputAction: .next,
                            textCapitalization: .characters,
                            validator: validators.validateAid,
                            onSaved: (aid) => _aid = aid,
                          ),
                          const SizedBox(height: 10),
                          CustomTextFormField(
                            initialValue: giftKey?.password,
                            label: translations.password.hint,
                            icon: Icons.lock,
                            autofillHints: const [AutofillHints.newPassword],
                            keyboardType: .visiblePassword,
                            textInputAction: .done,
                            validator: validators.validatePassword,
                            onSaved: (password) => _password = password,
                            onSubmitted: canSubmit
                                ? () => _onSubmitted(context)
                                : null,
                          ),
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: canSubmit
                                ? () => _onSubmitted(context)
                                : null,
                            child: isLoading
                                ? const CircularProgressIndicator()
                                : Text(widget.buttonTitle),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      ),
    );
  }

  void _onSubmitted(BuildContext context) {
    final form = Form.of(context);
    if (!form.validate()) return;

    form.save();
    FocusScope.of(context).unfocus();
    widget.onSubmitted(
      imagePath: _image!.path,
      name: _name!,
      birthday: _birthday!,
      aid: _aid!,
      password: _password!,
    );
  }
}
