import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/ui/blocs/image/image_cubit.dart';
import 'package:gift_keys/ui/blocs/key_form/key_form_cubit.dart';
import 'package:gift_keys/ui/blocs/value/value_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/resources/sizes.dart';
import 'package:gift_keys/ui/utils/form_validators.dart';
import 'package:gift_keys/ui/widgets/form_field/date.dart';
import 'package:gift_keys/ui/widgets/form_field/image/form_field.dart';
import 'package:gift_keys/ui/widgets/form_field/page/button.dart';
import 'package:gift_keys/ui/widgets/form_field/page/page.dart';
import 'package:gift_keys/ui/widgets/form_field/text.dart';
import 'package:material_ui/material_ui.dart';

class const FormFieldPageBody({
  required final String buttonTitle,
  required final GiftKey? giftKey,
  required final FormFieldSubmitCallback onSubmitted,
  super.key,
}) extends StatefulWidget {
  @override
  State<FormFieldPageBody> createState() => _FormFieldPageBodyState();
}

class _FormFieldPageBodyState() extends State<FormFieldPageBody> {
  late final TextEditingController _aidController;
  late final TextEditingController _nameController;
  late final TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    _aidController = TextEditingController(text: _giftKey?.aid);
    _nameController = TextEditingController(text: _giftKey?.name);
    _passwordController = TextEditingController(text: _giftKey?.password);
  }

  @override
  void dispose() {
    _aidController.dispose();
    _nameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final validators = FormValidators(context.t.widgets.form);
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
                initialValue: context.read<ImageCubit>().state,
                validationMessage: context.t.widgets.form.image.validation,
              ),
              const SizedBox(height: 10),
              CustomTextFormField(
                controller: _nameController,
                icon: Icons.person,
                label: context.t.widgets.form.name.hint,
                autofillHints: const [AutofillHints.name],
                keyboardType: .name,
                textCapitalization: .words,
                textInputAction: .next,
                validator: validators.validateName,
              ),
              const SizedBox(height: 10),
              DateFormField(
                labelText: context.t.widgets.form.birthday.hint,
                validator: validators.validateBirthday,
              ),
              const SizedBox(height: 10),
              CustomTextFormField(
                controller: _aidController,
                label: context.t.widgets.form.aid.hint,
                icon: Icons.badge,
                keyboardType: .visiblePassword,
                textInputAction: .next,
                textCapitalization: .characters,
                validator: validators.validateAid,
              ),
              const SizedBox(height: 10),
              CustomTextFormField(
                controller: _passwordController,
                label: context.t.widgets.form.password.hint,
                icon: Icons.lock,
                autofillHints: const [AutofillHints.newPassword],
                keyboardType: .visiblePassword,
                textInputAction: .done,
                validator: validators.validatePassword,
                onSubmitted: () => _onSubmitted(context),
              ),
              const SizedBox(height: 20),
              switch (isLoading) {
                true => const FormFieldSubmitButton.loading(),
                false => FormFieldSubmitButton.normal(
                  buttonTitle: widget.buttonTitle,
                  onPressed: () => _onSubmitted(context),
                ),
              },
            ],
          ),
        ),
      ),
    );
  }

  void _onSubmitted(BuildContext context) {
    if (Form.of(context).validate()) {
      FocusScope.of(context).unfocus();
      widget.onSubmitted(
        context.read<ImageCubit>().state!.path,
        _nameController.text,
        context.read<DateTimeValueCubit>().state!,
        _aidController.text,
        _passwordController.text,
      );
    }
  }

  GiftKey? get _giftKey => widget.giftKey;
}
