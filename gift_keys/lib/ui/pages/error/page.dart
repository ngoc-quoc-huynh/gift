import 'package:gift_keys/static/i18n/translations.g.dart';
import 'package:gift_keys/static/resources/sizes.dart';
import 'package:gift_keys/ui/widgets/error_text.dart';
import 'package:gift_keys/ui/widgets/responsive_box.dart';
import 'package:material_ui/material_ui.dart';

class const ErrorPage({required final String url, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.t.pages.error.appBar)),
      body: Padding(
        padding: const .symmetric(
          horizontal: Sizes.horizontalPadding,
        ),
        child: Center(
          child: ResponsiveBox(
            child: ErrorText(text: context.t.pages.error.content(url: url)),
          ),
        ),
      ),
    );
  }
}
