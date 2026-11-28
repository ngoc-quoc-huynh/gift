import 'package:gift_box_satisfactory/static/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/static/resources/sizes.dart';
import 'package:gift_box_satisfactory/ui/widgets/error_text.dart';
import 'package:gift_box_satisfactory/ui/widgets/responsive_box.dart';
import 'package:material_ui/material_ui.dart';

class ErrorPage extends StatelessWidget {
  const ErrorPage({required this.url, super.key});

  final String url;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.t.pages.error.appBar)),
      body: Padding(
        padding: const EdgeInsets.symmetric(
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
