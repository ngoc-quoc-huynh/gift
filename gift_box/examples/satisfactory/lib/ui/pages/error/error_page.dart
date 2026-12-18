import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/resources/sizes.dart';
import 'package:gift_box_satisfactory/ui/widgets/error_text.dart';
import 'package:gift_box_satisfactory/ui/widgets/max_width_box.dart';
import 'package:material_ui/material_ui.dart';

class const ErrorPage({required final String url, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.t.pages.error.appBar)),
      body: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Sizes.horizontalPadding,
        ),
        child: MaxWidthBox(
          child: ErrorText(text: context.t.pages.error.content(url: url)),
        ),
      ),
    );
  }
}
