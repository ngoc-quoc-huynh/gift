import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/resources/sizes.dart';
import 'package:gift_keys/ui/utils/build_context_extension.dart';
import 'package:gift_keys/ui/widgets/error_text.dart';
import 'package:gift_keys/ui/widgets/responsive_box.dart';
import 'package:material_ui/material_ui.dart';

class const ErrorPage({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.goRoute(.keysPage)),
        title: Text(context.t.pages.error.appBar),
      ),
      body: Padding(
        padding: const .symmetric(
          horizontal: Sizes.horizontalPadding,
        ),
        child: Center(
          child: ResponsiveBox(
            child: ErrorText(text: context.t.pages.error.content),
          ),
        ),
      ),
    );
  }
}
