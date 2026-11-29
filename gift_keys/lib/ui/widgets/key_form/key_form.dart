import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/models/gift_key_with_image.dart';
import 'package:gift_keys/ui/blocs/key_form/key_form_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/widgets/key_form/key_form_body.dart';
import 'package:gift_keys/ui/widgets/responsive_box.dart';
import 'package:gift_keys/ui/widgets/snack_bar.dart';
import 'package:material_ui/material_ui.dart';

class const KeyForm({
  required final String title,
  required final String buttonTitle,
  required final KeyFormSubmitCallback onSubmitted,
  final GiftKeyWithImage? initial,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocListener<KeyFormCubit, KeyFormState>(
      listener: (context, state) {
        if (state is KeyFormLoadOnFailure) {
          CustomSnackBar.showError(context, context.t.general.error);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(
          child: ResponsiveBox(
            child: AutofillGroup(
              child: Form(
                child: KeyFormBody(
                  buttonTitle: buttonTitle,
                  initial: initial,
                  onSubmitted: onSubmitted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
