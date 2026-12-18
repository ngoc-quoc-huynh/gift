import 'package:gift_box_satisfactory/ui/resources/sizes.dart';
import 'package:gift_box_satisfactory/ui/utils/build_context_extension.dart';
import 'package:material_ui/material_ui.dart';

final class const CustomSnackBar({
  required super.content,
  required super.backgroundColor,
  required super.width,
  super.key,
}) extends SnackBar {
  this : super(behavior: .floating);

  static void show(BuildContext context, String text) =>
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(
          CustomSnackBar(
            content: Text(text),
            backgroundColor: context.colorScheme.primary,
            width: switch (context.screenSize.width >=
                Sizes.maxWidgetWidthConstraint) {
              false => null,
              true => Sizes.maxWidgetWidthConstraint,
            },
          ),
        );
}
