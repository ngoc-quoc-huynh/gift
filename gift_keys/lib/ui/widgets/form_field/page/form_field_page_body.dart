import 'package:file/file.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/models/gift_key_with_image.dart';
import 'package:gift_keys/ui/blocs/key_form/key_form_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/resources/sizes.dart';
import 'package:gift_keys/ui/utils/form_validators.dart';
import 'package:gift_keys/ui/widgets/form_field/date_form_field.dart';
import 'package:gift_keys/ui/widgets/form_field/image/image_picker_form_field.dart';
import 'package:gift_keys/ui/widgets/form_field/text_form_field.dart';
import 'package:material_ui/material_ui.dart';

typedef FormFieldSubmitCallback = void Function({
  required String imagePath,
  required String name,
  required DateTime birthday,
  required String aid,
  required String password,
});

class const FormFieldPageBody({
  required final String buttonTitle,
  required final GiftKeyWithImage? initial,
  required final FormFieldSubmitCallback onSubmitted,
  super.key,
}) extends StatefulWidget {
  @override
  State<FormFieldPageBody> createState() => _FormFieldPageBodyState();
}

class _FormFieldPageBodyState() extends State<FormFieldPageBody> {
  File? _image;
  String? _name;
  DateTime? _birthday;
  String? _aid;
  String? _password;

  @override
  Widget build(BuildContext context) {
    final validators = FormValidators(context.t.widgets.form);
    final giftKey = widget.initial?.giftKey;
    return BlocSelector<KeyFormCubit, KeyFormState, bool>(
      selector: (state) => state is KeyFormLoadInProgress,
      builder: (context, isLoading) => PopScope(
        canPop: !isLoading,
        child: IgnorePointer(
          ignoring: isLoading,
          child: ListView(
            padding: const .symmetric(
              horizontal: Sizes.horizontalPadding,
              vertical: Sizes.verticalPadding,
            ),
            children: [
              ImagePickerFormField(
                initialValue: widget.initial?.image,
                validationMessage: context.t.widgets.form.image.validation,
                onSaved: (image) => _image = image,
              ),
              const SizedBox(height: 10),
              CustomTextFormField(
                initialValue: giftKey?.name,
                icon: Icons.person,
                label: context.t.widgets.form.name.hint,
                autofillHints: const [AutofillHints.name],
                keyboardType: .name,
                textCapitalization: .words,
                textInputAction: .next,
                validator: validators.validateName,
                onSaved: (name) => _name = name?.trim(),
              ),
              const SizedBox(height: 10),
              DateFormField(
                labelText: context.t.widgets.form.birthday.hint,
                initialValue: giftKey?.birthday,
                onSaved: (date) => _birthday = date,
                validator: validators.validateBirthday,
              ),
              const SizedBox(height: 10),
              CustomTextFormField(
                initialValue: giftKey?.aid,
                label: context.t.widgets.form.aid.hint,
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
                label: context.t.widgets.form.password.hint,
                icon: Icons.lock,
                autofillHints: const [AutofillHints.newPassword],
                keyboardType: .visiblePassword,
                textInputAction: .done,
                validator: validators.validatePassword,
                onSaved: (password) => _password = password,
                onSubmitted: () => _onSubmitted(context),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: isLoading ? null : () => _onSubmitted(context),
                child: isLoading
                    ? const CircularProgressIndicator()
                    : Text(widget.buttonTitle),
              ),
            ],
          ),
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
