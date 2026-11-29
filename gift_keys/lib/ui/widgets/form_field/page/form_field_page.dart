import 'package:file/file.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/ui/widgets/form_field/page/form_field_page_body.dart';
import 'package:gift_keys/ui/widgets/responsive_box.dart';
import 'package:material_ui/material_ui.dart';

typedef FormFieldSubmitCallback = void Function(
  String imagePath,
  String name,
  DateTime birthday,
  String aid,
  String password,
);

class const FormFieldPage({
  required final String title,
  required final String buttonTitle,
  required final FormFieldSubmitCallback onSubmitted,
  final GiftKey? giftKey,
  final File? image,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: ResponsiveBox(
          child: AutofillGroup(
            child: Form(
              child: FormFieldPageBody(
                buttonTitle: buttonTitle,
                giftKey: giftKey,
                image: image,
                onSubmitted: onSubmitted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
